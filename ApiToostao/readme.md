# About

This program was built using the CodeIgniter framework,
as a capstone project.

### Contributors

- Pedro Honorato de Paula;
- Saulo Rodrigues Donha
- Vinicius Oliveira Alfinito;
- Guilherme Gomes de Souza;
- Pedro Neves.

### Class

Third-year Systems Development at [Etec de Itaquaquecetuba](https://etecitaqua.cps.sp.gov.br/).

### Advisors

- Professor Paulo
- Professor Marco

### AI expense insights

The authenticated `POST /AI/analyzeExpenses` endpoint analyzes the last 90 days
of expenses for the user identified by the JWT. It sends only monthly totals,
category totals, currency codes, and transaction counts to OpenAI; raw
transactions, descriptions, account IDs, and user IDs are not included in the
model request.

Configure `OPENAI_API_KEY` in the API deployment environment. `OPENAI_MODEL` is
optional and defaults to `gpt-4o-mini`. Never put the provider key in the
Flutter app or commit it to the repository.