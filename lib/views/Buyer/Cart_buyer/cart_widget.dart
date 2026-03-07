import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/app/config.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/views/Buyer/Buyer_home/buyer_home_model.dart';
import 'package:wood_service/views/Buyer/Cart_buyer/buyer_cart_model.dart';
import 'package:wood_service/views/Buyer/Cart_buyer/buyer_cart_provider.dart';
import 'package:wood_service/views/Buyer/Cart_buyer/cart_checkout_bottom_sheet.dart';

class QuantityStepper extends StatefulWidget {
  final int quantity;
  final int maxQuantity;
  final ValueChanged<int> onChanged;
  final bool disabled;

  const QuantityStepper({
    super.key,
    required this.quantity,
    this.maxQuantity = 99,
    required this.onChanged,
    this.disabled = false,
  });

  @override
  State<QuantityStepper> createState() => _QuantityStepperState();
}

class _QuantityStepperState extends State<QuantityStepper> {
  late int _quantity;

  @override
  void initState() {
    super.initState();
    _quantity = widget.quantity;
  }

  void _decrement() {
    if (_quantity > 1 && !widget.disabled) {
      setState(() {
        _quantity--;
      });
      widget.onChanged(_quantity);
    }
  }

  void _increment() {
    if (_quantity < widget.maxQuantity && !widget.disabled) {
      setState(() {
        _quantity++;
      });
      widget.onChanged(_quantity);
    }
  }

  @override
  void didUpdateWidget(covariant QuantityStepper oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Always sync with parent widget's quantity to handle cart reloads
    if (_quantity != widget.quantity) {
      setState(() {
        _quantity = widget.quantity;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: widget.disabled ? Colors.grey[100] : const Color(0xffF6DCC9),
        borderRadius: context.borderRadius(25),
        border: Border.all(
          color: widget.disabled ? Colors.grey[300]! : Colors.grey[300]!,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _buildButton(
            icon: Icons.remove,
            isEnabled: _quantity > 1 && !widget.disabled,
            onTap: _decrement,
            isLeft: true,
          ),
          Container(
            width: context.w(40),
            height: context.h(36),
            color: Colors.transparent,
            child: Center(
              child: Text(
                '$_quantity',
                style: TextStyle(
                  fontSize: context.sp(14),
                  fontWeight: FontWeight.w600,
                  color: widget.disabled ? Colors.grey : Colors.black,
                ),
              ),
            ),
          ),
          _buildButton(
            icon: Icons.add,
            isEnabled: _quantity < widget.maxQuantity && !widget.disabled,
            onTap: _increment,
            isLeft: false,
          ),
        ],
      ),
    );
  }

  Widget _buildButton({
    required IconData icon,
    required bool isEnabled,
    required VoidCallback onTap,
    required bool isLeft,
  }) {
    return Builder(
      builder: (context) {
        final r = context.r(25);
        return Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: isEnabled ? onTap : null,
            borderRadius: BorderRadius.only(
              topLeft: isLeft ? Radius.circular(r) : Radius.zero,
              bottomLeft: isLeft ? Radius.circular(r) : Radius.zero,
              topRight: !isLeft ? Radius.circular(r) : Radius.zero,
              bottomRight: !isLeft ? Radius.circular(r) : Radius.zero,
            ),
            child: Container(
              width: context.w(36),
              height: context.h(36),
              decoration: BoxDecoration(
                color: isEnabled ? Colors.white : Colors.grey[100],
                borderRadius: BorderRadius.only(
                  topLeft: isLeft ? Radius.circular(r) : Radius.zero,
                  bottomLeft: isLeft ? Radius.circular(r) : Radius.zero,
                  topRight: !isLeft ? Radius.circular(r) : Radius.zero,
                  bottomRight: !isLeft ? Radius.circular(r) : Radius.zero,
                ),
              ),
              child: Icon(
                icon,
                size: context.sp(18),
                color: isEnabled ? Colors.brown : Colors.grey,
              ),
            ),
          ),
        );
      },
    );
  }
}

String _getProductImageUrl(BuyerProductModel? product) {
  if (product == null) return 'https://via.placeholder.com/80';
  String? url;
  if (product.featuredImage != null && product.featuredImage!.isNotEmpty) {
    url = product.featuredImage!;
  } else if (product.imageGallery.isNotEmpty) {
    url = product.imageGallery.first;
  }
  if (url == null || url.isEmpty) return 'https://via.placeholder.com/80';
  // API may return localhost URLs; replace with app base URL so images load on device
  if (url.contains('localhost:')) {
    final uri = Uri.parse(url);
    url = '${Config.baseUrl}${uri.path}';
  }
  return url;
}

