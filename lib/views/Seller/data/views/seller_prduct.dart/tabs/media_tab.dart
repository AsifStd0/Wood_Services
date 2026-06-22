import 'dart:io';

import 'package:flutter/material.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/views/Seller/data/views/seller_prduct.dart/seller_product_provider.dart';

class MediaTab extends StatefulWidget {
  const MediaTab({super.key});

  @override
  State<MediaTab> createState() => _MediaTabState();
}

class _MediaTabState extends State<MediaTab> {
  @override
  Widget build(BuildContext context) {
    final productProvider = context.watch<SellerProductProvider>();

    return Stack(
      children: [
        SingleChildScrollView(
          padding: context.paddingAll(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildSectionHeader(
                context,
                AppStrings.mediaGallery,
                AppStrings.uploadProductMedia,
              ),
              SizedBox(height: context.h(24)),

              // Featured Image
              _buildMediaSection(
                context,
                AppStrings.featuredImage,
                AppStrings.mainProductImageRequired,
                _buildFeaturedImageSection(
                  context,
                  productProvider,
                  productProvider.product.images,
                ),
              ),
              SizedBox(height: context.h(32)),

              // Existing Images (for edit mode)
              if (productProvider.existingImageUrls.isNotEmpty) ...[
                _buildMediaSection(
                  context,
                AppStrings.existingImages,
                AppStrings.currentProductImages,
                  _buildExistingImagesSection(
                    context,
                    productProvider,
                    productProvider.existingImageUrls,
                  ),
                ),
                SizedBox(height: context.h(32)),
              ],

              // Image Gallery
              _buildMediaSection(
                context,
                AppStrings.imageGallery,
                AppStrings.additionalProductImages,
                _buildImageGallery(
                  productProvider,
                  productProvider.product.images,
                ),
              ),
              SizedBox(height: context.h(32)),

              // Uploaded Images Preview
              if (productProvider.selectedImages.isNotEmpty) ...[
                _buildUploadedImagesPreview(
                  productProvider,
                  productProvider.product.images,
                ),
                SizedBox(height: context.h(32)),
              ],

              // Validation message
              if (productProvider.currentTabIndex == 4 &&
                  productProvider.selectedImages.isEmpty &&
                  productProvider.existingImageUrls.isEmpty)
                Container(
                  padding: context.paddingAll(12),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withOpacity(0.15),
                    borderRadius: context.borderRadius(8),
                    border: Border.all(color: AppColors.warning),
                  ),
                  child: Row(
                    children: [
                      Icon(Icons.warning, color: AppColors.warning, size: context.sp(24)),
                      SizedBox(width: context.w(8)),
                      Expanded(
                        child: Text(
                          AppStrings.uploadOneImageRequired.replaceFirst('%s', productProvider.isEditMode ? AppStrings.updating : AppStrings.publishing),
                          style: TextStyle(color: AppColors.warning, fontSize: context.sp(14)),
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),

        // Loading overlay
        if (productProvider.isLoading)
          Container(
            color: Theme.of(context).colorScheme.scrim.withOpacity(0.7),
            child: Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    productProvider.isLoading
                        // isUploadingImages
                        ? 'Uploading images...'
                        : 'Publishing product...',
                    style: TextStyle(color: Colors.white),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildFeaturedImageSection(
    BuildContext context,
    SellerProductProvider provider,
    List<File> images,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    // Check if we have existing featured image URL
    final hasExistingFeatured = provider.existingImageUrls.isNotEmpty;
    final existingFeaturedUrl = hasExistingFeatured
        ? provider.existingImageUrls.first
        : null;

    return GestureDetector(
      onTap: () => provider.pickFeaturedImage(),
      child: Container(
        height: 200,
        decoration: BoxDecoration(
          color: colorScheme.surface.withOpacity(0.5),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color:
                (provider.featuredImage == null && existingFeaturedUrl == null)
                ? colorScheme.error.withOpacity(0.5)
                : colorScheme.outline.withOpacity(0.3),
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: provider.featuredImage != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.file(
                  provider.featuredImage!,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  height: double.infinity,
                ),
              )
            : existingFeaturedUrl != null
            ? Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Image.network(
                      existingFeaturedUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                      errorBuilder: (context, error, stackTrace) {
                        return Container(
                          color: Colors.grey[200],
                          child: const Icon(
                            Icons.image_not_supported,
                            color: Colors.grey,
                            size: 48,
                          ),
                        );
                      },
                    ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: () async {
                        try {
                          await provider.removeExistingImageUrl(
                            existingFeaturedUrl,
                          );
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Image removed successfully'),
                                backgroundColor: Colors.green,
                                duration: Duration(seconds: 2),
                              ),
                            );
                          }
                        } catch (e) {
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  provider.errorMessage ??
                                      'Failed to remove image',
                                ),
                                backgroundColor: Colors.red,
                                duration: const Duration(seconds: 3),
                              ),
                            );
                          }
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: colorScheme.error.withOpacity(0.8),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          size: 16,
                          color: colorScheme.onSurface,
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.add_photo_alternate_rounded,
                    size: 48,
                    color: colorScheme.onSurface.withOpacity(0.7),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Add Featured Image',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Recommended: 800x800px, Max 5MB',
                    style: TextStyle(
                      fontSize: 12,
                      color: colorScheme.onSurface.withOpacity(0.7),
                    ),
                  ),
                  if (provider.featuredImage == null &&
                      existingFeaturedUrl == null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(
                        '* Required',
                        style: TextStyle(
                          fontSize: 12,
                          color: colorScheme.error,
                        ),
                      ),
                    ),
                ],
              ),
      ),
    );
  }

  Widget _buildImageGallery(SellerProductProvider provider, List<File> images) {
    return Column(
      children: [
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1,
          ),
          itemCount: provider.selectedImages.length + 1,
          itemBuilder: (context, index) {
            if (index == 0) {
              return _buildAddImageButton(provider, images);
            }
            final imageIndex = index - 1;
            if (imageIndex < provider.selectedImages.length) {
              return _buildImageThumbnail(provider, imageIndex, images);
            }
            return Container();
          },
        ),
        const SizedBox(height: 16),
        if (provider.selectedImages.length < 10)
          ElevatedButton.icon(
            onPressed: () => provider.pickMultipleImages(),
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add More Images'),
            style: ElevatedButton.styleFrom(
              minimumSize: const Size(double.infinity, 48),
            ),
          ),
      ],
    );
  }

