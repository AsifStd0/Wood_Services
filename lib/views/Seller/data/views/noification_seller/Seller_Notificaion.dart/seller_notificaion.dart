/// Shared Notifications Module
///
/// Used by both Buyer and Seller. The API returns notifications for the
/// logged-in user based on the Bearer token - no role switch needed.
/// Token is stored in UnifiedLocalStorageServiceImpl (auth_token).
library seller_notificaion;

export 'package:wood_service/views/Seller/data/views/noification_seller/seller_notificaion_screen.dart';
export 'package:wood_service/views/Seller/data/views/noification_seller/notification_provider.dart';
export 'package:wood_service/views/Seller/data/models/seller_notificaion_model.dart';
