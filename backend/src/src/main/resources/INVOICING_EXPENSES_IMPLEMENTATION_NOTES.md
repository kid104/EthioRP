# EthioRP Invoicing and Expenses implementation notes

## Added backend source
- `modules/invoicing`: Invoice document and line entities, repository, request DTO, service, and REST controller.
- `modules/expenses`: Expense category and employee expense entities, repositories, request DTO, service, and REST controller.

Hibernate `ddl-auto: update` will create the added tables on startup:
- `invoicing_documents`
- `invoicing_document_lines`
- `expense_categories`
- `employee_expenses`

Amounts use Java `BigDecimal` and DECIMAL(19,4). Invoice line net/tax calculations use explicit decimal rounding. Invoicing draft posting creates a source-referenced journal entry through the existing `AccountingService`, then posts it. Expense approval/posting and reimbursement also call the existing accounting service and use unique source idempotency keys.

## Added REST endpoints

### Invoicing
- `GET /api/invoicing/dashboard`
- `GET /api/invoicing/invoices`
- `GET /api/invoicing/invoices/{id}`
- `POST /api/invoicing/invoices`
- `PUT /api/invoicing/invoices/{id}` (draft only)
- `POST /api/invoicing/invoices/{id}/post`
- `GET /api/invoicing/bills`

Invoice document types supported in the backend model: `CUSTOMER_INVOICE`, `VENDOR_BILL`, `CUSTOMER_CREDIT_NOTE`, `VENDOR_CREDIT_NOTE`. Posting requires explicit journal, control account, counterpart account and (when tax is nonzero) tax account IDs.

### Expenses
- `GET /api/expenses/dashboard`
- `GET /api/expenses`
- `GET /api/expenses/{id}`
- `POST /api/expenses`
- `PUT /api/expenses/{id}` (draft only)
- `POST /api/expenses/{id}/submit`
- `POST /api/expenses/{id}/approve`
- `POST /api/expenses/{id}/reject`
- `POST /api/expenses/{id}/post`
- `POST /api/expenses/{id}/reimburse`
- `GET /api/expenses/categories`
- `POST /api/expenses/categories`

## Frontend
- Added dedicated Invoicing and Expenses pages, connected to the new REST endpoints.
- Added live dashboard summary cards, record lists, search, and basic draft creation dialogs.
- Wired shell module indices 8 (Invoicing) and 11 (Expenses) to the dedicated pages.

## Important limitations — not a complete production implementation
This delivery is a first connected implementation slice, not completion of every item in the supplied 821-line specification.

Not implemented or not yet production-complete:
- Invoice payment registration/allocation and automatic paid/partially-paid/overdue transitions.
- Vendor bill posting UX and bill-specific creation workflow.
- Credit/debit note creation UI, original-document linkage, and full credit-note audit/history workflows.
- Configurable tax CRUD UI/API, tax inclusion/exclusion, tax summaries, Ethiopian tax-rule verification/defaults.
- PDF generation, attachments upload/storage, customer/vendor statements, aged receivable/payable and full invoicing analytics.
- Expense receipt binary upload/preview, activity/approval audit history, multi-expense reports, department/category analytics and configurable category edit/archive UX.
- Authentication-derived approver identity and permission enforcement. The existing `SecurityConfig` allows all requests; this was not silently represented as secure. Production authorization must be implemented with the application's actual identity/role model.
- Sales/Purchase/POS/Inventory source-document integrations and duplicate transaction prevention for those modules.
- Reversal/cancellation workflows for source documents and comprehensive automated tests.

The current Flutter create dialogs accept existing record IDs rather than providing searchable Contact/Employee/Product selectors. Receipt URL fields are persisted as references only; no upload service was present in the supplied source.

## Existing project/build constraints
The supplied archives contain Flutter `lib/` and Spring Boot `src/` source trees only. They do not include `pubspec.yaml`, Gradle/Maven build files, migrations, or deployment configuration. Compilation, dependency compatibility, migrations against a live database, and runtime behavior could not be verified. No runtime or test success is claimed.
