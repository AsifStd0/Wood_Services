import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/Responsive/screen_utils.dart';
import 'package:wood_service/app/all_provider.dart';
import 'package:wood_service/app/app_theme_provider.dart';
import 'package:wood_service/app/helper.dart';
import 'package:wood_service/app/locator.dart';
import 'package:wood_service/core/theme/app_theme.dart';
import 'package:wood_service/views/Buyer/Buyer_main/buyer_main.dart';
import 'package:wood_service/views/Seller/main_seller_screen.dart';
import 'package:wood_service/views/splash/splash_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await setupLocator();
  await checkAuthStatus();
  runApp(const App());
}

class App extends StatelessWidget {
  const App({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: appProviders,
      child: Consumer<AppThemeProvider>(
        builder: (context, theme, _) => MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: theme.isDarkMode ? ThemeMode.dark : ThemeMode.light,
          home: _home(),
        ),
      ),
    );
  }

  Widget _home() {
    if (!isUserLoggedIn) return const OnboardingScreen();
    return userRole == 'seller'
        ? const MainSellerScreen()
        : userRole == 'buyer'
        ? const BuyerMainScreen()
        : const OnboardingScreen();
  }
}
