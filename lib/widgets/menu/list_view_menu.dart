import 'package:delivery_app/widgets/common/app_widgets.dart';
import 'package:delivery_app/widgets/menu/package_detail_sheet.dart';
import 'package:delivery_app/theme/app_theme.dart';
import 'package:delivery_app/widgets/menu/quantity_dialog.dart';
import 'package:flutter/material.dart';
import 'package:delivery_app/models/product_model.dart';
import 'package:delivery_app/providers/cart_provider.dart';
import 'package:delivery_app/screens/menu/build_plate_screen.dart';

class ListViewMenu extends StatelessWidget {
  final VoidCallback? onGoToCart;

  const ListViewMenu({
    super.key,
    required this.filteredProducts,
    required this.cartProvider,
    required this.allProducts,
    this.onGoToCart,
  });

  final List<ProductModel> filteredProducts;
  final CartProvider cartProvider;
  final List<ProductModel> allProducts;

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      padding: const EdgeInsets.only(top: 4, bottom: AppSpacing.fabClearance),
      itemCount: filteredProducts.length,
      separatorBuilder: (_, _) => const SizedBox(height: 10),
      itemBuilder: (context, index) {
        final product = filteredProducts[index];

        void onAdd() => handleProductSelection(
          context: context,
          product: product,
          cartProvider: cartProvider,
          onGoToCart: onGoToCart,
        );

        return Card(
          child: InkWell(
            onTap: onAdd,
            child: Padding(
              padding: const EdgeInsets.all(10),
              child: Row(
                children: [
                  ProductThumb(url: product.photoUrl, width: 76, height: 76),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          product.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (product.description.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            product.description,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 13,
                              height: 1.3,
                              color: AppColors.inkSoft,
                            ),
                          ),
                        ],
                        const SizedBox(height: 6),
                        Text(
                          formatMoney(product.price),
                          style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton.filled(
                    tooltip: 'Agregar ${product.name}',
                    onPressed: onAdd,
                    style: IconButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: Colors.white,
                    ),
                    icon: const Icon(Icons.add_rounded),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Punto de entrada único para "agregar" un producto, usado por el menú y por
/// la pantalla de inicio. Decide el flujo según la categoría.
void handleProductSelection({
  required BuildContext context,
  required ProductModel product,
  required CartProvider cartProvider,
  VoidCallback? onGoToCart,
}) {
  final category = product.category.toLowerCase();
  if (product.isPackage) {
    showPackageDetailSheet(
      context,
      product: product,
      onAdd: (int quantity) {
        cartProvider.addProduct(product, quantity);
        _showAddedSnackBar(context, product.name, onGoToCart);
      },
    );
    return;
  }
  if (category == 'tacos') {
    // Los tacos siempre van dentro de un plato: pedimos cantidad y armamos el plato.
    showQuantityDialog(
      context,
      product: product,
      confirmLabel: 'Armar plato',
      note:
          'Los tacos se piden dentro de un plato. Te llevamos a armarlo con esta cantidad.',
      onConfirm: (quantity) {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => BuildPlateScreen(
              initialProductId: product.id,
              initialProductQuantity: quantity,
            ),
          ),
        );
      },
    );
  } else if (category == 'orden') {
    _showOrderDialog(context, product, cartProvider, onGoToCart);
  } else {
    showQuantityDialog(
      context,
      product: product,
      confirmLabel: 'Agregar',
      onConfirm: (quantity) async {
        cartProvider.addProduct(product, quantity);
        _showAddedSnackBar(context, product.name, onGoToCart);
      },
    );
  }
}

void _showAddedSnackBar(
  BuildContext context,
  String productName,
  VoidCallback? onGoToCart,
) {
  showAppSnackBar(
    context,
    '$productName agregado al carrito',
    kind: SnackKind.success,
    actionLabel: onGoToCart != null ? 'Ver carrito' : null,
    onAction: onGoToCart,
  );
}

void _showOrderDialog(
  BuildContext context,
  ProductModel product,
  CartProvider cartProvider,
  VoidCallback? onGoToCart,
) {
  final int quantity = 1;

  showDialog(
    context: context,
    builder: (BuildContext dialogContext) {
      return AlertDialog(
        title: const Text('Agregar a tu carrito'),
        content: Text(
          '¿Deseas agregar ${product.name} por ${formatMoney(product.price)}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            style: TextButton.styleFrom(foregroundColor: AppColors.inkSoft),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(minimumSize: const Size(0, 44)),
            onPressed: () async {
              Navigator.pop(dialogContext);

              cartProvider.addProduct(product, quantity);
              _showAddedSnackBar(context, product.name, onGoToCart);
            },
            child: const Text('Agregar'),
          ),
        ],
      );
    },
  );
}
