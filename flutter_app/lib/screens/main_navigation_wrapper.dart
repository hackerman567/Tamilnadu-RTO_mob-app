import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'home_screen.dart';
import 'services_catalog_screen.dart';
import 'appointments_screen.dart';
import 'tracking_screen.dart';
import 'profile_screen.dart';
import '../core/constants/app_colors.dart';
import '../services/navigation_provider.dart';

class MainNavigationWrapper extends StatelessWidget {
  const MainNavigationWrapper({Key? key}) : super(key: key);

  final List<Widget> _screens = const [
    HomeScreen(),
    ServicesCatalogScreen(),
    AppointmentsScreen(),
    TrackingScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    final navProvider = Provider.of<NavigationProvider>(context);

    return Scaffold(
      body: Stack(
        children: [
          IndexedStack(
            index: navProvider.currentIndex,
            children: _screens,
          ),
          Positioned(
            left: 20,
            right: 20,
            bottom: 20,
            child: _buildBottomNavBar(context, navProvider),
          ),
        ],
      ),
    );
  }

  Widget _buildBottomNavBar(BuildContext context, NavigationProvider navProvider) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(30),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 10, sigmaY: 10),
        child: Container(
          height: 70,
          decoration: BoxDecoration(
            color: Colors.white.withOpacity(0.08),
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: Colors.white.withOpacity(0.1)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              _buildNavItem(context, Icons.home_rounded, 0, navProvider),
              _buildNavItem(context, Icons.grid_view_rounded, 1, navProvider),
              _buildNavItem(context, Icons.calendar_month_rounded, 2, navProvider),
              _buildNavItem(context, Icons.track_changes_rounded, 3, navProvider),
              _buildNavItem(context, Icons.person_rounded, 4, navProvider),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem(BuildContext context, IconData icon, int index, NavigationProvider navProvider) {
    final isSelected = navProvider.currentIndex == index;
    return GestureDetector(
      onTap: () => navProvider.setIndex(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 300),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: isSelected ? AppColors.emerald.withOpacity(0.1) : Colors.transparent,
          borderRadius: BorderRadius.circular(15),
        ),
        child: Icon(
          icon,
          color: isSelected ? AppColors.emerald : AppColors.textMuted,
          size: isSelected ? 26 : 24,
        ),
      ),
    );
  }
}
