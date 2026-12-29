# EthioRP module implementation package

This package preserves the uploaded Flutter `lib/` and Spring Boot `backend/` source structure and adds a shared ERP-record foundation for the modules that were not present in the supplied source.

## Included in this iteration

- CRM, Sales, Purchase, Invoicing, Accounting, Point of Sale, Expenses, Manufacturing, Quality, System Settings, Reports & Analytics, and Users & Roles are added to the Apps registry and the Flutter navigation.
- Each added module opens a shared Flutter record-management screen with search, create, edit, delete, amount, reference, business partner, description, and status update controls.
- Spring Boot exposes module-scoped CRUD and summary endpoints under `/api/erp/{module}` backed by the `erp_records` table.
- The existing Contacts, Employees, and Inventory source files are retained.

## API

- `GET /api/erp/{module}?q=`
- `GET /api/erp/{module}/{id}`
- `GET /api/erp/{module}/summary`
- `POST /api/erp/{module}`
- `PUT /api/erp/{module}/{id}`
- `PATCH /api/erp/{module}/{id}/status` with `{"status":"CONFIRMED"}`
- `DELETE /api/erp/{module}/{id}`

Allowed module keys: `crm`, `sales`, `purchase`, `invoicing`, `accounting`, `point_of_sale`, `expenses`, `manufacturing`, `quality`, `reports`, `settings`, `users_roles`.

## Important scope and production-readiness limitations

This is a working generic module CRUD/workflow foundation, not a completed Odoo-equivalent implementation of every business process. In particular:

- Accounting is not yet a double-entry ledger. The generic records endpoint does not post balanced journal entries, reconcile bank statements, or calculate financial statements.
- Invoicing does not yet implement tax calculation, invoice numbering policy, credit notes, payment allocation, or legally compliant fiscal documents.
- Sales, Purchase, POS, Manufacturing, and Quality are not yet connected to transactional stock reservations, validated deliveries/receipts, production consumption, inspection blocking, or accounting postings.
- The Users & Roles screen currently stores module records; it does not administer real users or enforce fine-grained RBAC. The existing `SecurityConfig` permits all requests. Do not deploy this package to production with real customer data until authentication, authorization, tenant isolation, and record-level access are implemented and tested.
- `metadataJson` is a flexible extension field, not a substitute for typed domain tables and validated business rules.
- The supplied archive did not include the Flutter project root/pubspec, so a Flutter build could not be run here. Maven wrapper could not download Maven in this environment, so a backend build could not be verified either.

## Database

The new `ErpRecord` entity is automatically created only if the existing JPA configuration has schema auto-update enabled. For production, create a Flyway/Liquibase migration for `erp_records`, then switch away from `ddl-auto: update` after reviewing the existing schema.

## Source preservation

The original archive included a backend `.env` file. It has deliberately not been copied into the output archives. Configure database credentials and other secrets through environment variables or a private local `.env` file. Use `.env.example` as a template.