  Widget _buildAddImageButton(
    SellerProductProvider provider,
    List<File> images,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return GestureDetector(
      onTap: () => provider.pickMultipleImages(),
      child: Container(
        decoration: BoxDecoration(
          color: colorScheme.surface.withOpacity(0.5),
          borderRadius: BorderRadius.circular(8),
          border: Border.all(
            color: colorScheme.outline.withOpacity(0.3),
            width: 2,
            style: BorderStyle.solid,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_rounded,
              size: 24,
              color: colorScheme.onSurface.withOpacity(0.7),
            ),
            const SizedBox(height: 4),
            Text(
              'Add Image',
              style: TextStyle(
                fontSize: 10,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
            const SizedBox(height: 2),
            Text(
              '${provider.selectedImages.length}/10',
              style: TextStyle(
                fontSize: 8,
                color: colorScheme.onSurface.withOpacity(0.7),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildImageThumbnail(
    SellerProductProvider provider,
    int index,
    List<File> images,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isFeatured =
        provider.featuredImage != null &&
        provider.selectedImages[index].path == provider.featuredImage!.path;

    return Stack(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: Image.file(
            provider.selectedImages[index],
            fit: BoxFit.cover,
            width: double.infinity,
            height: double.infinity,
          ),
        ),
        Positioned(
          top: 4,
          right: 4,
          child: GestureDetector(
            onTap: () => provider.removeImage(index),
            child: Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: colorScheme.error.withOpacity(0.8),
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.close_rounded,
                size: 12,
                color: colorScheme.onSurface,
              ),
            ),
          ),
        ),
        if (isFeatured)
          Positioned(
            top: 4,
            left: 4,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              decoration: BoxDecoration(
                color: colorScheme.primary,
                borderRadius: BorderRadius.circular(4),
              ),
              child: Text(
                'Featured',
                style: TextStyle(
                  fontSize: 8,
                  color: colorScheme.onSurface,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildUploadedImagesPreview(
    SellerProductProvider provider,
    List<File> images,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Selected Images (${provider.selectedImages.length})',
          style: _buildLabelStyle(context: context, fontSize: 16),
        ),
        SizedBox(height: 8),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: provider.selectedImages.asMap().entries.map((entry) {
              final index = entry.key;
              final image = entry.value;
              final isFeatured =
                  provider.featuredImage != null &&
                  image.path == provider.featuredImage!.path;

              return Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Stack(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(8),
                        image: DecorationImage(
                          image: FileImage(image),
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Positioned(
                      top: 4,
                      right: 4,
                      child: GestureDetector(
                        onTap: () => provider.removeImage(index),
                        child: Container(
                          padding: const EdgeInsets.all(2),
                          decoration: BoxDecoration(
                            color: colorScheme.surface.withOpacity(0.8),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.close_rounded,
                            size: 12,
                            color: colorScheme.onSurface,
                          ),
                        ),
                      ),
                    ),
                    if (isFeatured)
                      Positioned(
                        top: 4,
                        left: 4,
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 1,
                          ),
                          decoration: BoxDecoration(
                            color: colorScheme.primary,
                            borderRadius: BorderRadius.circular(3),
                          ),
                          child: Text(
                            'F',
                            style: TextStyle(
                              fontSize: 8,
                              color: colorScheme.onSurface,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }).toList(),
          ),
        ),
      ],
    );
  }

  Widget _buildMediaSection(
    BuildContext context,
    String title,
    String subtitle,
    Widget content,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: _buildLabelStyle(context: context, fontSize: 16)),
        SizedBox(height: 4),
        Text(subtitle, style: _buildSubtitleStyle(context: context)),
        SizedBox(height: 12),
        content,
      ],
    );
  }

  Widget _buildSectionHeader(
    BuildContext context,
    String title,
    String subtitle,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Container(
      padding: EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: colorScheme.outline.withOpacity(0.1),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: _buildLabelStyle(context: context, fontSize: 18)),
          const SizedBox(height: 4),
          Text(subtitle, style: _buildSubtitleStyle(context: context)),
        ],
      ),
    );
  }

  TextStyle _buildLabelStyle({
    required BuildContext context,
    double fontSize = 16,
    Color? color,
  }) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return TextStyle(
      fontSize: fontSize,
      fontWeight: FontWeight.w600,
      color: color ?? colorScheme.onSurface,
    );
  }

  TextStyle _buildSubtitleStyle({required BuildContext context}) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return TextStyle(
      fontSize: 14,
      color: colorScheme.onSurface.withOpacity(0.7),
    );
  }

  Widget _buildExistingImagesSection(
    BuildContext context,
    SellerProductProvider provider,
    List<String> images,
  ) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Existing Images (${images.length})',
          style: _buildLabelStyle(context: context, fontSize: 16),
        ),
        SizedBox(height: 8),
        GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 3,
            crossAxisSpacing: 8,
            mainAxisSpacing: 8,
            childAspectRatio: 1,
          ),
          itemCount: images.length,
          itemBuilder: (context, index) {
            return Stack(
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: Image.network(
                    images[index],
                    fit: BoxFit.cover,
                    width: double.infinity,
                    height: double.infinity,
                    errorBuilder: (context, error, stackTrace) {
                      return Container(
                        color: colorScheme.surface.withOpacity(0.2),
                        child: Icon(
                          Icons.image_not_supported,
                          color: colorScheme.onSurface.withOpacity(0.7),
                        ),
                      );
                    },
                  ),
                ),
                Positioned(
                  top: 4,
                  right: 4,
                  child: GestureDetector(
                    onTap: () async {
                      try {
                        await provider.removeExistingImageUrl(images[index]);
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('Image removed successfully'),
                              backgroundColor: colorScheme.primary,
                              duration: Duration(seconds: 2),
                            ),
                          );
                        }
                      } catch (e) {
                        if (context.mounted) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(
                                provider.errorMessage ??
                                    'Failed to remove image',
                              ),
                              backgroundColor: colorScheme.error,
                              duration: const Duration(seconds: 3),
                            ),
                          );
                        }
                      }
                    },
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: BoxDecoration(
                        color: colorScheme.error.withOpacity(0.8),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(
                        Icons.close_rounded,
                        size: 12,
                        color: colorScheme.onSurface,
                      ),
                    ),
                  ),
                ),
                if (index == 0)
                  Positioned(
                    top: 4,
                    left: 4,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primary,
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        'Featured',
                        style: TextStyle(
                          fontSize: 8,
                          color: colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}
