
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import '../../../core/config/api_config.dart';
import '../../../core/theme/app_theme.dart';
import '../../../shared/widgets/module_top_bar.dart';

class CrmScreen extends StatelessWidget {
  final VoidCallback? onMenuPressed;
  final List<Widget> trailingActions;

  const CrmScreen({
    super.key,
    this.onMenuPressed,
    this.trailingActions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return OperationalWorkspace(
      title: 'CRM',
      icon: Icons.handshake_rounded,
      endpoint: '/api/crm/opportunities',
      onMenuPressed: onMenuPressed,
      trailingActions: trailingActions,
      columns: const [
        'name',
        'contactName',
        'stage',
        'expectedRevenue',
        'expectedClosingDate',
      ],
      fields: const [
        _Field('name', 'Opportunity', required: true),
        _Field('contactName', 'Customer / Contact'),
        _Field('email', 'Email'),
        _Field('phone', 'Phone'),
        _Field('expectedRevenue', 'Expected revenue', numeric: true),
        _Field('probability', 'Win probability (%)', numeric: true),
        _Field('expectedClosingDate', 'Expected closing date (YYYY-MM-DD)'),
        _Field('salesperson', 'Salesperson'),
        _Field('nextActivity', 'Next activity'),
        _Field('notes', 'Internal notes', multiline: true),
      ],
      stateValues: const [
        'NEW',
        'QUALIFIED',
        'PROPOSITION',
        'WON',
        'LOST',
      ],
      stateField: 'stage',
    );
  }
}

class SalesScreen extends StatelessWidget {
  final VoidCallback? onMenuPressed;
  final List<Widget> trailingActions;

  const SalesScreen({
    super.key,
    this.onMenuPressed,
    this.trailingActions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return OperationalWorkspace(
      title: 'Sales',
      icon: Icons.trending_up_rounded,
      endpoint: '/api/sales/orders',
      onMenuPressed: onMenuPressed,
      trailingActions: trailingActions,
      columns: const [
        'number',
        'customerName',
        'state',
        'orderDate',
        'totalAmount',
      ],
      fields: const [
        _Field('number', 'Quotation / Order number', required: true),
        _Field('customerId', 'Customer record ID', numeric: true),
        _Field('customerName', 'Customer', required: true),
        _Field('orderDate', 'Order date (YYYY-MM-DD)'),
        _Field('validityDate', 'Quotation expiry (YYYY-MM-DD)'),
        _Field('currency', 'Currency (ETB)'),
        _Field('untaxedAmount', 'Untaxed amount', numeric: true),
        _Field('taxAmount', 'Tax amount', numeric: true),
        _Field('totalAmount', 'Total amount', numeric: true),
        _Field('orderLinesJson', 'Order lines JSON', multiline: true),
        _Field('notes', 'Terms and notes', multiline: true),
      ],
      stateValues: const [
        'DRAFT',
        'SENT',
        'SALE',
        'DONE',
        'CANCELLED',
      ],
    );
  }
}

class PurchaseScreen extends StatelessWidget {
  final VoidCallback? onMenuPressed;
  final List<Widget> trailingActions;

  const PurchaseScreen({
    super.key,
    this.onMenuPressed,
    this.trailingActions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return OperationalWorkspace(
      title: 'Purchase',
      icon: Icons.shopping_bag_rounded,
      endpoint: '/api/purchase/orders',
      onMenuPressed: onMenuPressed,
      trailingActions: trailingActions,
      columns: const [
        'number',
        'supplierName',
        'state',
        'expectedDate',
        'totalAmount',
      ],
      fields: const [
        _Field('number', 'RFQ / Purchase order number', required: true),
        _Field('supplierId', 'Supplier record ID', numeric: true),
        _Field('supplierName', 'Supplier', required: true),
        _Field('orderDate', 'Order date (YYYY-MM-DD)'),
        _Field('expectedDate', 'Expected receipt (YYYY-MM-DD)'),
        _Field('currency', 'Currency (ETB)'),
        _Field('untaxedAmount', 'Untaxed amount', numeric: true),
        _Field('taxAmount', 'Tax amount', numeric: true),
        _Field('totalAmount', 'Total amount', numeric: true),
        _Field('orderLinesJson', 'Order lines JSON', multiline: true),
        _Field('notes', 'Terms and notes', multiline: true),
      ],
      stateValues: const [
        'DRAFT',
        'SENT',
        'PURCHASE',
        'DONE',
        'CANCELLED',
      ],
    );
  }
}

class PosScreen extends StatelessWidget {
  final VoidCallback? onMenuPressed;
  final List<Widget> trailingActions;

