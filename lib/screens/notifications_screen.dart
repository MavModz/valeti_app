import 'package:flutter/material.dart';
import 'package:valeti_app/config/theme.dart';
import 'package:valeti_app/utils/global_bottom_nav.dart';

class NotificationsScreen extends StatefulWidget {
  const NotificationsScreen({super.key});

  @override
  State<NotificationsScreen> createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  int _selectedIndex = 3;

  void _onTabTapped(int index) {
    if (index == _selectedIndex) return;
    setState(() => _selectedIndex = index);
    final nav = Navigator.of(context);
    switch (index) {
      case 0:
        nav.pushNamedAndRemoveUntil('/home', (route) => false);
        break;
      case 1:
        nav.pushNamedAndRemoveUntil('/search', (route) => false);
        break;
      case 2:
        nav.pushNamedAndRemoveUntil('/saved', (route) => false);
        break;
      case 3:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.secondaryColor,
      appBar: AppBar(
        backgroundColor: AppColors.secondaryColor,
        elevation: 0,
        title: const Text('Notifications'),
      ),
      body: Stack(
        children: [
          SafeArea(
            bottom: false,
            child: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No notifications yet.',
                  style: AppFonts.secondaryText.copyWith(color: Colors.grey[700]),
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: GlobalBottomNav(
              currentIndex: _selectedIndex,
              onTap: _onTabTapped,
            ),
          ),
        ],
      ),
    );
  }
}
