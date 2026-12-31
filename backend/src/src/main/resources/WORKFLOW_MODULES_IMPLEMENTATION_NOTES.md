# EthioRP — Odoo 19-inspired workflow modules

## Scope
This delivery extends the supplied EthioRP source tree. It does not create a new project. Existing Accounting, Inventory, Contacts, Employees, Invoicing, Expenses, Authentication, and Apps modules are retained.

The former generic `BusinessModuleScreen` and its generic `ErpRecord` frontend/backend implementation were removed after confirming no other source files referenced them. Dedicated pages now route CRM, Sales, Purchase, POS, Manufacturing, Quality, Settings, Reports, and Users/Roles. Products reuses the existing inventory product model, service, API, and detailed product form.

## Frontend changes

Created:
- `lib/features/workspaces/pages/operational_module_screens.dart`
  - CRM, Sales, Purchase, POS, Manufacturing, Quality, Settings, Reports, and Users/Roles screens.
  - Domain-specific forms, columns, endpoint paths, and workflow stages.
- `lib/features/workspaces/pages/products_screen.dart`
  - Dedicated product catalog using existing `InventoryService` and `ProductFormPage`.

Modified:
- `lib/core/widgets/app_shell.dart` — explicit route-to-screen mapping for each requested module; generic fallback removed.
- `lib/features/apps/service/apps_service.dart` — Products module added.

Removed:
- `lib/features/business_records/` — unused generic record screen, datasource, model, and service.

## Backend changes

Created domain entities and repositories under `com.example.backend.modules.workflows`:
- `CrmOpportunity` / `CrmOpportunityRepository`
- `SalesOrder` / `SalesOrderRepository`
- `PurchaseOrder` / `PurchaseOrderRepository`
- `PosSession` / `PosSessionRepository`
- `PosOrder` / `PosOrderRepository`
- `ManufacturingOrder` / `ManufacturingOrderRepository`
- `BillOfMaterials` / `BillOfMaterialsRepository`
- `QualityCheck` / `QualityCheckRepository`
- `SystemSetting` / `SystemSettingRepository`

Created controllers:
- `CrmController`
- `SalesController`
- `PurchaseController`
- `PosOrderController`
- `PosSessionController`
- `ManufacturingController`
- `BomController`
- `QualityController`
- `SystemSettingsController`
- `UsersRolesController`
- `ReportsController`

Modified:
- `core/security/SecurityConfig.java` — added PATCH to CORS allowed methods.
- `modules/apps/service/AppModuleService.java` — added Products to default module states.

Removed:
- `modules/erp/` — generic ERP record controller, service, repository, DTO, and entity. No remaining source references were found.

## Persistence
Hibernate `ddl-auto: update` is configured in the supplied application. New entity tables:
- `crm_opportunities`
- `sales_orders`
- `purchase_orders`
- `pos_sessions`
- `pos_orders`
- `manufacturing_orders`
- `bills_of_materials`
- `quality_checks`
- `system_settings`

The existing `users`, `inventory_products`, `contacts`, accounting, inventory, invoice, and expense tables are reused. No destructive migration was added.

## API endpoints

### CRM
- `GET /api/crm/opportunities`
- `GET /api/crm/opportunities/{id}`
- `POST /api/crm/opportunities`
- `PUT /api/crm/opportunities/{id}`
- `PATCH /api/crm/opportunities/{id}/state`

### Sales
- `GET /api/sales/orders`
- `GET /api/sales/orders/{id}`
- `POST /api/sales/orders`
- `PUT /api/sales/orders/{id}`
- `PATCH /api/sales/orders/{id}/state`

### Purchase
- `GET /api/purchase/orders`
- `GET /api/purchase/orders/{id}`
- `POST /api/purchase/orders`
- `PUT /api/purchase/orders/{id}`
- `PATCH /api/purchase/orders/{id}/state`

### POS
- `GET /api/pos/orders`
- `GET /api/pos/orders/{id}`
- `POST /api/pos/orders`
- `PUT /api/pos/orders/{id}`
- `PATCH /api/pos/orders/{id}/state`
- `GET /api/pos/sessions`
- `POST /api/pos/sessions`
- `POST /api/pos/sessions/{id}/close`

