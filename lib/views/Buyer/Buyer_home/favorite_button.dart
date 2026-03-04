import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/views/Buyer/Favorite_Screen/favorite_provider.dart';

class FavoriteButton extends StatefulWidget {
  final String productId; // Can be serviceId or productId (same value)
  final bool initialIsFavorited;

  const FavoriteButton({
    super.key,
    required this.productId, // This is actually serviceId in the new API
    this.initialIsFavorited = false,
  });

  @override
  State<FavoriteButton> createState() => _FavoriteButtonState();
}

class _FavoriteButtonState extends State<FavoriteButton> {
  late bool _isFavorited;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _isFavorited = widget.initialIsFavorited;
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<FavoriteProvider>(
      builder: (context, favoriteProvider, child) {
        // Get current favorite status from provider (syncs with server)
        final providerStatus = favoriteProvider.isProductFavorited(
          widget.productId,
        );
        // Use provider status, but sync local state
        if (providerStatus != _isFavorited) {
          _isFavorited = providerStatus;
        }
        final isFavorited = providerStatus;
        // Check if THIS specific product is loading, not all products
        final isLoading =
            favoriteProvider.isProductLoading(widget.productId) || _isLoading;

        return GestureDetector(
          onTap: isLoading
              ? null
              : () => _toggleFavorite(context, favoriteProvider, isFavorited),
          child: Container(
            width: context.w(22),
            height: context.h(22),
            decoration: BoxDecoration(
              color: Colors.white,
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.2),
                  blurRadius: 4,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: Center(
              child: isLoading
                  ? SizedBox(
                      width: context.w(16),
                      height: context.h(16),
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Icon(
                      isFavorited ? Icons.favorite : Icons.favorite_border,
                      color: isFavorited ? Colors.red : Colors.grey,
                      size: context.sp(16),
                    ),
            ),
          ),
        );
      },
    );
  }

  Future<void> _toggleFavorite(
    BuildContext context,
    FavoriteProvider favoriteProvider,
    bool currentStatus,
  ) async {
    setState(() {
      _isLoading = true;
    });

    try {
      await favoriteProvider.toggleFavorite(widget.productId);

      // Update local state
      setState(() {
        _isFavorited = !currentStatus;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            !currentStatus ? AppStrings.addedToFavorites : AppStrings.removedFromFavorites,
          ),
          backgroundColor: Colors.green,
          duration: const Duration(seconds: 1),
        ),
      );
    } catch (error) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('${AppStrings.error}: ${error.toString()}'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 2),
        ),
      );
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }
}