Widget buildCartItemCard(BuildContext context, BuyerCartItem item, int index) {
  final product = item.product;
  final isOutOfStock = !item.isInStock;

  return Dismissible(
    key: ValueKey('${item.id}_$index'),
    direction: DismissDirection.endToStart,
    background: Builder(
      builder: (context) => Container(
        alignment: Alignment.centerRight,
        decoration: BoxDecoration(
          color: Colors.red.shade600,
          borderRadius: context.borderRadius(12),
        ),
        child: Padding(
          padding: context.paddingOnly(right: 20),
          child: Icon(
            Icons.delete_forever,
            color: Theme.of(context).colorScheme.onPrimary,
          ),
        ),
      ),
    ),
    onDismissed: (_) => _removeItemWithUndo(context, item, index),
    child: Container(
      margin: context.paddingSym(horizontal: 16, vertical: 5),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: context.borderRadius(14),
        boxShadow: [
          BoxShadow(
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.04),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
        border: isOutOfStock
            ? Border.all(color: Colors.red.shade200, width: 1)
            : null,
      ),
      child: Padding(
        padding: context.paddingAll(10),
        child: Row(
          children: [
            Stack(
              children: [
                ClipRRect(
                  borderRadius: context.borderRadius(12),
                  child: Image.network(
                    _getProductImageUrl(product),
                    width: context.w(80),
                    height: context.h(80),
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: context.w(80),
                      height: context.h(80),
                      color: Theme.of(
                        context,
                      ).colorScheme.onSurface.withOpacity(0.2),
                      child: const Icon(Icons.image, color: Colors.grey),
                    ),
                  ),
                ),
                if (isOutOfStock)
                  Positioned.fill(
                    child: Container(
                      decoration: BoxDecoration(
                        color: Theme.of(
                          context,
                        ).colorScheme.onSurface.withOpacity(0.5),
                        borderRadius: context.borderRadius(12),
                      ),
                      child: Center(
                        child: Container(
                          padding: context.paddingSym(
                            horizontal: 6,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Theme.of(context).colorScheme.error,
                            borderRadius: context.borderRadius(4),
                          ),
                          child: Text(
                            AppStrings.outOfStock,
                            style: TextStyle(
                              fontSize: context.sp(8),
                              color: Theme.of(context).colorScheme.onPrimary,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            SizedBox(width: context.w(12)),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product?.title ?? AppStrings.unknownProduct,
                              style: TextStyle(
                                fontWeight: FontWeight.w700,
                                fontSize: context.sp(15),
                              ),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                            const SizedBox(height: 2),
                            if (product?.shortDescription != null)
                              Text(
                                product!.shortDescription,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: Theme.of(
                                    context,
                                  ).colorScheme.onSurface.withOpacity(0.6),
                                  fontSize: context.sp(12),
                                ),
                              ),
                          ],
                        ),
                      ),
                      InkWell(
                        onTap: () async {
                          final cartVM = Provider.of<BuyerCartViewModel>(
                            context,
                            listen: false,
                          );
                          await cartVM.removeFromCart(item.id);
                        },
                        child: Icon(
                          Icons.delete_outline,
                          size: context.sp(16),
                          color: Theme.of(
                            context,
                          ).colorScheme.onSurface.withOpacity(0.5),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: context.h(8)),
                  Row(
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '\$${item.subtotal.toStringAsFixed(2)}',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: context.sp(16),
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          Text(
                            '\$${item.price.toStringAsFixed(2)} × ${item.quantity}',
                            style: TextStyle(
                              fontSize: context.sp(11),
                              color: Theme.of(
                                context,
                              ).colorScheme.onSurface.withOpacity(0.6),
                            ),
                          ),
                          if (isOutOfStock)
                            Text(
                              '${AppStrings.onlyAvailable.replaceAll('%s', '${product?.stockQuantity ?? 0}')}',
                              style: TextStyle(
                                fontSize: context.sp(10),
                                color: Theme.of(context).colorScheme.error,
                              ),
                            ),
                        ],
                      ),
                      const Spacer(),
                      QuantityStepper(
                        quantity: item.quantity,
                        maxQuantity: product?.stockQuantity ?? 99,
                        onChanged: (q) => updateQuantity(context, item.id, q),
                        disabled: isOutOfStock,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

void _removeItemWithUndo(
  BuildContext context,
  BuyerCartItem removedItem,
  int index,
) async {
  final cartViewModel = Provider.of<BuyerCartViewModel>(context, listen: false);
  final itemId = removedItem.id;
  final productTitle = removedItem.product?.title ?? 'Item';

  try {
    // Store the item for undo BEFORE removing
    final itemToRestore = BuyerCartItem(
      id: removedItem.id,
      productId: removedItem.productId,
      serviceId: removedItem.serviceId,
      quantity: removedItem.quantity,
      selectedVariant: removedItem.selectedVariant,
      selectedSize: removedItem.selectedSize,
      selectedVariants: removedItem.selectedVariants,
      price: removedItem.price,
      subtotal: removedItem.subtotal,
      product: removedItem.product,
      addedAt: removedItem.addedAt,
    );

    // Remove from ViewModel immediately
    await cartViewModel.removeFromCart(itemId);

    // Show undo snackbar
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
    final snackBar = SnackBar(
      content: Text('${AppStrings.itemRemoved.replaceAll('%s', productTitle)}'),
      action: SnackBarAction(
        label: AppStrings.undo,
        onPressed: () async {
          try {
            final productType =
                itemToRestore.product?.productType ?? 'Ready Product';
            await cartViewModel.addToCart(
              serviceId: itemToRestore.serviceId ?? itemToRestore.productId,
              quantity: itemToRestore.quantity,
              selectedVariant: itemToRestore.selectedVariant,
              selectedSize: itemToRestore.selectedSize,
              productType: productType,
            );
          } catch (error) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text('${AppStrings.failedToUndo}: $error'),
                backgroundColor: Theme.of(context).colorScheme.error,
              ),
            );
          }
        },
        textColor: Theme.of(context).colorScheme.onPrimary,
      ),
      duration: const Duration(seconds: 4),
      backgroundColor: Theme.of(context).colorScheme.primary,
    );

    ScaffoldMessenger.of(context).showSnackBar(snackBar);
  } catch (error) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${AppStrings.failedToRemoveItem}: $error'),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
  }
}

void updateQuantity(
  BuildContext context,
  String itemId,
  int newQuantity,
) async {
  final cartViewModel = Provider.of<BuyerCartViewModel>(context, listen: false);

  try {
    await cartViewModel.updateCartItem(itemId, newQuantity);
  } catch (error) {
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            '${AppStrings.failedToUpdateQuantity}: $error',
            style: TextStyle(color: Theme.of(context).colorScheme.onPrimary),
          ),
          backgroundColor: Theme.of(context).colorScheme.error,
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}

Widget buildSummaryLine(String label, double amount, BuildContext context) {
  return Row(
    children: [
      Text(
        label,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
          fontSize: context.sp(12),
        ),
      ),
      const Spacer(),
      Text(
        '\$${amount.toStringAsFixed(2)}',
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: context.sp(12),
          fontWeight: FontWeight.w600,
        ),
      ),
    ],
  );
}

void clearCartConfirm(BuildContext context, BuyerCartViewModel cartViewModel) {
  if (cartViewModel.cartItems.isEmpty) return;

  showDialog(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(
        AppStrings.clearCart,
        style: TextStyle(
          color: Theme.of(context).colorScheme.onSurface,
          fontSize: context.sp(18),
        ),
      ),
      content: Text(
        AppStrings.removeAllItemsFromCart,
        style: TextStyle(
          fontSize: context.sp(14),
          color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: Text(
            AppStrings.cancel,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface.withOpacity(0.6),
            ),
          ),
        ),
        TextButton(
          onPressed: () async {
            Navigator.pop(context);
            try {
              await cartViewModel.clearCart();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    AppStrings.cartClearedSuccessfully,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                ),
              );
            } catch (error) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(
                    '${AppStrings.failedToClearCart}: $error',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimary,
                    ),
                  ),
                  backgroundColor: Theme.of(context).colorScheme.error,
                ),
              );
            }
          },
          child: Text(
            AppStrings.clear,
            style: TextStyle(
              fontSize: context.sp(14),
              color: Theme.of(context).colorScheme.onPrimary,
            ),
          ),
        ),
      ],
    ),
  );
}

