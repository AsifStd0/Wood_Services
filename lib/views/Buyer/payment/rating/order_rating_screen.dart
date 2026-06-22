import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:wood_service/core/theme/app_colors.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/views/Buyer/Buyer_home/buyer_home_model.dart';
import 'package:wood_service/views/Buyer/Buyer_main/buyer_main.dart';
import 'package:wood_service/views/Buyer/payment/rating/review_provider.dart';
import 'package:wood_service/widgets/custom_button.dart';
import 'package:wood_service/widgets/custom_textfield.dart';

class OrderRatingScreen extends StatefulWidget {
  final String orderId;
  final String orderItemId;
  final List<String> items;
  final BuyerProductModel buyerProduct;
  final String? cartItemId;
  final int quantity;
  final String? productId;
  final double? totalPrice;

  const OrderRatingScreen({
    super.key,
    required this.orderId,
    required this.orderItemId,
    required this.items,
    required this.buyerProduct,
    this.cartItemId,
    this.quantity = 1,
    this.productId,
    this.totalPrice,
  });

  @override
  State<OrderRatingScreen> createState() => _OrderRatingScreenState();
}

class _OrderRatingScreenState extends State<OrderRatingScreen> {
  int _selectedRating = 0;
  final TextEditingController _reviewController = TextEditingController();
  final ImagePicker _imagePicker = ImagePicker();
  bool _isLoading = false;
  final List<File> _selectedImages = []; // Up to 5 images

  List<String> _getRatingTitles() => [
        AppStrings.veryDissatisfied,
        AppStrings.dissatisfied,
        AppStrings.neutral,
        AppStrings.satisfied,
        AppStrings.verySatisfied,
      ];

