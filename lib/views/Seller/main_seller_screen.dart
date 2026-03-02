// lib/views/Seller/Main/main_seller_screen.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:wood_service/app/app_theme_provider.dart';
import 'package:wood_service/chats/Buyer/buyer_outer_messages_screen.dart';
// Import from correct file
import 'package:wood_service/views/Seller/data/views/order_data/order_screen_seller.dart';
import 'package:wood_service/views/Seller/data/views/seller_home/seller_home_screen.dart';
import 'package:wood_service/views/Seller/data/views/seller_prduct.dart/add_product_screen.dart';
import 'package:wood_service/views/Seller/data/views/shop_setting/seller_settings_screen.dart';

class MainSellerScreen extends StatefulWidget {
  const MainSellerScreen({super.key});

  @override
  State<MainSellerScreen> createState() => _MainSellerScreenState();
}

class _MainSellerScreenState extends State<MainSellerScreen> {
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<AppThemeProvider>().setCurrentRole('seller');
      }
    });
  }

  final List<Widget> _screens = [
    const SellerHomeScreen(),
    const OrdersScreenSeller(),
    const AddProductScreen(),
    const BuyerOuterMessagesScreen(),
    const SellerSettingsScreen(),
  ];

  void _onItemTapped(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _screens[_currentIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.blue,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(
            icon: Icon(Icons.shopping_bag),
            label: 'Orders',
          ),
          BottomNavigationBarItem(icon: Icon(Icons.add), label: 'Add'),
          BottomNavigationBarItem(icon: Icon(Icons.chat), label: 'Chat'),
          BottomNavigationBarItem(
            icon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}
