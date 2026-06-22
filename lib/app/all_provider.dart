import 'package:wood_service/app/index.dart';

List<SingleChildWidget> appProviders = [
  // App theme (dark mode) – must be high so MaterialApp can use it
  ChangeNotifierProvider<AppThemeProvider>(
    create: (context) => locator<AppThemeProvider>(),
  ),
  // Services
  Provider<localStorageServiceImpl>(
    create: (context) => locator<localStorageServiceImpl>(),
  ),

  Provider<AuthService>(create: (context) => locator<AuthService>()),

  // ViewModels
  ChangeNotifierProvider<RegisterViewModel>(
    create: (context) => locator<RegisterViewModel>(),
  ),
  ChangeNotifierProvider<MainScreenProvider>(
    create: (context) => locator<MainScreenProvider>(),
  ),
  ChangeNotifierProvider<SellerSettingsProvider>(
    create: (context) => locator<SellerSettingsProvider>(),
  ),

  ChangeNotifierProvider<SellerProductProvider>(
    create: (context) => locator<SellerProductProvider>(),
  ),

  ChangeNotifierProvider<BuyerHomeViewProvider>(
    create: (context) => locator<BuyerHomeViewProvider>(),
  ),
  ChangeNotifierProvider<BuyerHomeViewModelAds>(
    create: (_) => locator<BuyerHomeViewModelAds>(),
  ),

  ChangeNotifierProvider<BuyerCartViewModel>(
    create: (context) => locator<BuyerCartViewModel>(),
  ),
  ChangeNotifierProvider<FavoriteProvider>(
    create: (context) => locator<FavoriteProvider>(),
  ),
  ChangeNotifierProvider<BuyerProfileViewProvider>(
    create: (context) => locator<BuyerProfileViewProvider>(),
  ),

  ChangeNotifierProvider<OrdersViewModel>(
    create: (context) => locator<OrdersViewModel>(),
  ),
  ChangeNotifierProvider(create: (_) => ReviewProvider()),
  ChangeNotifierProvider<BuyerChatProvider>(
    create: (context) => locator<BuyerChatProvider>(),
  ),
  ChangeNotifierProvider<BuyerOrderProvider>(
    create: (context) => locator<BuyerOrderProvider>(),
  ),

  ChangeNotifierProvider(create: (_) => locator<VisitRequestsProvider>()),
  ChangeNotifierProvider(create: (_) => locator<NotificationsViewModel>()),

  // ✅ This is correct - Provider creates the instance
  ChangeNotifierProvider<BuyerVisitRequestProvider>(
    create: (context) =>
        BuyerVisitRequestProvider(service: locator<BuyerVisitRequestService>()),
  ),
  ChangeNotifierProvider<SellerStatsProvider>(
    create: (context) => locator<SellerStatsProvider>(),
  ),
  ChangeNotifierProvider<SellerAdProvider>(
    create: (context) => locator<SellerAdProvider>(),
  ),
];
