// // views/Buyer/Buyer_home/ads_widgets.dart

// import 'package:flutter/material.dart';
// import 'package:provider/provider.dart';
// import 'package:wood_service/Responsive/responsive_context_extensions.dart';
// import 'package:wood_service/views/Buyer/Buyer_home/ADS/buyer_ads_model.dart';
// import 'package:wood_service/views/Buyer/Buyer_home/ADS/buyer_home_viewmodel.dart';
// import 'package:wood_service/views/Buyer/Buyer_home/home_provider.dart';
// import 'package:wood_service/views/Buyer/product_detail/product_detail.dart';

// // ========== BANNER AD WIDGET ==========
// class BannerAdWidget extends StatelessWidget {
//   final int position;
//   final VoidCallback? onImpression;

//   const BannerAdWidget({super.key, required this.position, this.onImpression});

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<BuyerHomeViewModelAds>(
//       builder: (context, provider, child) {
//         final ad = provider.getAdAtPosition(position);

//         // Show loading or error state
//         if (provider.isLoadingAds) {
//           return _buildLoadingShimmer();
//         }

//         // If no ad at this position, show empty container
//         if (ad == null) {
//           return const SizedBox.shrink();
//         }

//         // Track impression when widget is built
//         WidgetsBinding.instance.addPostFrameCallback((_) {
//           provider.trackAdImpression(ad.id);
//           onImpression?.call();
//         });

//         return _buildBannerAd(ad, provider, context);
//       },
//     );
//   }

//   Widget _buildBannerAd(
//     AdsModel ad,
//     BuyerHomeViewModelAds provider,
//     BuildContext context,
//   ) {
//     return GestureDetector(
//       onTap: () {
//         provider.trackAdClick(ad.id);
//         _handleAdTap(ad, context);
//       },
//       child: Container(
//         margin: const EdgeInsets.symmetric(vertical: 8),
//         height: 70,
//         decoration: BoxDecoration(
//           gradient: LinearGradient(
//             colors: [Colors.blue.shade400, Colors.purple.shade400],
//             begin: Alignment.topLeft,
//             end: Alignment.bottomRight,
//           ),
//           borderRadius: BorderRadius.circular(12),
//           boxShadow: [
//             BoxShadow(
//               color: Colors.black.withOpacity(0.1),
//               blurRadius: 4,
//               offset: const Offset(0, 2),
//             ),
//           ],
//         ),
//         child: Row(
//           children: [
//             // Ad Image
//             ClipRRect(
//               borderRadius: const BorderRadius.horizontal(
//                 left: Radius.circular(12),
//               ),
//               child: Container(
//                 width: 70,
//                 height: 70,
//                 color: Colors.white.withOpacity(0.2),
//                 child: ad.service != null && ad.service!.images.isNotEmpty
//                     ? Image.network(
//                         ad.service!.images.first,
//                         fit: BoxFit.cover,
//                         errorBuilder: (context, error, stackTrace) {
//                           return const Icon(Icons.image, color: Colors.white);
//                         },
//                       )
//                     : const Icon(Icons.ad_units, color: Colors.white),
//               ),
//             ),

//             // Ad Content
//             Expanded(
//               child: Padding(
//                 padding: const EdgeInsets.symmetric(horizontal: 12),
//                 child: Column(
//                   crossAxisAlignment: CrossAxisAlignment.start,
//                   mainAxisAlignment: MainAxisAlignment.center,
//                   children: [
//                     Row(
//                       children: [
//                         Container(
//                           padding: const EdgeInsets.symmetric(
//                             horizontal: 6,
//                             vertical: 2,
//                           ),
//                           decoration: BoxDecoration(
//                             color: Colors.amber,
//                             borderRadius: BorderRadius.circular(4),
//                           ),
//                           child: const Text(
//                             'SPONSORED',
//                             style: TextStyle(
//                               color: Colors.black,
//                               fontSize: 8,
//                               fontWeight: FontWeight.bold,
//                             ),
//                           ),
//                         ),
//                         const Spacer(),
//                         Icon(
//                           Icons.info_outline,
//                           size: 16,
//                           color: Colors.white.withOpacity(0.7),
//                         ),
//                       ],
//                     ),
//                     const SizedBox(height: 4),
//                     Text(
//                       ad.service?.title ?? 'Special Offer',
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontWeight: FontWeight.bold,
//                         fontSize: 14,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                     Text(
//                       ad.service?.shortDescription ??
//                           'Check out this amazing deal',
//                       style: TextStyle(
//                         color: Colors.white.withOpacity(0.9),
//                         fontSize: 11,
//                       ),
//                       maxLines: 1,
//                       overflow: TextOverflow.ellipsis,
//                     ),
//                   ],
//                 ),
//               ),
//             ),

//             // Call to Action
//             Container(
//               margin: const EdgeInsets.only(right: 12),
//               padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(20),
//               ),
//               child: const Text(
//                 'View',
//                 style: TextStyle(
//                   color: Colors.blue,
//                   fontWeight: FontWeight.bold,
//                   fontSize: 12,
//                 ),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   Widget _buildLoadingShimmer() {
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 8),
//       height: 70,
//       decoration: BoxDecoration(
//         color: Colors.grey.shade300,
//         borderRadius: BorderRadius.circular(12),
//       ),
//       child: Center(
//         child: SizedBox(
//           width: 20,
//           height: 20,
//           child: CircularProgressIndicator(
//             strokeWidth: 2,
//             color: Colors.grey.shade600,
//           ),
//         ),
//       ),
//     );
//   }

