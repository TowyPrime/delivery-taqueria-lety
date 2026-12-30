import 'package:delivery_app/widgets/common/app_widgets.dart';
import 'package:delivery_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:delivery_app/models/product_model.dart';

void showQuantityDialog(
  BuildContext context, {
  required ProductModel product,
  required String confirmLabel,
  required void Function(int quantity) onConfirm,
  String? note,
}) {
  int selectedQuantity = 1;

  showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(product.name, maxLines: 2),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${formatMoney(product.price)} c/u',
                  style: const TextStyle(color: AppColors.inkSoft),
                ),
                const SizedBox(height: 16),
                QuantityStepper(
                  large: true,
                  value: selectedQuantity,
                  onDecrement: selectedQuantity > 1
                      ? () => setDialogState(() => selectedQuantity--)
                      : null,
                  onIncrement: selectedQuantity < 99
                      ? () => setDialogState(() => selectedQuantity++)
                      : null,
                ),
                const SizedBox(height: 16),
                Text(
                  'Total: ${formatMoney(product.price * selectedQuantity)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.primary,
                  ),
                ),
                if (note != null) ...[
                  const SizedBox(height: 16),
                  _InfoNote(text: note),
                ],
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                style: TextButton.styleFrom(foregroundColor: AppColors.inkSoft),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
                onPressed: () {
                  Navigator.pop(dialogContext);
                  onConfirm(selectedQuantity);
                },
                child: Text(confirmLabel),
              ),
            ],
          );
        },
      );
    },
  );
}

class _InfoNote extends StatelessWidget {
  final String text;

  const _InfoNote({required this.text});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.accentSoft,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.info_outline_rounded,
            color: AppColors.warning,
            size: 20,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              text,
              style: const TextStyle(
                fontSize: 13,
                height: 1.35,
                color: AppColors.ink,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