Center emptyCart(BuildContext context) {
  return Center(
    child: Padding(
      padding: context.paddingSym(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: context.w(86),
            color: Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
          ),
          SizedBox(height: context.h(18)),
          Text(
            AppStrings.cartEmpty,
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurface,
              fontSize: context.sp(16),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    ),
  );
}

Widget buildHeaderBar(BuyerCartViewModel cartViewModel, BuildContext context) {
  return Container(
    color: Theme.of(context).colorScheme.surface,
    padding: context.paddingSym(horizontal: 16, vertical: 8),
    child: Row(
      children: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${cartViewModel.cartItems.length} ${cartViewModel.cartItems.length == 1 ? AppStrings.productSingular : AppStrings.productPlural} · ${cartViewModel.cartCount} ${cartViewModel.cartCount == 1 ? AppStrings.item : AppStrings.items}',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                fontSize: context.sp(14),
                color: Theme.of(context).colorScheme.onSurface,
              ),
            ),
            if (cartViewModel.outOfStockItems.isNotEmpty)
              Text(
                AppStrings.outOfStockCount.replaceAll(
                  '%s',
                  '${cartViewModel.outOfStockItems.length}',
                ),
                style: TextStyle(
                  fontSize: context.sp(11),
                  color: Theme.of(context).colorScheme.error,
                ),
              ),
          ],
        ),
        const Spacer(),
        TextButton.icon(
          onPressed: cartViewModel.cartItems.isEmpty
              ? null
              : () => clearCartConfirm(context, cartViewModel),
          icon: Icon(
            Icons.delete_outline,
            size: context.sp(18),
            color: cartViewModel.cartItems.isEmpty
                ? Theme.of(context).colorScheme.onSurface
                : Theme.of(context).colorScheme.error,
          ),
          label: Text(
            AppStrings.clear,
            style: TextStyle(
              color: cartViewModel.cartItems.isEmpty
                  ? Theme.of(context).colorScheme.onSurface
                  : Theme.of(context).colorScheme.error,
            ),
          ),
        ),
      ],
    ),
  );
}

