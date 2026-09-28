<!DOCTYPE html>
<html lang="pt-BR">
<head>
<meta charset="UTF-8">
<meta name="viewport" content="width=device-width, initial-scale=1.0">
<!--Para estilizar basicamente voce não deve mecher no codigo PHP (o que esta dentro de <?= "" ?>) -->
<!--onde recebe e exibe o primeiro titulo-->
<title><?= htmlspecialchars($title)?></title>
<style>
  * {
    margin: 0;
    padding: 0;
    box-sizing: border-box;
  }

  body {
    font-family: -apple-system, BlinkMacSystemFont, "Segoe UI", Roboto, Arial, sans-serif;
    background: linear-gradient(135deg, #1f2937, #111827);
    min-height: 100vh;
    display: flex;
    align-items: center;
    justify-content: center;
    padding: 20px;
  }

  .card {
    background: #ffffff;
    border-radius: 16px;
    padding: 48px 40px;
    max-width: 420px;
    width: 100%;
    text-align: center;
    box-shadow: 0 20px 50px rgba(0, 0, 0, 0.35);
  }

  .icon-wrapper {
    width: 80px;
    height: 80px;
    background: #fee2e2;
    border-radius: 50%;
    display: flex;
    align-items: center;
    justify-content: center;
    margin: 0 auto 24px;
  }

  .icon-wrapper svg {
    width: 40px;
    height: 40px;
    stroke: #dc2626;
  }

  h1 {
    font-size: 22px;
    color: #111827;
    margin-bottom: 12px;
  }

  p {
    font-size: 15px;
    color: #6b7280;
    line-height: 1.6;
    margin-bottom: 8px;
  }

  .error-code {
    display: inline-block;
    margin-top: 16px;
    padding: 6px 14px;
    background: #f3f4f6;
    border-radius: 8px;
    font-size: 13px;
    color: #9ca3af;
    font-family: monospace;
  }

  .actions {
    margin-top: 32px;
    display: flex;
    flex-direction: column;
    gap: 12px;
  }

  button {
    border: none;
    border-radius: 10px;
    padding: 14px 20px;
    font-size: 15px;
    font-weight: 600;
    cursor: pointer;
    transition: transform 0.15s ease, opacity 0.15s ease;
    font-family: inherit;
  }

  button:active {
    transform: scale(0.97);
  }

  .btn-primary {
    background: #dc2626;
    color: #ffffff;
  }

  .btn-primary:hover {
    opacity: 0.9;
  }

  .btn-secondary {
    background: transparent;
    color: #6b7280;
    border: 1px solid #e5e7eb;
  }

  .btn-secondary:hover {
    background: #f9fafb;
  }
</style>
</head>
<body>

  <div class="card">
    <div class="icon-wrapper">
      <svg fill="none" viewBox="0 0 24 24" stroke-width="2" stroke-linecap="round" stroke-linejoin="round">
        <circle cx="12" cy="12" r="10"></circle>
        <line x1="12" y1="8" x2="12" y2="13"></line>
        <line x1="12" y1="16" x2="12.01" y2="16"></line>
      </svg>
    </div>

    <!--onde recebe e exibe o segundo titulo-->
    <h1><?= htmlspecialchars($title2)?></h1>
    <!--onde recebe e exibe o paragrafo-->
    <p><?= htmlspecialchars($paragrafo)?></p>
    <p>Se o problema persistir, entre em contato com o suporte.</p>

    <!--onde recebe e exibe o codigo de erro-->
    <span class="error-code"><?= htmlspecialchars($errorCode)?></span>

    <div class="actions">
      <button class="btn-primary" onclick="window.location.reload()">Tentar novamente</button>

    </div>
  </div>

</body>
</html>