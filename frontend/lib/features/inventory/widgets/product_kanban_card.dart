import 'dart:convert';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../models/product_model.dart';

ImageProvider? productImageProvider(String? raw) {
  if (raw == null || raw.trim().isEmpty) return null;
  if (raw.startsWith('data:image')) {
    final comma = raw.indexOf(',');
    if (comma != -1) {
      try {
        final bytes = base64Decode(raw.substring(comma + 1));
        return MemoryImage(bytes);
      } catch (_) {
        return null;
      }
    }
  }
  return NetworkImage(raw);
}

class ProductKanbanCard extends StatelessWidget {
  final ProductModel product;
  final VoidCallback onTap;
  final VoidCallback onToggleFavorite;

  const ProductKanbanCard({
    super.key,
    required this.product,
    required this.onTap,
    required this.onToggleFavorite,
  });

  @override
  Widget build(BuildContext context) {
    final img = productImageProvider(product.imageUrl);

    return Material(
      color: AppTheme.surface,
      borderRadius: BorderRadius.circular(8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(8),
        child: Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: AppTheme.borderLight),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        InkWell(
                          onTap: onToggleFavorite,
                          child: Icon(
                            product.favorite
                                ? Icons.star_rounded
                                : Icons.star_outline_rounded,
                            size: 18,
                            color: product.favorite
                                ? AppTheme.warning
                                : AppTheme.textMuted,
                          ),
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            product.name,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 13.5,
                              fontWeight: FontWeight.w700,
                              color: AppTheme.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    if (product.variantCount > 1)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          '${product.variantCount} Variants',
                          style: TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            color: AppTheme.textDark,
                          ),
                        ),
                      )
                    else if (product.internalRef != null &&
                        product.internalRef!.isNotEmpty)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 3),
                        child: Text(
                          '[${product.internalRef}]',
                          style: TextStyle(
                            fontSize: 12,
                            color: AppTheme.textMuted,
                          ),
                        ),
                      ),
                    Text(
                      'Price: \$ ${product.salesPrice.toStringAsFixed(2)}',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: AppTheme.textDark,
                      ),
                    ),
                    if (product.productType == 'GOODS') ...[
                      const SizedBox(height: 2),
                      Text(
                        product.trackInventory
                            ? 'On hand: ${product.quantityOnHand.toStringAsFixed(2)}'
                            : 'Not tracked',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontStyle: product.trackInventory
                              ? FontStyle.normal
                              : FontStyle.italic,
                          color: AppTheme.textMuted,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Container(
                width: 68,
                height: 68,
                decoration: BoxDecoration(
                  color: AppTheme.surfaceMuted,
                  borderRadius: BorderRadius.circular(6),
                  border: Border.all(color: AppTheme.borderLight),
                  image: img != null
                      ? DecorationImage(image: img, fit: BoxFit.cover)
                      : null,
                ),
                child: img == null
                    ? Icon(
                        Icons.inventory_2_outlined,
                        color: AppTheme.textSubtle,
                        size: 28,
                      )
                    : null,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