  const PosScreen({
    super.key,
    this.onMenuPressed,
    this.trailingActions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return OperationalWorkspace(
      title: 'Point of Sale',
      icon: Icons.storefront_rounded,
      endpoint: '/api/pos/orders',
      onMenuPressed: onMenuPressed,
      trailingActions: trailingActions,
      columns: const [
        'receiptNumber',
        'sessionId',
        'customerName',
        'paymentMethod',
        'state',
        'totalAmount',
      ],
      fields: const [
        _Field('receiptNumber', 'Receipt number', required: true),
        _Field('sessionId', 'POS session ID', numeric: true),
        _Field('customerName', 'Customer'),
        _Field('paymentMethod', 'Payment method (CASH / BANK / CARD)'),
        _Field('totalAmount', 'Total amount', numeric: true),
      ],
      stateValues: const [
        'DRAFT',
        'PAID',
        'INVOICED',
        'CANCELLED',
      ],
      headerActionLabel: 'Open POS Session',
      headerActionEndpoint: '/api/pos/sessions',
    );
  }
}

class ManufacturingScreen extends StatelessWidget {
  final VoidCallback? onMenuPressed;
  final List<Widget> trailingActions;

  const ManufacturingScreen({
    super.key,
    this.onMenuPressed,
    this.trailingActions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return OperationalWorkspace(
      title: 'Manufacturing',
      icon: Icons.precision_manufacturing_rounded,
      endpoint: '/api/manufacturing/orders',
      onMenuPressed: onMenuPressed,
      trailingActions: trailingActions,
      columns: const [
        'number',
        'productName',
        'quantityToProduce',
        'quantityProduced',
        'state',
        'deadline',
      ],
      fields: const [
        _Field('number', 'Manufacturing order', required: true),
        _Field('productId', 'Product ID', numeric: true),
        _Field('productName', 'Product', required: true),
        _Field('bomId', 'Bill of Materials ID', numeric: true),
        _Field('quantityToProduce', 'Quantity to produce', numeric: true),
        _Field('quantityProduced', 'Quantity produced', numeric: true),
        _Field('plannedStart', 'Planned start (YYYY-MM-DD)'),
        _Field('deadline', 'Deadline (YYYY-MM-DD)'),
        _Field('responsible', 'Responsible'),
      ],
      stateValues: const [
        'DRAFT',
        'CONFIRMED',
        'PROGRESS',
        'TO_CLOSE',
        'DONE',
        'CANCELLED',
      ],
      headerActionLabel: 'Bills of Materials',
      headerActionEndpoint: '/api/manufacturing/boms',
    );
  }
}

class QualityScreen extends StatelessWidget {
  final VoidCallback? onMenuPressed;
  final List<Widget> trailingActions;

  const QualityScreen({
    super.key,
    this.onMenuPressed,
    this.trailingActions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return OperationalWorkspace(
      title: 'Quality',
      icon: Icons.verified_rounded,
      endpoint: '/api/quality/checks',
      onMenuPressed: onMenuPressed,
      trailingActions: trailingActions,
      columns: const [
        'reference',
        'productName',
        'operation',
        'checkType',
        'state',
        'result',
      ],
      fields: const [
        _Field('reference', 'Quality check reference', required: true),
        _Field('productId', 'Product ID', numeric: true),
        _Field('productName', 'Product'),
        _Field('operation', 'Operation / Work center'),
        _Field('checkType', 'Check type (PASS_FAIL / MEASURE)'),
        _Field('measuredValue', 'Measured value', numeric: true),
        _Field('toleranceMin', 'Minimum tolerance', numeric: true),
        _Field('toleranceMax', 'Maximum tolerance', numeric: true),
        _Field('checkedBy', 'Inspector'),
        _Field('notes', 'Inspection notes', multiline: true),
      ],
      stateValues: const [
        'READY',
        'IN_PROGRESS',
        'PASS',
        'FAIL',
        'CANCELLED',
      ],
    );
  }
}

// Operational workspace shared by CRM, Sales, Purchase, POS,
// Manufacturing, Quality and System Settings.

class OperationalWorkspace extends StatefulWidget {
  final String title;
  final String endpoint;
  final IconData icon;

