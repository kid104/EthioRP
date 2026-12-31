# EthioRP Accounting implementation notes

## Added accounting persistence model
Hibernate's existing `spring.jpa.hibernate.ddl-auto: update` will create these tables on application startup:
- `accounting_accounts`
- `accounting_journals`
- `accounting_journal_entries`
- `accounting_journal_entry_lines`

All monetary journal-line fields use `DECIMAL(19,4)` / Java `BigDecimal`.

## Accounting API
- `GET /api/accounting/dashboard`
- `GET, POST /api/accounting/accounts`
- `PUT /api/accounting/accounts/{id}`
- `GET, POST /api/accounting/journals`
- `PUT /api/accounting/journals/{id}`
- `GET, POST /api/accounting/entries`
- `PUT /api/accounting/entries/{id}` (drafts only)
- `POST /api/accounting/entries/{id}/post`
- `POST /api/accounting/entries/{id}/reverse`
- `GET /api/accounting/reports/trial-balance`
- `GET /api/accounting/reports/profit-and-loss`
- `GET /api/accounting/reports/balance-sheet`
- `GET /api/accounting/reports/general-ledger`

Posting requires at least two non-zero lines, non-negative debit/credit amounts, no line with both sides populated, and equal debit and credit totals. Posted entries cannot be edited through the draft update operation; reversals create a separate posted entry with swapped debit/credit values. A source idempotency key can be supplied when creating entries.

## Scope and integration limitations
This source upload contains Flutter `lib/` and backend `src/` only. It does not include `pubspec.yaml`, Gradle/Maven build files, deployment configuration, or a database migration history. Compilation and dependency compatibility therefore cannot be verified from the supplied archives.

The accounting workspace currently implements the dashboard, account and journal maintenance, draft entry creation, posting, reversal, and trial balance / P&L / balance sheet / general ledger views. Dashboard cash/bank and receivable/payable cards currently use account-name classification; they are not yet backed by bank statement reconciliation or partner subledgers.

Not yet implemented: customer/vendor invoice and payment allocation workflows, aged receivable/payable reports, bank statement import and reconciliation, cash/bank transaction matching, cash flow classification, partner ledger, journal report filters/export, financial charts, and integrations from sales, purchase, invoicing, expenses, POS, and inventory stock valuation. The uploaded project currently represents those business areas through the generic ERP record infrastructure rather than source-specific transactional modules. No integration is claimed for them.
