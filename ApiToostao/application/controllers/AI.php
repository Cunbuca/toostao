<?php
defined('BASEPATH') OR exit('No direct script access allowed');

class AI extends MY_Controller
{
    private $analysisDays = 90;

    public function __construct()
    {
        parent::__construct();
        $this->load->database();
        $this->load->library('OpenAIService', null, 'openai');
    }

    public function analyzeExpenses()
    {
        if ($this->input->method(true) !== 'POST') {
            return $this->respond(405, 'Use POST for this endpoint');
        }

        $user = $this->getAuthenticatedUser();
        if ($user === null || empty($user->sub)) {
            return $this->respond(401, 'User is not authenticated');
        }

        try {
            $this->openai->assertConfigured();
            try {
                $this->load->library('PluggyService');
            } catch (Exception $e) {
                throw new RuntimeException('Could not initialize financial data provider', 502);
            }
            $summary = $this->buildExpenseSummary($user->sub);
            $analysis = $this->openai->analyzeExpenses($summary);

            return $this->respond(200, 'Expense analysis completed', [
                'analysis' => $analysis,
                'period' => $summary['period']
            ]);
        } catch (Exception $e) {
            $status = (int) $e->getCode();
            if (!in_array($status, [422, 500, 502, 503], true)) {
                $status = 500;
            }

            log_message('error', 'Expense analysis failed with status ' . $status);
            $messages = [
                422 => $e->getMessage(),
                500 => 'Could not generate expense analysis',
                502 => 'Financial data or AI provider request failed',
                503 => 'AI service is not configured or credentials are invalid'
            ];

            return $this->respond($status, $messages[$status]);
        }
    }

    private function buildExpenseSummary($userId)
    {
        $this->db->where('user_id', $userId);
        $connections = $this->db->get('pluggy_connections')->result_array();

        if (empty($connections)) {
            throw new RuntimeException('Connect a bank account before requesting an analysis', 422);
        }

        $start = strtotime('-' . $this->analysisDays . ' days');
        $end = time();
        $monthlyTotals = [];
        $expenseCount = 0;

        foreach ($connections as $connection) {
            try {
                $accountsResponse = $this->pluggyservice->getAccounts($connection['item_id']);
                $accounts = $accountsResponse['results'] ?? [];

                foreach ($accounts as $account) {
                    if (empty($account['id'])) {
                        continue;
                    }

                    $transactionsResponse = $this->pluggyservice->getTransactions($account['id']);
                    $transactions = $transactionsResponse['results'] ?? [];

                    foreach ($transactions as $transaction) {
                        $transactionDate = $transaction['date'] ?? null;
                        $timestamp = is_scalar($transactionDate) ? strtotime((string) $transactionDate) : false;
                        if ($timestamp === false || $timestamp < $start || $timestamp > $end) {
                            continue;
                        }

                        $typeValue = $transaction['type'] ?? '';
                        $type = is_scalar($typeValue) ? strtoupper((string) $typeValue) : '';
                        $amountValue = $transaction['amount'] ?? 0;
                        $amount = is_numeric($amountValue) ? (float) $amountValue : 0;
                        if ($type === 'CREDIT' || ($type !== 'DEBIT' && $amount >= 0)) {
                            continue;
                        }
                        if ($this->isCardBillPayment($transaction)) {
                            continue;
                        }

                        $amount = abs($amount);
                        if ($amount <= 0) {
                            continue;
                        }

                        $category = $this->categoryName($transaction['category'] ?? null);
                        $currencyValue = $transaction['currencyCode'] ?? 'BRL';
                        $currency = is_scalar($currencyValue)
                            ? strtoupper((string) $currencyValue)
                            : 'BRL';
                        if (!preg_match('/^[A-Z]{3}$/', $currency)) {
                            $currency = 'BRL';
                        }

                        $month = date('Y-m', $timestamp);
                        if (!isset($monthlyTotals[$month][$currency])) {
                            $monthlyTotals[$month][$currency] = [
                                'total' => 0,
                                'expense_count' => 0,
                                'categories' => []
                            ];
                        }
                        if (!isset($monthlyTotals[$month][$currency]['categories'][$category])) {
                            $monthlyTotals[$month][$currency]['categories'][$category] = [
                                'total' => 0,
                                'count' => 0
                            ];
                        }

                        $monthlyTotals[$month][$currency]['total'] += $amount;
                        $monthlyTotals[$month][$currency]['expense_count']++;
                        $monthlyTotals[$month][$currency]['categories'][$category]['total'] += $amount;
                        $monthlyTotals[$month][$currency]['categories'][$category]['count']++;
                        $expenseCount++;
                    }
                }
            } catch (Exception $e) {
                throw new RuntimeException('Could not retrieve financial data', 502);
            }
        }

        if ($expenseCount === 0) {
            throw new RuntimeException('No recent expenses were found for analysis', 422);
        }

        ksort($monthlyTotals);
        $months = [];
        foreach ($monthlyTotals as $month => $currencies) {
            $monthSummary = ['month' => $month, 'currencies' => []];
            foreach ($currencies as $currency => $totals) {
                uasort($totals['categories'], function ($left, $right) {
                    return $right['total'] <=> $left['total'];
                });

                $categories = [];
                $otherTotal = 0;
                $otherCount = 0;
                foreach ($totals['categories'] as $name => $values) {
                    if (count($categories) < 15) {
                        $categories[] = [
                            'name' => $name,
                            'total' => round($values['total'], 2),
                            'count' => $values['count']
                        ];
                    } else {
                        $otherTotal += $values['total'];
                        $otherCount += $values['count'];
                    }
                }
                if ($otherCount > 0) {
                    $categories[] = [
                        'name' => 'Outras categorias',
                        'total' => round($otherTotal, 2),
                        'count' => $otherCount
                    ];
                }

                $monthSummary['currencies'][] = [
                    'currency' => $currency,
                    'total' => round($totals['total'], 2),
                    'expense_count' => $totals['expense_count'],
                    'categories' => $categories
                ];
            }
            $months[] = $monthSummary;
        }

        return [
            'period' => [
                'from' => date('Y-m-d', $start),
                'to' => date('Y-m-d', $end),
                'days' => $this->analysisDays
            ],
            'months' => $months
        ];
    }

    private function categoryName($category)
    {
        if (is_array($category)) {
            $category = $category['description'] ?? ($category['name'] ?? '');
        }

        if (!is_scalar($category)) {
            return 'Sem categoria';
        }

        $category = trim(substr((string) $category, 0, 80));
        return $category === '' ? 'Sem categoria' : $category;
    }

    private function isCardBillPayment(array $transaction)
    {
        $description = $transaction['description'] ?? '';
        $text = strtolower(
            $this->categoryName($transaction['category'] ?? null) . ' ' .
            (is_scalar($description) ? (string) $description : '')
        );

        foreach (['fatura', 'credit card payment', 'pagamento de cartão', 'pagamento de cartao'] as $phrase) {
            if (strpos($text, $phrase) !== false) {
                return true;
            }
        }

        return false;
    }

    private function respond($status, $message, array $extra = [])
    {
        http_response_code($status);
        header('Content-Type: application/json');
        echo json_encode(array_merge(['message' => $message], $extra), JSON_UNESCAPED_UNICODE);
    }
}