### Manufacturing
- `GET /api/manufacturing/orders`
- `GET /api/manufacturing/orders/{id}`
- `POST /api/manufacturing/orders`
- `PUT /api/manufacturing/orders/{id}`
- `PATCH /api/manufacturing/orders/{id}/state`
- `GET /api/manufacturing/boms`
- `POST /api/manufacturing/boms`
- `PUT /api/manufacturing/boms/{id}`

### Quality
- `GET /api/quality/checks`
- `GET /api/quality/checks/{id}`
- `POST /api/quality/checks`
- `PUT /api/quality/checks/{id}`
- `PATCH /api/quality/checks/{id}/state`

### Products
Existing API reused:
- `GET /api/inventory/products`
- `GET /api/inventory/products/{id}`
- `POST /api/inventory/products`
- `PUT /api/inventory/products/{id}`
- Existing favorite, archive, restore, and delete endpoints.

### Users and Roles
- `GET /api/admin/users` (returns a sanitized user projection; never returns password hashes)
- `PATCH /api/admin/users/{id}/role`

### System Settings
- `GET /api/settings`
- `PUT /api/settings/{key}`

### Reports
- `GET /api/reports/overview`

## Workflow rules implemented
- Sales quotation/order stages are constrained: Draft → Sent → Sale → Done, with cancellation from eligible open stages.
- Purchase stages are constrained: Draft → Sent → Purchase → Done, with cancellation from eligible open stages.
- POS orders can move Draft → Paid → Invoiced; a draft can be cancelled. Marking Paid records `paidAt`.
- POS sessions open and close with opening/closing balance values and timestamps.
- Manufacturing stages are constrained: Draft → Confirmed → Progress → To Close → Done, with cancellation from eligible open stages.
- Quality checks move Ready → In Progress → Pass/Fail; Pass/Fail is reflected in the result field.
- CRM stage changes use the defined pipeline stages.

## Known limitations — not production-complete
- Sales and Purchase order lines are currently stored as JSON text, not normalized relational line entities. Totals are supplied in the request; server-side line/tax/pricelist calculations are not implemented.
- Sales confirmation does not yet create a delivery, invoice, or accounting journal entry. Purchase confirmation does not yet create a stock receipt or vendor bill.
- POS sessions and orders are persisted, but cash reconciliation, payment-provider integrations, stock deduction, receipts, and accounting journal posting are not implemented.
- Manufacturing BoM components are JSON text. Production does not yet reserve/consume components, create finished-product stock moves, calculate work-center costs, or schedule work orders.
- Quality checks are recorded, but inspection plans, control points, alerts, nonconformity workflows, and inventory blocking are not implemented.
- Product catalog uses the existing inventory product APIs; no separate duplicate product table was created.
- Users/Roles currently supports listing users and assigning the existing OWNER, MANAGER, and STAFF roles. Granular role-permission matrices, user invitation/creation UI, password reset, and audit trails are not implemented.
- System Settings currently provides persistent key/value settings. It does not yet expose all company, localization, email, security, or accounting configuration screens.
- Reports currently expose operational counts and sales/purchase value totals, not the full Odoo-style pivot, graph, cohort, export, or drill-down reporting suite.
- Several cross-module identifiers (customer, supplier, product, BoM) are stored as references but are not yet validated through foreign-key relationships or searchable selectors.
- The supplied Spring Security configuration still permits all requests. The new user administration and settings endpoints are therefore not production-secure until authentication and role-based authorization are implemented. CORS PATCH support is added, not authorization.
- No build manifests were present in the uploaded source archives. Flutter analysis, Java compilation, database migration execution, and automated tests could not be run. Structural inspection only; runtime correctness is not certified.

## Odoo 19 functional references
- CRM pipeline, leads, activities, win/loss and conversion.
- Sales quotations, confirmation, delivery and invoicing lifecycle.
- Purchase RFQs, purchase orders, receipts and vendor bills.
- POS sessions, orders, payment methods and reporting.
- Manufacturing orders, BoMs, operations and shop-floor workflows.
- Quality checks and inspection outcomes.

This implementation is inspired by those workflows while retaining EthioRP's existing architecture and visual identity; it is not a full feature-equivalent Odoo replacement.
