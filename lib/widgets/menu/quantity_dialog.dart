import 'package:delivery_app/widgets/common/app_widgets.dart';
import 'package:delivery_app/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:delivery_app/models/product_model.dart';
import 'package:flutter/services.dart';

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

/// Pide una cantidad con el teclado numérico.
/// Devuelve `null` si se cancela o si no se escribe un número mayor que 0.
Future<int?> showQuantityInputDialog(
  BuildContext context, {
  required String title,
  required int initialValue,
}) {
  return showDialog<int>(
    context: context,
    builder: (_) =>
        _QuantityInputDialog(title: title, initialValue: initialValue),
  );
}

class _QuantityInputDialog extends StatefulWidget {
  final String title;
  final int initialValue;

  const _QuantityInputDialog({required this.title, required this.initialValue});

  @override
  State<_QuantityInputDialog> createState() => _QuantityInputDialogState();
}

class _QuantityInputDialogState extends State<_QuantityInputDialog> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final text = widget.initialValue.toString();
    // El número inicia seleccionado para que al escribir se reemplace
    _controller = TextEditingController(text: text)
      ..selection = TextSelection(baseOffset: 0, extentOffset: text.length);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final int? quantity = int.tryParse(_controller.text);
    Navigator.pop(context, quantity != null && quantity > 0 ? quantity : null);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title, maxLines: 2),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w800),
        keyboardType: TextInputType.number,
        textInputAction: TextInputAction.done,
        inputFormatters: [
          FilteringTextInputFormatter.digitsOnly,
          LengthLimitingTextInputFormatter(2),
        ],
        decoration: const InputDecoration(
          labelText: 'Cantidad (1 a 99)',
          border: OutlineInputBorder(),
        ),
        onSubmitted: (_) => _submit(),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          style: TextButton.styleFrom(foregroundColor: AppColors.inkSoft),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
          onPressed: _submit,
          child: const Text('Aceptar'),
        ),
      ],
    );
  }
}
