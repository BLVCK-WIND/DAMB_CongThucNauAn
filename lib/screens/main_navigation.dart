import 'package:flutter/material.dart';
import 'home_dashboard.dart';
import 'meal_list_screen.dart';
import 'favorite_screen.dart';

class MainNavigation extends StatefulWidget {
  const MainNavigation({super.key});

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _currentIndex = 0;
  final GlobalKey<_MealListScreenWrapperState> _mealListKey =
      GlobalKey<
        _MealListScreenWrapperState
      >(); // ← THÊM: Key để control MealListScreen

  // Callback để chuyển tab từ các màn hình con
  void _changeTab(int index) {
    setState(() {
      _currentIndex = index;
    });
  }

  // ← THÊM: Callback để handle search từ home
  void _handleSearchFromHome(String query) {
    // Chuyển sang tab danh sách trước
    if (_currentIndex != 1) {
      setState(() {
        _currentIndex = 1;
      });
    }

    // Đợi build xong rồi mới trigger search
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_mealListKey.currentState != null) {
        _mealListKey.currentState!.triggerSearch(query);
      }
    });
  }

  // ← THÊM: Callback để handle category filter từ home
  void _handleCategoryFilterFromHome(String category) {
    // Chuyển sang tab danh sách trước
    if (_currentIndex != 1) {
      setState(() {
        _currentIndex = 1;
      });
    }

    // Đợi build xong rồi mới trigger filter
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_mealListKey.currentState != null) {
        _mealListKey.currentState!.triggerCategoryFilter(category);
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> _pages = [
      HomeDashboard(
        onNavigateToList: () => _changeTab(1),
        onNavigateToFavorite: () => _changeTab(2),
        onSearch: _handleSearchFromHome,
        onCategoryFilter: _handleCategoryFilterFromHome, // ← THÊM callback
      ),
      _MealListScreenWrapper(key: _mealListKey),
      const FavoriteScreen(),
    ];

    return Scaffold(
      body: IndexedStack(index: _currentIndex, children: _pages),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border(
            top: BorderSide(color: Colors.grey.shade200, width: 1),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 8,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildNavItem(icon: Icons.home, label: 'Trang chủ', index: 0),
                _buildNavItem(
                  icon: Icons.restaurant_menu,
                  label: 'Danh sách',
                  index: 1,
                ),
                _buildNavItem(
                  icon: Icons.favorite,
                  label: 'Yêu thích',
                  index: 2,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildNavItem({
    required IconData icon,
    required String label,
    required int index,
  }) {
    final isActive = _currentIndex == index;
    const primaryColor = Color(0xFF53d22d);

    return Expanded(
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            onTap: () => setState(() => _currentIndex = index),
            borderRadius: BorderRadius.circular(12),
            splashColor: primaryColor.withOpacity(0.1),
            highlightColor: primaryColor.withOpacity(0.05),
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 200),
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: isActive
                          ? primaryColor.withOpacity(0.1)
                          : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(
                      icon,
                      size: 24,
                      color: isActive ? primaryColor : Colors.grey.shade400,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: TextStyle(
                      fontSize: 10,
                      fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
                      color: isActive ? primaryColor : Colors.grey.shade400,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ← THÊM: Wrapper để control MealListScreen từ bên ngoài
class _MealListScreenWrapper extends StatefulWidget {
  const _MealListScreenWrapper({Key? key}) : super(key: key);

  @override
  State<_MealListScreenWrapper> createState() => _MealListScreenWrapperState();
}

class _MealListScreenWrapperState extends State<_MealListScreenWrapper> {
  final GlobalKey<MealListScreenState> _mealListKey =
      GlobalKey<MealListScreenState>();

  void triggerSearch(String query) {
    _mealListKey.currentState?.performSearch(query);
  }

  void triggerCategoryFilter(String category) {
    _mealListKey.currentState?.performCategoryFilter(category);
  }

  @override
  Widget build(BuildContext context) {
    return MealListScreen(key: _mealListKey);
  }
}
