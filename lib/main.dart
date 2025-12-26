import 'package:flutter/material.dart';
import 'screens/main_navigation.dart';
import 'data/favorite_data.dart'; // ← THÊM import

void main() async {
  // ← THÊM: Đảm bảo Flutter binding được khởi tạo
  WidgetsFlutterBinding.ensureInitialized();

  // ← THÊM: Load favorites từ SharedPreferences trước khi chạy app
  await favoriteData.loadFavorites();

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Công thức nấu ăn',
      theme: ThemeData(
        primarySwatch: Colors.green,
        primaryColor: const Color(0xFF53d22d),
        scaffoldBackgroundColor: const Color(0xFFF6F8F6),
        fontFamily: 'Manrope',
        appBarTheme: const AppBarTheme(
          elevation: 0,
          backgroundColor: Color(0xFFF6F8F6),
          foregroundColor: Color(0xFF2C3E50),
        ),
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF53d22d),
          primary: const Color(0xFF53d22d),
          secondary: const Color(0xFF2C3E50),
        ),
      ),
      home: const MainNavigation(),
    );
  }
}