  List<Color> _getRatingColors() => [
        AppColors.error,
        AppColors.warning,
        AppColors.yellowButton,
        AppColors.primaryLight,
        AppColors.success,
      ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).colorScheme.surface,
      appBar: AppBar(
        title: Text(
          AppStrings.rateYourOrder,
          style: TextStyle(fontSize: context.sp(18)),
        ),
        backgroundColor: Theme.of(context).colorScheme.surface,
        foregroundColor: Theme.of(context).colorScheme.onSurface,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: context.sp(24)),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: SingleChildScrollView(
        padding: context.paddingAll(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Header
            _buildHeaderSection(),
            SizedBox(height: context.h(15)),

            // Order Info
            _buildOrderInfo(),
            SizedBox(height: context.h(15)),

            // Rating Section
            _buildRatingSection(),
            SizedBox(height: context.h(15)),

            // Review Section
            _buildReviewSection(),
            SizedBox(height: context.h(15)),

            // Image Upload Section
            _buildImageUploadSection(),
            SizedBox(height: context.h(10)),

            // Submit Button
            _buildSubmitButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: _isLoading
          ? CustomButtonUtils.login(
              backgroundColor: AppColors.brightOrange.withOpacity(0.7),
              title: AppStrings.submitting,
              onPressed: null,
              child: SizedBox(
                height: context.h(20),
                width: context.w(20),
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  valueColor: AlwaysStoppedAnimation<Color>(AppColors.white),
                ),
              ),
            )
          : CustomButtonUtils.login(
              backgroundColor:
                  (_selectedRating > 0 && _reviewController.text.isNotEmpty)
                  ? AppColors.brightOrange
                  : AppColors.mediumGrey,
              title: AppStrings.submitReview,
              onPressed:
                  (_selectedRating > 0 && _reviewController.text.isNotEmpty)
                  ? _submitReview
                  : null,
            ),
    );
  }

  Future<void> _submitReview() async {
    if (_selectedRating == 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.pleaseSelectRating),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    if (_reviewController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.pleaseWriteReviewComment),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final reviewProvider = Provider.of<ReviewProvider>(
        context,
        listen: false,
      );

      developer.log(
        '📝 --------Submitting review for product: ${widget.buyerProduct.id} -----  Rating: $_selectedRating  Comment: ${_reviewController.text}',
      );

      // ✅ USE THE CORRECT METHOD WITH SERVICE ID AND SELLER ID
      final result = await reviewProvider.submitOrderReview(
        orderId: widget.orderId,
        rating: _selectedRating,
        comment: _reviewController.text.trim(),
        images: _selectedImages.map((image) => image.path).toList(),
      );

      setState(() => _isLoading = false);

      if (result['success'] == true) {
        _showSuccessDialog();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result['message'] ?? 'Failed to submit review'),
            backgroundColor: AppColors.error,
            duration: const Duration(seconds: 3),
          ),
        );
      }
    } catch (e) {
      developer.log('❌ Error submitting review: $e');
      setState(() => _isLoading = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error submitting review: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    }
  }

  Future<void> _pickImages() async {
    if (_selectedImages.length >= 5) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppStrings.onlyUploadMaxImages),
          backgroundColor: AppColors.warning,
        ),
      );
      return;
    }

    try {
      final List<XFile> pickedFiles = await _imagePicker.pickMultiImage(
        imageQuality: 85,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (pickedFiles.isNotEmpty) {
        final remainingSlots = 5 - _selectedImages.length;
        final filesToAdd = pickedFiles.take(remainingSlots).toList();

        setState(() {
          _selectedImages.addAll(filesToAdd.map((xFile) => File(xFile.path)));
        });

        if (pickedFiles.length > remainingSlots) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                AppStrings.onlyNImagesAdded.replaceAll('%s', '$remainingSlots'),
              ),
              backgroundColor: AppColors.warning,
            ),
          );
        }
      }
    } catch (e) {
      developer.log('❌ Error picking images: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error picking images: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      _selectedImages.removeAt(index);
    });
  }

  Widget _buildImageUploadSection() {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.uploadImagesOptional,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        SizedBox(height: context.h(6)),
        Text(
          AppStrings.addPhotosToReview,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: context.h(12)),

        // Image Grid
        if (_selectedImages.isNotEmpty)
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 3,
              crossAxisSpacing: 8,
              mainAxisSpacing: 8,
              childAspectRatio: 1,
            ),
            itemCount: _selectedImages.length,
            itemBuilder: (context, index) {
              return Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(context.r(8)),
                    child: Image.file(
                      _selectedImages[index],
                      fit: BoxFit.cover,
                      width: double.infinity,
                      height: double.infinity,
                    ),
                  ),
                  Positioned(
                    top: context.h(4),
                    right: context.w(4),
                    child: GestureDetector(
                      onTap: () => _removeImage(index),
                      child: Container(
                        padding: context.paddingAll(4),
                        decoration: BoxDecoration(
                          color: AppColors.error,
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          Icons.close,
                          color: AppColors.white,
                          size: context.sp(16),
                        ),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),

        const SizedBox(height: 12),

        // Add Images Button
        if (_selectedImages.length < 5)
          ElevatedButton.icon(
            onPressed: _pickImages,
            icon: Icon(Icons.add_photo_alternate, size: context.sp(24)),
            label: Text(
              AppStrings.addImagesCount.replaceAll('%s', '${_selectedImages.length}'),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: theme.colorScheme.surfaceContainerHighest,
              foregroundColor: theme.colorScheme.onSurface,
              minimumSize: Size(double.infinity, context.h(48)),
            ),
          ),
      ],
    );
  }

  Widget _buildHeaderSection() {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.howWasYourOrder,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: context.h(4)),
        Text(
          AppStrings.shareExperienceToImprove,
          style: theme.textTheme.bodyLarge?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildOrderInfo() {
    final theme = Theme.of(context);
    return Container(
      padding: context.paddingAll(16),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerLowest,
        borderRadius: BorderRadius.circular(context.r(12)),
        border: Border.all(color: theme.colorScheme.outline.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            AppStrings.orderFormat.replaceAll('%s', widget.orderItemId),
            style: theme.textTheme.titleMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.onSurface,
            ),
          ),
          SizedBox(height: context.h(8)),
          Text(
            '${AppStrings.itemsLabel}: ${widget.items.join(', ')}',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRatingSection() {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.overallRating,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: context.h(10)),

        Center(
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(5, (index) {
              return GestureDetector(
                onTap: () {
                  setState(() {
                    _selectedRating = index + 1;
                  });
                },
                child: Container(
                  margin: EdgeInsets.symmetric(horizontal: context.w(10)),
                  child: Icon(
                    index < _selectedRating ? Icons.star : Icons.star_border,
                    color: _selectedRating > 0
                        ? AppColors.brightOrange
                        : theme.colorScheme.onSurfaceVariant,
                    size: context.sp(30),
                  ),
                ),
              );
            }),
          ),
        ),
        SizedBox(height: context.h(10)),

        if (_selectedRating > 0)
          Center(
            child: Text(
              _getRatingTitles()[_selectedRating - 1],
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
                color: _getRatingColors()[_selectedRating - 1],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildReviewSection() {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppStrings.shareYourExperience,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurface,
          ),
        ),
        SizedBox(height: context.h(6)),
        Text(
          AppStrings.tellUsAboutExperience,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
        SizedBox(height: context.h(5)),

        CustomTextFormField(
          controller: _reviewController,
          hintText: AppStrings.reviewHintDetailed,
          maxLines: 8,
          fillcolor: theme.colorScheme.surfaceContainerLowest,
          onChanged: (value) {},
        ),
        SizedBox(height: context.h(8)),
        Text(
          AppStrings.reviewHelpBuyers,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
            fontStyle: FontStyle.italic,
          ),
        ),
      ],
    );
  }

  // Also update the initialization to fetch reviewable orders
  // @override
  // void initState() {
  //   super.initState();
  //   WidgetsBinding.instance.addPostFrameCallback((_) {
  //     final reviewProvider = Provider.of<ReviewProvider>(
  //       context,
  //       listen: false,
  //     );
  //     reviewProvider.fetchReviewableOrders();
  //   });
  // }

  void _showSuccessDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.check_circle, color: AppColors.success, size: context.sp(24)),
            SizedBox(width: context.w(8)),
            Text(AppStrings.thankYou),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(AppStrings.reviewSubmittedSuccessfully),
            SizedBox(height: context.h(8)),
            if (_reviewController.text.isNotEmpty)
              Text(
                AppStrings.feedbackHelpsImprove,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: Theme.of(context).colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => BuyerMainScreen(),
                ),
              );
            },
            child: Text(AppStrings.orderReview),
          ),
        ],
      ),
    );
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }
}
