import 'dart:developer';

import 'package:wood_service/app/index.dart';

final GetIt locator = GetIt.instance;

Future<void> setupLocator() async {
  if (locator.isRegistered<Dio>()) {
    log('✅ Locator already initialized, skipping...');
    return;
  }

  final prefs = await SharedPreferences.getInstance();

  if (!locator.isRegistered<SharedPreferences>()) {
    locator.registerSingleton<SharedPreferences>(prefs);
  }

  if (!locator.isRegistered<localStorageServiceImpl>()) {
    final storageService = localStorageServiceImpl();
    await storageService.initialize();
    locator.registerSingleton<localStorageServiceImpl>(storageService);
  }

  if (!locator.isRegistered<Dio>()) {
    final dio = Dio(
      BaseOptions(
        baseUrl: Config.apiBaseUrl,
        connectTimeout: Config.connectTimeout,
        receiveTimeout: Config.receiveTimeout,
        headers: Config.defaultHeaders,
      ),
    );

    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) async {
          try {
            final storage = locator<localStorageServiceImpl>();
            final token = storage.getToken();

            if (token != null && token.isNotEmpty) {
              options.headers['Authorization'] = 'Bearer $token';
              print('🔑 Token added to request');
            }
          } catch (e) {
            print('❌ Error getting token in interceptor: $e');
          }
          return handler.next(options);
        },
        onError: (error, handler) async {
          if (error.response?.statusCode == 401) {
            print('🔐 Token expired, logging out...');
            final storage = locator<localStorageServiceImpl>();
            await storage.logout();
          }
          return handler.next(error);
        },
      ),
    );

    locator.registerSingleton<Dio>(dio);
  }

  if (!locator.isRegistered<AuthService>()) {
    locator.registerSingleton<AuthService>(AuthService(locator<Dio>()));
  }

  if (!locator.isRegistered<BuyerProductService>()) {
    locator.registerSingleton<BuyerProductService>(
      BuyerProductService(
        dio: locator<Dio>(),
        storage: locator<localStorageServiceImpl>(),
      ),
    );
  }

  if (!locator.isRegistered<UploadedProductService>()) {
    locator.registerSingleton<UploadedProductService>(
      UploadedProductService(
        dio: locator<Dio>(),
        storage: locator<localStorageServiceImpl>(),
      ),
    );
  }

  if (!locator.isRegistered<SellerStatsService>()) {
    locator.registerSingleton<SellerStatsService>(SellerStatsService());
  }

  if (!locator.isRegistered<NotificationService>()) {
    locator.registerSingleton<NotificationService>(
      NotificationService(
        dio: locator<Dio>(),
        storage: locator<localStorageServiceImpl>(),
      ),
    );
  }
  if (!locator.isRegistered<BuyerAdsService>()) {
    locator.registerSingleton<BuyerAdsService>(
      BuyerAdsService(
        dio: locator<Dio>(),
        storage: locator<localStorageServiceImpl>(),
      ),
    );
  }
  if (!locator.isRegistered<BuyerHomeViewModelAds>()) {
    locator.registerFactory<BuyerHomeViewModelAds>(
      () => BuyerHomeViewModelAds(),
    );
  }

  if (!locator.isRegistered<BuyerVisitRequestService>()) {
    locator.registerSingleton<BuyerVisitRequestService>(
      BuyerVisitRequestService(
        dio: locator<Dio>(),
        storage: locator<localStorageServiceImpl>(),
      ),
    );
  }

  if (!locator.isRegistered<BuyerVisitRequestProvider>()) {
    locator.registerSingleton<BuyerVisitRequestProvider>(
      BuyerVisitRequestProvider(service: locator<BuyerVisitRequestService>()),
    );
  }

  if (!locator.isRegistered<SellerSettingsService>()) {
    locator.registerSingleton<SellerSettingsService>(SellerSettingsService());
  }

  if (!locator.isRegistered<SellerSettingsRepository>()) {
    locator.registerSingleton<SellerSettingsRepository>(
      SellerSettingsRepositoryImpl(locator<SellerSettingsService>()),
    );
  }

  if (!locator.isRegistered<SellerOrderRepository>()) {
    locator.registerSingleton<SellerOrderRepository>(
      ApiOrderRepositorySeller(
        dio: locator<Dio>(),
        storageService: locator<localStorageServiceImpl>(),
      ),
    );
  }

  locator.registerFactory<RegisterViewModel>(
    () => RegisterViewModel(locator<AuthService>()),
  );

  locator.registerFactory<SellerSettingsProvider>(
    () => SellerSettingsProvider(locator<SellerSettingsRepository>()),
  );

  locator.registerFactory<SellerProductProvider>(
    () => SellerProductProvider(
      storage: locator<localStorageServiceImpl>(),
      dio: locator<Dio>(),
    ),
  );

  locator.registerFactory<UploadedProductProvider>(
    () => UploadedProductProvider(service: locator<UploadedProductService>()),
  );
  locator.registerFactory<OrdersViewModel>(
    () => OrdersViewModel(locator<SellerOrderRepository>()),
  );

  if (!locator.isRegistered<BuyerProfileService>()) {
    locator.registerSingleton<BuyerProfileService>(
      BuyerProfileService(
        dio: locator<Dio>(),
        storage: locator<localStorageServiceImpl>(),
      ),
    );
  }
  locator.registerFactory<BuyerProfileViewProvider>(
    () => BuyerProfileViewProvider(
      storage: locator<localStorageServiceImpl>(),
      profileService: locator<BuyerProfileService>(),
    ),
  );

  if (!locator.isRegistered<MainScreenProvider>()) {
    locator.registerSingleton<MainScreenProvider>(MainScreenProvider());
  }
  locator.registerSingleton<FavoriteProvider>(FavoriteProvider());

  if (!locator.isRegistered<BuyerHomeViewProvider>()) {
    locator.registerSingleton<BuyerHomeViewProvider>(
      BuyerHomeViewProvider(favoriteProvider: locator<FavoriteProvider>()),
    );
  }

  if (!locator.isRegistered<BuyerCartViewModel>()) {
    locator.registerSingleton<BuyerCartViewModel>(BuyerCartViewModel());
  }

  if (!locator.isRegistered<BuyerChatService>()) {
    locator.registerSingleton<BuyerChatService>(BuyerChatService());
  }

  if (!locator.isRegistered<BuyerChatProvider>()) {
    locator.registerFactory<BuyerChatProvider>(
      () => BuyerChatProvider(chatService: locator<BuyerChatService>()),
    );
  }
  locator.registerLazySingleton<BuyerOrderRepository>(
    () => ApiBuyerOrderRepository(
      dio: locator<Dio>(),
      storageService: locator<localStorageServiceImpl>(),
    ),
  );
  if (!locator.isRegistered<VisitRequestsService>()) {
    locator.registerLazySingleton<VisitRequestsService>(
      () => VisitRequestsService(),
    );
  }
  locator.registerFactory<VisitRequestsProvider>(() => VisitRequestsProvider());

  locator.registerFactory<BuyerOrderProvider>(
    () => BuyerOrderProvider(locator<BuyerOrderRepository>()),
  );
  if (!locator.isRegistered<SellerStatsProvider>()) {
    locator.registerSingleton<SellerStatsProvider>(SellerStatsProvider());
  }
  locator.registerFactory<SellerAdProvider>(
    () => SellerAdProvider(service: locator<SellerAdService>()),
  );
  locator.registerLazySingleton<SellerAdService>(() => SellerAdService());

  if (!locator.isRegistered<AppThemeProvider>()) {
    locator.registerSingleton<AppThemeProvider>(
      AppThemeProvider(locator<localStorageServiceImpl>()),
    );
  }

  print('✅ Locator setup completed successfully!');
}
