import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/app/app_theme_provider.dart';
import 'package:wood_service/core/constants/app_strings.dart';
import 'package:wood_service/Responsive/responsive_context_extensions.dart';
import 'package:wood_service/views/Buyer/buyer_main/buyer_main_provider.dart';

class BuyerMainScreen extends StatefulWidget {
  const BuyerMainScreen({super.key});

  @override
  State<BuyerMainScreen> createState() => _BuyerMainScreenState();
}

class _BuyerMainScreenState extends State<BuyerMainScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppThemeProvider>().setCurrentRole('buyer');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    return Scaffold(
      body: Consumer<MainScreenProvider>(
        builder: (context, provider, child) {
          return Scaffold(
            body: provider.currentScreen,
            bottomNavigationBar: BottomNavigationBar(
              type: BottomNavigationBarType.fixed,
              currentIndex: provider.currentIndex,
              selectedItemColor: colorScheme.primary,
              unselectedItemColor: colorScheme.onSurface.withOpacity(0.6),
              backgroundColor: colorScheme.surface,
              onTap: (index) => provider.changeTab(index),
              items: [
                BottomNavigationBarItem(
                  icon: Icon(Icons.home, size: context.sp(24)),
                  label: AppStrings.home,
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.favorite, size: context.sp(24)),
                  label: AppStrings.favorites,
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.shopping_cart, size: context.sp(24)),
                  label: AppStrings.cart,
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.chat, size: context.sp(24)),
                  label: AppStrings.messages,
                ),
                BottomNavigationBarItem(
                  icon: Icon(Icons.person, size: context.sp(24)),
                  label: AppStrings.profile,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