//   void _handleAdTap(AdsModel ad, BuildContext context) {
//     if (ad.service != null) {
//       // Navigate to product detail
//       // You need to convert AdService to BuyerProductModel
//       // For now, just show a snackbar
//       ScaffoldMessenger.of(context).showSnackBar(
//         SnackBar(
//           content: Text('Opening: ${ad.service!.title}'),
//           duration: const Duration(seconds: 1),
//         ),
//       );

//       // TODO: Navigate to product detail when you have the full product model
//       // Navigator.push(
//       //   context,
//       //   MaterialPageRoute(
//       //     builder: (_) => ProductDetailScreen(product: convertedProduct),
//       //   ),
//       // );
//     }
//   }
// }

// // ========== MEDIUM RECTANGLE AD WIDGET ==========
// class MediumAdWidget extends StatelessWidget {
//   final int position;

//   const MediumAdWidget({super.key, required this.position});

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<BuyerHomeViewModelAds>(
//       builder: (context, provider, child) {
//         final ad = provider.getAdAtPosition(position);

//         if (provider.isLoadingAds) {
//           return _buildLoadingShimmer();
//         }

//         if (ad == null) return const SizedBox.shrink();

//         return GestureDetector(
//           onTap: () {
//             provider.trackAdClick(ad.id);
//             _handleAdTap(ad, context);
//           },
//           child: Container(
//             margin: const EdgeInsets.symmetric(vertical: 12),
//             height: 160,
//             decoration: BoxDecoration(
//               gradient: LinearGradient(
//                 colors: [Colors.deepPurple.shade400, Colors.pink.shade400],
//                 begin: Alignment.topLeft,
//                 end: Alignment.bottomRight,
//               ),
//               borderRadius: BorderRadius.circular(16),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.black.withOpacity(0.1),
//                   blurRadius: 8,
//                   offset: const Offset(0, 4),
//                 ),
//               ],
//             ),
//             child: Stack(
//               children: [
//                 // Background pattern
//                 Positioned.fill(
//                   child: Opacity(
//                     opacity: 0.1,
//                     child: Icon(Icons.ad_units, size: 100, color: Colors.white),
//                   ),
//                 ),

//                 // Content
//                 Padding(
//                   padding: const EdgeInsets.all(16),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Row(
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 8,
//                               vertical: 4,
//                             ),
//                             decoration: BoxDecoration(
//                               color: Colors.amber,
//                               borderRadius: BorderRadius.circular(4),
//                             ),
//                             child: const Text(
//                               'SPONSORED',
//                               style: TextStyle(
//                                 color: Colors.black,
//                                 fontSize: 10,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                       const SizedBox(height: 12),
//                       Text(
//                         ad.service?.title ?? 'Special Promotion',
//                         style: const TextStyle(
//                           color: Colors.white,
//                           fontSize: 18,
//                           fontWeight: FontWeight.bold,
//                         ),
//                       ),
//                       const SizedBox(height: 4),
//                       Text(
//                         ad.service?.shortDescription ?? 'Limited time offer!',
//                         style: const TextStyle(
//                           color: Colors.white70,
//                           fontSize: 13,
//                         ),
//                       ),
//                       const Spacer(),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.end,
//                         children: [
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 20,
//                               vertical: 8,
//                             ),
//                             decoration: BoxDecoration(
//                               color: Colors.white,
//                               borderRadius: BorderRadius.circular(25),
//                             ),
//                             child: const Text(
//                               'Learn More',
//                               style: TextStyle(
//                                 color: Colors.deepPurple,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildLoadingShimmer() {
//     return Container(
//       margin: const EdgeInsets.symmetric(vertical: 12),
//       height: 160,
//       decoration: BoxDecoration(
//         color: Colors.grey.shade300,
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: const Center(child: CircularProgressIndicator()),
//     );
//   }

//   void _handleAdTap(AdsModel ad, BuildContext context) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('Opening: ${ad.service?.title ?? 'Advertisement'}'),
//         duration: const Duration(seconds: 1),
//       ),
//     );
//   }
// }

// // ========== NATIVE AD CARD (like product card) ==========
// class NativeAdCard extends StatelessWidget {
//   final int position;

//   const NativeAdCard({super.key, required this.position});

//   @override
//   Widget build(BuildContext context) {
//     return Consumer<BuyerHomeViewModelAds>(
//       builder: (context, provider, child) {
//         final ad = provider.getAdAtPosition(position);

//         if (provider.isLoadingAds) {
//           return _buildLoadingCard();
//         }

//         if (ad == null) return const SizedBox.shrink();

//         return GestureDetector(
//           onTap: () {
//             provider.trackAdClick(ad.id);
//             _handleAdTap(ad, context);
//           },
//           child: Container(
//             margin: const EdgeInsets.only(bottom: 8),
//             decoration: BoxDecoration(
//               color: Colors.grey.shade50,
//               borderRadius: BorderRadius.circular(16),
//               border: Border.all(color: Colors.amber.withOpacity(0.3)),
//               boxShadow: [
//                 BoxShadow(
//                   color: Colors.amber.withOpacity(0.1),
//                   blurRadius: 4,
//                   offset: const Offset(0, 2),
//                 ),
//               ],
//             ),
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 // Ad Image
//                 Stack(
//                   children: [
//                     ClipRRect(
//                       borderRadius: const BorderRadius.vertical(
//                         top: Radius.circular(16),
//                       ),
//                       child: Container(
//                         height: 100,
//                         width: double.infinity,
//                         color: Colors.amber.shade100,
//                         child:
//                             ad.service != null && ad.service!.images.isNotEmpty
//                             ? Image.network(
//                                 ad.service!.images.first,
//                                 fit: BoxFit.cover,
//                                 errorBuilder: (context, error, stackTrace) {
//                                   return Center(
//                                     child: Icon(
//                                       Icons.ad_units,
//                                       size: 40,
//                                       color: Colors.amber.shade700,
//                                     ),
//                                   );
//                                 },
//                               )
//                             : Center(
//                                 child: Icon(
//                                   Icons.ad_units,
//                                   size: 40,
//                                   color: Colors.amber.shade700,
//                                 ),
//                               ),
//                       ),
//                     ),

//                     // Sponsored Badge
//                     Positioned(
//                       top: 8,
//                       left: 8,
//                       child: Container(
//                         padding: const EdgeInsets.symmetric(
//                           horizontal: 8,
//                           vertical: 4,
//                         ),
//                         decoration: BoxDecoration(
//                           color: Colors.amber,
//                           borderRadius: BorderRadius.circular(4),
//                         ),
//                         child: const Text(
//                           'AD',
//                           style: TextStyle(
//                             color: Colors.black,
//                             fontSize: 10,
//                             fontWeight: FontWeight.bold,
//                           ),
//                         ),
//                       ),
//                     ),
//                   ],
//                 ),

//                 // Content
//                 Padding(
//                   padding: const EdgeInsets.all(8.0),
//                   child: Column(
//                     crossAxisAlignment: CrossAxisAlignment.start,
//                     children: [
//                       Text(
//                         ad.service?.title ?? 'Sponsored Product',
//                         style: const TextStyle(
//                           fontWeight: FontWeight.bold,
//                           fontSize: 14,
//                         ),
//                         maxLines: 1,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       const SizedBox(height: 2),
//                       Text(
//                         ad.service?.shortDescription ??
//                             'Check out this sponsored item',
//                         style: TextStyle(
//                           fontSize: 11,
//                           color: Colors.grey.shade600,
//                         ),
//                         maxLines: 2,
//                         overflow: TextOverflow.ellipsis,
//                       ),
//                       const SizedBox(height: 4),
//                       Row(
//                         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//                         children: [
//                           Text(
//                             '\$${ad.service?.price.toStringAsFixed(2) ?? '0.00'}',
//                             style: const TextStyle(
//                               fontWeight: FontWeight.bold,
//                               fontSize: 15,
//                               color: Colors.amber,
//                             ),
//                           ),
//                           Container(
//                             padding: const EdgeInsets.symmetric(
//                               horizontal: 12,
//                               vertical: 4,
//                             ),
//                             decoration: BoxDecoration(
//                               color: Colors.amber,
//                               borderRadius: BorderRadius.circular(12),
//                             ),
//                             child: const Text(
//                               'View',
//                               style: TextStyle(
//                                 color: Colors.black,
//                                 fontSize: 11,
//                                 fontWeight: FontWeight.bold,
//                               ),
//                             ),
//                           ),
//                         ],
//                       ),
//                     ],
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         );
//       },
//     );
//   }

//   Widget _buildLoadingCard() {
//     return Container(
//       margin: const EdgeInsets.only(bottom: 8),
//       height: 180,
//       decoration: BoxDecoration(
//         color: Colors.grey.shade200,
//         borderRadius: BorderRadius.circular(16),
//       ),
//       child: const Center(child: CircularProgressIndicator()),
//     );
//   }

//   void _handleAdTap(AdsModel ad, BuildContext context) {
//     ScaffoldMessenger.of(context).showSnackBar(
//       SnackBar(
//         content: Text('Opening: ${ad.service?.title ?? 'Advertisement'}'),
//         duration: const Duration(seconds: 1),
//       ),
//     );
//   }
// }