void showOutOfStockDialog(
  List<BuyerCartItem> outOfStockItems,
  BuildContext context,
  BuyerCartViewModel cartViewModel,
) {
  showDialog(
    context: context,
    builder: (ctx) => Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.error_outline,
              color: Theme.of(context).colorScheme.error,
              size: 44,
            ),
            const SizedBox(height: 5),
            Text(
              'Some items are out of stock',
              style: TextStyle(color: Theme.of(context).colorScheme.onSurface),
            ),
            const SizedBox(height: 12),
            ...outOfStockItems.map(
              (item) => ListTile(
                leading: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    item.product?.featuredImage ??
                        item.product?.imageGallery.firstOrNull ??
                        'https://via.placeholder.com/44',
                    width: 44,
                    height: 44,
                    fit: BoxFit.cover,
                    errorBuilder: (context, error, stackTrace) => Container(
                      width: 44,
                      height: 44,
                      color: Colors.grey[200],
                      child: const Icon(Icons.image, color: Colors.grey),
                    ),
                  ),
                ),
                title: Text(
                  item.product?.title ?? 'Unknown Product',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  'Available: ${item.product?.stockQuantity ?? 0}',
                  style: TextStyle(color: Theme.of(context).colorScheme.error),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                const SizedBox(width: 7),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () async {
                      try {
                        // Remove all out of stock items
                        for (final item in outOfStockItems) {
                          await cartViewModel.removeFromCart(item.id);
                        }
                        Navigator.pop(ctx);

                        // Proceed to checkout if items remain
                        if (cartViewModel.cartItems.isNotEmpty) {
                          proceedToCheckout(context, cartViewModel);
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('All items were out of stock'),
                              backgroundColor: Theme.of(
                                context,
                              ).colorScheme.error,
                            ),
                          );
                        }
                      } catch (error) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text('Failed to remove items: $error'),
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.error,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Theme.of(context).colorScheme.primary,
                    ),
                    child: const Text('Remove & Checkout'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}

void proceedToCheckout(BuildContext context, BuyerCartViewModel cartViewModel) {
  final outOfStockItems = cartViewModel.outOfStockItems;

  if (outOfStockItems.isNotEmpty) {
    showOutOfStockDialog(outOfStockItems, context, cartViewModel);
    return;
  }

  if (cartViewModel.cartItems.isEmpty) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(AppStrings.cartEmpty),
        backgroundColor: Theme.of(context).colorScheme.error,
      ),
    );
    return;
  }

  showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Theme.of(context).colorScheme.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (_) => CartCheckoutBottomSheet(),
  );
}
