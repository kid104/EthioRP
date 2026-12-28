import 'package:material_ui/material_ui.dart';
import '../../../core/theme/app_theme.dart';
import '../models/purchase_models.dart';

class PurchaseAnalysisPage extends StatelessWidget {
  final List<PurchaseOrderModel> orders;
  const PurchaseAnalysisPage({super.key, required this.orders});

  @override
  Widget build(BuildContext context) {
    final confirmed = orders.where((o) => o.state == 'PURCHASE_ORDER').toList();
    final totalSpend = confirmed.fold<double>(0, (s, o) => s + o.untaxedTotal);

    return Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Purchase Analysis', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              _statCard('Confirmed Orders', '${confirmed.length}'),
              _statCard('Total RFQs', '${orders.length}'),
              _statCard('Untaxed Total Spend', totalSpend.toStringAsFixed(2)),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: confirmed.isEmpty
                ? Center(child: Text('Confirm a purchase order to view spend analysis.', style: TextStyle(color: AppTheme.textMuted)))
                : Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.surface,
                      borderRadius: BorderRadius.circular(6),
                      border: Border.all(color: AppTheme.borderLight),
                    ),
                    child: ListView.separated(
                      itemCount: confirmed.length,
                      separatorBuilder: (_, __) => const Divider(),
                      itemBuilder: (_, i) {
                        final o = confirmed[i];
                        final maxVal = confirmed.map((e) => e.untaxedTotal).fold<double>(1, (a, b) => a > b ? a : b);
                        final ratio = (o.untaxedTotal / maxVal).clamp(0.05, 1.0);
                        return Row(
                          children: [
                            SizedBox(width: 90, child: Text(o.reference, style: const TextStyle(fontWeight: FontWeight.w600))),
                            SizedBox(width: 160, child: Text(o.vendorName ?? '-', overflow: TextOverflow.ellipsis)),
                            Expanded(
                              child: Stack(
                                children: [
                                  Container(height: 22, color: const Color(0xFFF3F4F6)),
                                  FractionallySizedBox(
                                    widthFactor: ratio,
                                    child: Container(height: 22, color: const Color(0xFF60A5FA)),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            SizedBox(width: 90, child: Text(o.untaxedTotal.toStringAsFixed(2), textAlign: TextAlign.right)),
                          ],
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _statCard(String label, String value) {
    return Container(
      width: 220,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surface,
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppTheme.borderLight),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: TextStyle(fontSize: 12.5, color: AppTheme.textMuted)),
          const SizedBox(height: 6),
          Text(value, style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: AppTheme.textDark)),
        ],
      ),
    );
  }
}