  final VoidCallback? onMenuPressed;
  final List<Widget> trailingActions;

  final List<String> columns;
  final List<String> stateValues;
  final List<_Field> fields;

  final String stateField;
  final String? headerActionLabel;
  final String? headerActionEndpoint;

  const OperationalWorkspace({
    super.key,
    required this.title,
    required this.icon,
    required this.endpoint,
    required this.columns,
    required this.fields,
    required this.stateValues,
    this.onMenuPressed,
    this.trailingActions = const [],
    this.stateField = 'state',
    this.headerActionLabel,
    this.headerActionEndpoint,
  });

  @override
  State<OperationalWorkspace> createState() =>
      _OperationalWorkspaceState();
}

class _OperationalWorkspaceState extends State<OperationalWorkspace> {
  List<Map<String, dynamic>> rows = [];

  bool loading = true;
  String query = '';
  String? error;

  String get base => '${ApiConfig.baseUrl}${widget.endpoint}';

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    if (mounted) {
      setState(() {
        loading = true;
        error = null;
      });
    }

    try {
      final response = await http.get(Uri.parse(base));

      if (response.statusCode != 200) {
        throw Exception('Request failed (${response.statusCode})');
      }

      final data = jsonDecode(response.body);

      if (!mounted) return;

      setState(() {
        rows = (data as List)
            .map((item) => Map<String, dynamic>.from(item as Map))
            .where(
              (item) => item.values.any(
                (value) => value
                    .toString()
                    .toLowerCase()
                    .contains(query.toLowerCase()),
              ),
            )
            .toList();
      });
    } catch (e) {
      if (mounted) {
        setState(() {
          error = e.toString();
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Future<void> edit([Map<String, dynamic>? item]) async {
    final controllers = {
      for (final field in widget.fields)
        field.key: TextEditingController(
          text: item?[field.key]?.toString() ?? '',
        ),
    };

    final formKey = GlobalKey<FormState>();

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        return AlertDialog(
          title: Text(
            item == null
                ? 'Create ${widget.title} record'
                : 'Edit ${widget.title} record',
          ),
          content: SizedBox(
            width: 520,
            child: Form(
              key: formKey,
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: widget.fields.map((field) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: TextFormField(
                        controller: controllers[field.key],
                        keyboardType: field.numeric
                            ? const TextInputType.numberWithOptions(
                                decimal: true,
                              )
                            : TextInputType.text,
                        minLines: field.multiline ? 2 : 1,
                        maxLines: field.multiline ? 4 : 1,
                        validator: field.required
                            ? (value) =>
                                value == null || value.trim().isEmpty
                                    ? 'Required'
                                    : null
                            : null,
                        decoration: InputDecoration(
                          labelText: field.label,
                          isDense: true,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    );
                  }).toList(),
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () {
                if (formKey.currentState!.validate()) {
                  Navigator.pop(ctx, true);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (ok == true) {
      final body = <String, dynamic>{};

      for (final field in widget.fields) {
        final value = controllers[field.key]!.text.trim();

        if (value.isEmpty) continue;

        body[field.key] = field.numeric
            ? (num.tryParse(value) ?? 0)
            : value;
      }

      try {
        final isSettings = widget.endpoint == '/api/settings';

        final uri = Uri.parse(
          isSettings
              ? '$base/${Uri.encodeComponent(body['settingKey']?.toString() ?? '')}'
              : item == null
                  ? base
                  : '$base/${item['id']}',
        );

        final response =
            (item == null && !isSettings)
                ? await http.post(
                    uri,
                    headers: {
                      'Content-Type': 'application/json',
                    },
                    body: jsonEncode(body),
                  )
                : await http.put(
                    uri,
                    headers: {
                      'Content-Type': 'application/json',
                    },
                    body: jsonEncode(body),
                  );

        if (response.statusCode < 200 ||
            response.statusCode >= 300) {
          throw Exception(
            'Save failed (${response.statusCode}): ${response.body}',
          );
        }

        await load();
      } catch (e) {
        toast(e.toString());
      }
    }

    for (final controller in controllers.values) {
      controller.dispose();
    }
  }

  Future<void> changeState(Map<String, dynamic> row) async {
    final next = await showDialog<String>(
      context: context,
      builder: (ctx) {
        return SimpleDialog(
          title: const Text('Update workflow stage'),
          children: widget.stateValues.map((state) {
            return SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, state),
              child: Text(state.replaceAll('_', ' ')),
            );
          }).toList(),
        );
      },
    );

    if (next == null) return;

    try {
      final response = await http.patch(
        Uri.parse('$base/${row['id']}/state'),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          widget.stateField: next,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception(
          'Transition rejected (${response.statusCode})',
        );
      }

      await load();
    } catch (e) {
      toast(e.toString());
    }
  }

  Future<void> headerAction() async {
    if (widget.headerActionEndpoint == null) return;

    final uri =
        '${ApiConfig.baseUrl}${widget.headerActionEndpoint}';

    try {
      if (widget.headerActionEndpoint!.endsWith('/sessions')) {
        final controller = TextEditingController(
          text: 'POS / Main Counter',
        );

        final ok = await showDialog<bool>(
          context: context,
          builder: (ctx) {
            return AlertDialog(
              title: const Text('Open POS session'),
              content: TextField(
                controller: controller,
                decoration: const InputDecoration(
                  labelText: 'Session / configuration name',
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx, false),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(ctx, true),
                  child: const Text('Open session'),
                ),
              ],
            );
          },
        );

        if (ok != true) {
          controller.dispose();
          return;
        }

        final response = await http.post(
          Uri.parse(uri),
          headers: {
            'Content-Type': 'application/json',
          },
          body: jsonEncode({
            'name': 'POS-${DateTime.now().millisecondsSinceEpoch}',
            'configName': controller.text,
            'cashierName': 'Current user',
            'openingBalance': 0,
          }),
        );

        controller.dispose();

        if (response.statusCode < 200 ||
            response.statusCode >= 300) {
          throw Exception('Could not open session');
        }

        toast('POS session opened.');
      } else {
        final response = await http.get(Uri.parse(uri));

        if (response.statusCode != 200) {
          throw Exception('Could not load related records');
        }

        final list = (jsonDecode(response.body) as List)
            .map(
              (item) => Map<String, dynamic>.from(item as Map),
            )
            .toList();

        if (!mounted) return;

        await showDialog<void>(
          context: context,
          builder: (ctx) {
            return AlertDialog(
              title: Text(widget.headerActionLabel!),
              content: SizedBox(
                width: 560,
                height: 360,
                child: list.isEmpty
                    ? const Center(
                        child: Text('No records yet'),
                      )
                    : ListView.builder(
                        itemCount: list.length,
                        itemBuilder: (_, index) {
                          final record = list[index];

                          return ListTile(
                            title: Text(
                              record['productName']?.toString() ??
                                  record['name']?.toString() ??
                                  'Record ${record['id']}',
                            ),
                            subtitle: Text(
                              record.entries
                                  .where((entry) => entry.key != 'id')
                                  .take(3)
                                  .map(
                                    (entry) =>
                                        '${entry.key}: ${entry.value}',
                                  )
                                  .join(' · '),
                            ),
                          );
                        },
                      ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(ctx),
                  child: const Text('Close'),
                ),
              ],
            );
          },
        );
      }

      await load();
    } catch (e) {
      toast(e.toString());
    }
  }

  void toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  String display(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return '—';
    }

    if (value is num && value is! int) {
      return value.toStringAsFixed(2);
    }

    return value.toString().replaceAll('_', ' ');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ModuleTopBar(
          moduleIcon: widget.icon,
          moduleTitle: widget.title,
          tabs: const [],
          activeTabIndex: 0,
          onTabSelected: (_) {},
          onAppsPressed: widget.onMenuPressed ?? () {},
          trailingActions: widget.trailingActions,
        ),

        Padding(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 12),
          child: Row(
            children: [
              SizedBox(
                width: 300,
                height: 40,
                child: TextField(
                  onChanged: (value) {
                    query = value;
                    load();
                  },
                  decoration: InputDecoration(
                    prefixIcon: const Icon(Icons.search, size: 18),
                    hintText: 'Search ${widget.title.toLowerCase()}',
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),

              const Spacer(),

              if (widget.headerActionLabel != null)
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: OutlinedButton.icon(
                    onPressed: headerAction,
                    icon: const Icon(Icons.view_list),
                    label: Text(widget.headerActionLabel!),
                  ),
                ),

              FilledButton.icon(
                onPressed: () => edit(),
                icon: const Icon(Icons.add, size: 18),
                label: Text('New ${widget.title}'),
              ),
            ],
          ),
        ),

        Expanded(
          child: loading
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : error != null
                  ? Center(
                      child: Text(
                        error!,
                        style: TextStyle(
                          color: AppTheme.danger,
                        ),
                      ),
                    )
                  : rows.isEmpty
                      ? Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                widget.icon,
                                size: 44,
                                color: AppTheme.textMuted,
                              ),
                              const SizedBox(height: 10),
                              Text(
                                'No ${widget.title.toLowerCase()} records found',
                              ),
                              const SizedBox(height: 8),
                              FilledButton.icon(
                                onPressed: () => edit(),
                                icon: const Icon(Icons.add),
                                label: const Text('Create first record'),
                              ),
                            ],
                          ),
                        )
                      : ListView(
                          padding: const EdgeInsets.all(20),
                          children: [
                            Card(
                              clipBehavior: Clip.antiAlias,
                              child: SingleChildScrollView(
                                scrollDirection: Axis.horizontal,
                                child: DataTable(
                                  columns: [
                                    ...widget.columns.map((column) {
                                      return DataColumn(
                                        label: Text(
                                          column
                                              .replaceAll(
                                                RegExp(r'([A-Z])'),
                                                r' $1',
                                              )
                                              .replaceAll('_', ' ')
                                              .toUpperCase(),
                                        ),
                                      );
                                    }),
                                    const DataColumn(
                                      label: Text('ACTIONS'),
                                    ),
                                  ],
                                  rows: rows.map((row) {
                                    return DataRow(
                                      cells: [
                                        ...widget.columns.map((column) {
                                          return DataCell(
                                            Text(display(row[column])),
                                          );
                                        }),
                                        DataCell(
                                          Row(
                                            mainAxisSize: MainAxisSize.min,
                                            children: [
                                              if (widget.stateValues.isNotEmpty)
                                                IconButton(
                                                  tooltip: 'Change stage',
                                                  onPressed: () =>
                                                      changeState(row),
                                                  icon: const Icon(
                                                    Icons.sync_alt,
                                                  ),
                                                ),
                                              IconButton(
                                                tooltip: 'Edit',
                                                onPressed: () => edit(row),
                                                icon: const Icon(
                                                  Icons.edit_outlined,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    );
                                  }).toList(),
                                ),
                              ),
                            ),
                          ],
                        ),
        ),
      ],
    );
  }
}

class _Field {
  final String key;
  final String label;
  final bool required;
  final bool numeric;
  final bool multiline;

  const _Field(
    this.key,
    this.label, {
    this.required = false,
    this.numeric = false,
    this.multiline = false,
  });
}

// Users and Roles

class UsersRolesScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;
  final List<Widget> trailingActions;

  const UsersRolesScreen({
    super.key,
    this.onMenuPressed,
    this.trailingActions = const [],
  });

  @override
  State<UsersRolesScreen> createState() => _UsersRolesScreenState();
}

class _UsersRolesScreenState extends State<UsersRolesScreen> {
  List<Map<String, dynamic>> users = [];
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/admin/users'),
      );

      if (response.statusCode != 200) {
        throw Exception('Load failed');
      }

      if (mounted) {
        setState(() {
          users = (jsonDecode(response.body) as List)
              .map(
                (item) => Map<String, dynamic>.from(item as Map),
              )
              .toList();
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  Future<void> role(Map<String, dynamic> user) async {
    final value = await showDialog<String>(
      context: context,
      builder: (ctx) {
        return SimpleDialog(
          title: Text('Role for ${user['fullName']}'),
          children: ['OWNER', 'MANAGER', 'STAFF'].map((role) {
            return SimpleDialogOption(
              onPressed: () => Navigator.pop(ctx, role),
              child: Text(role),
            );
          }).toList(),
        );
      },
    );

    if (value == null) return;

    try {
      final response = await http.patch(
        Uri.parse(
          '${ApiConfig.baseUrl}/api/admin/users/${user['id']}/role',
        ),
        headers: {
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'role': value,
        }),
      );

      if (response.statusCode != 200) {
        throw Exception('Role update failed');
      }

      await load();
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ModuleTopBar(
          moduleIcon: Icons.admin_panel_settings_rounded,
          moduleTitle: 'Users & Roles',
          tabs: const [],
          activeTabIndex: 0,
          onTabSelected: (_) {},
          onAppsPressed: widget.onMenuPressed ?? () {},
          trailingActions: widget.trailingActions,
        ),

        Padding(
          padding: const EdgeInsets.all(20),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              'Manage account access and assign one of the roles currently supported by EthioRP.',
              style: TextStyle(
                color: AppTheme.textMuted,
              ),
            ),
          ),
        ),

        Expanded(
          child: loading
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : ListView(
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  children: users.map((user) {
                    return Card(
                      child: ListTile(
                        leading: const CircleAvatar(
                          child: Icon(Icons.person_outline),
                        ),
                        title: Text(
                          user['fullName']?.toString() ?? '',
                        ),
                        subtitle: Text(
                          '${user['email']} · ${user['businessName'] ?? ''}',
                        ),
                        trailing: OutlinedButton(
                          onPressed: () => role(user),
                          child: Text(
                            user['role']?.toString() ?? 'STAFF',
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ),
        ),
      ],
    );
  }
}

// System Settings

class SystemSettingsScreen extends StatelessWidget {
  final VoidCallback? onMenuPressed;
  final List<Widget> trailingActions;

  const SystemSettingsScreen({
    super.key,
    this.onMenuPressed,
    this.trailingActions = const [],
  });

  @override
  Widget build(BuildContext context) {
    return OperationalWorkspace(
      title: 'System Settings',
      icon: Icons.settings_rounded,
      endpoint: '/api/settings',
      onMenuPressed: onMenuPressed,
      trailingActions: trailingActions,
      columns: const [
        'settingKey',
        'settingValue',
        'groupName',
        'description',
      ],
      fields: const [
        _Field('settingKey', 'Setting key', required: true),
        _Field('settingValue', 'Value', multiline: true),
        _Field('groupName', 'Group'),
        _Field('description', 'Description', multiline: true),
      ],
      stateValues: const [],
      stateField: '',
    );
  }
}

// Reports and Analytics

class ReportsScreen extends StatefulWidget {
  final VoidCallback? onMenuPressed;
  final List<Widget> trailingActions;

  const ReportsScreen({
    super.key,
    this.onMenuPressed,
    this.trailingActions = const [],
  });

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  Map<String, dynamic> data = {};
  bool loading = true;

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    try {
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/api/reports/overview'),
      );

      if (response.statusCode != 200) {
        throw Exception('Report request failed');
      }

      if (mounted) {
        setState(() {
          data = Map<String, dynamic>.from(
            jsonDecode(response.body),
          );
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(e.toString())),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        ModuleTopBar(
          moduleIcon: Icons.analytics_rounded,
          moduleTitle: 'Reports & Analytics',
          tabs: const [],
          activeTabIndex: 0,
          onTabSelected: (_) {},
          onAppsPressed: widget.onMenuPressed ?? () {},
          trailingActions: widget.trailingActions,
        ),

        Expanded(
          child: loading
              ? const Center(
                  child: CircularProgressIndicator(),
                )
              : ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const Text(
                      'Operational overview',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w700,
                      ),
                    ),

                    const SizedBox(height: 6),

                    Text(
                      'Live counts and values from the CRM, Sales, Purchase, POS, Manufacturing and Quality records.',
                      style: TextStyle(
                        color: AppTheme.textMuted,
                      ),
                    ),

                    const SizedBox(height: 20),

                    Wrap(
                      spacing: 14,
                      runSpacing: 14,
                      children: data.entries.map((entry) {
                        return Container(
                          width: 220,
                          padding: const EdgeInsets.all(18),
                          decoration: BoxDecoration(
                            color: AppTheme.surface,
                            border: Border.all(
                              color: AppTheme.borderLight,
                            ),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                entry.key
                                    .replaceAll(
                                      RegExp(r'([A-Z])'),
                                      r' $1',
                                    )
                                    .toUpperCase(),
                                style: TextStyle(
                                  fontSize: 11,
                                  color: AppTheme.textMuted,
                                ),
                              ),

                              const SizedBox(height: 12),

                              Text(
                                entry.value.toString(),
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ],
                ),
        ),
      ],
    );
  }
}
