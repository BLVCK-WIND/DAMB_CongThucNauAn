import 'package:flutter/material.dart';
import '../models/meal.dart';
import '../services/meal_api_service.dart';
import 'meal_detail_screen.dart';
import '../data/favorite_data.dart';

class HomeDashboard extends StatefulWidget {
  final VoidCallback onNavigateToList;
  final VoidCallback onNavigateToFavorite;
  final Function(String)? onSearch;
  final Function(String)?
  onCategoryFilter; // ← THÊM callback cho category filter

  const HomeDashboard({
    super.key,
    required this.onNavigateToList,
    required this.onNavigateToFavorite,
    this.onSearch,
    this.onCategoryFilter, // ← THÊM parameter
  });

  @override
  State<HomeDashboard> createState() => _HomeDashboardState();
}

class _HomeDashboardState extends State<HomeDashboard> {
  final MealApiService _apiService = MealApiService();
  final TextEditingController _searchController = TextEditingController();
  final FocusNode _searchFocusNode = FocusNode(); // ← THÊM focus node

  Meal? featuredMeal;
  List<Meal> todayMeals = [];
  List<String> categories = [];
  String selectedCategory = 'Tất cả';
  bool isLoading = true;
  List<Meal> searchSuggestions = [];
  bool showSuggestions = false; // ← THÊM flag để show/hide suggestions

  @override
  void initState() {
    super.initState();
    _loadData();
    _loadCategories();
    favoriteData.addListener(_onFavoriteChanged);

    // ← THÊM listener cho search field
    _searchFocusNode.addListener(() {
      if (!_searchFocusNode.hasFocus) {
        // Ẩn suggestions khi mất focus
        Future.delayed(const Duration(milliseconds: 200), () {
          if (mounted) {
            setState(() => showSuggestions = false);
          }
        });
      }
    });
  }

  Future<void> _loadData() async {
    final featured = await _apiService.getRandomMeal();
    final meals = await _apiService.getRandomMeals(4);
    setState(() {
      featuredMeal = featured;
      todayMeals = meals;
      isLoading = false;
    });
  }

  Future<void> _loadCategories() async {
    final cats = await _apiService.getCategories();
    setState(() {
      categories = ['Tất cả', ...cats];
    });
  }

  Future<void> _filterByCategory(String category) async {
    // ← FIX: Chuyển sang tab Danh sách và filter
    widget.onNavigateToList();

    // Gọi callback để filter category ở MealListScreen
    if (widget.onCategoryFilter != null) {
      Future.delayed(const Duration(milliseconds: 100), () {
        widget.onCategoryFilter!(category);
      });
    }

    /* // Code cũ - filter tại trang chủ (bị xóa)
    setState(() {
      selectedCategory = category;
      isLoading = true;
    });

    if (category == 'Tất cả') {
      final meals = await _apiService.getRandomMeals(4);
      setState(() {
        todayMeals = meals;
        isLoading = false;
      });
    } else {
      final meals = await _apiService.filterByCategory(category);
      setState(() {
        todayMeals = meals.take(4).toList();
        isLoading = false;
      });
    }
    */
  }

  // ← FIX: Chỉ hiện gợi ý khi có text
  Future<void> _searchMeals(String query) async {
    // Nếu rỗng → xóa gợi ý
    if (query.trim().isEmpty) {
      setState(() {
        searchSuggestions = [];
        showSuggestions = false;
      });
      return;
    }

    // Nếu có text → search và hiện gợi ý
    final results = await _apiService.searchMeals(query);
    setState(() {
      searchSuggestions = results.take(5).toList();
      showSuggestions = true;
    });
  }

  // ← FIX: Sử dụng callback thay vì Navigator.push
  void _navigateToSearch() {
    final query = _searchController.text.trim();

    // Nếu không có gì để search, chỉ chuyển tab
    if (query.isEmpty) {
      setState(() => showSuggestions = false);
      _searchFocusNode.unfocus();
      widget.onNavigateToList();
      return;
    }

    // Ẩn suggestions và unfocus
    setState(() => showSuggestions = false);
    _searchFocusNode.unfocus();

    // Chuyển tab đến danh sách
    widget.onNavigateToList();

    // Gọi callback search với delay nhỏ để đảm bảo tab đã chuyển
    Future.delayed(const Duration(milliseconds: 100), () {
      if (widget.onSearch != null) {
        widget.onSearch!(query);
      }
    });
  }

  @override
  void dispose() {
    favoriteData.removeListener(_onFavoriteChanged);
    _searchController.dispose();
    _searchFocusNode.dispose(); // ← THÊM dispose focus node
    super.dispose();
  }

  void _onFavoriteChanged() {
    setState(() {});
  }

  void _toggleFavorite(Meal meal) {
    setState(() {
      favoriteData.toggleFavorite(meal);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      body: SafeArea(
        child: isLoading
            ? const Center(
                child: CircularProgressIndicator(color: Color(0xFF53d22d)),
              )
            : SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildHeader(),
                    _buildHeadline(),
                    _buildSearchBar(),
                    _buildChips(),
                    const SizedBox(height: 24),
                    _buildFeaturedSection(),
                    const SizedBox(height: 32),
                    _buildExploreButton(),
                    const SizedBox(height: 32),
                    _buildTodayMeals(),
                    const SizedBox(height: 40), // ← FIX: Giảm từ 100 xuống 40
                  ],
                ),
              ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(
                color: const Color(0xFF53d22d).withOpacity(0.2),
                width: 2,
              ),
              image: const DecorationImage(
                image: NetworkImage('https://i.pravatar.cc/150?img=12'),
                fit: BoxFit.cover,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Xin chào,',
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey.shade600,
                  fontWeight: FontWeight.w500,
                ),
              ),
              const Text(
                'Quý khách',
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2C3E50),
                ),
              ),
            ],
          ),
          const Spacer(),
          GestureDetector(
            onTap: widget.onNavigateToFavorite, // ← Gọi callback
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: const Icon(Icons.favorite, color: Color(0xFF53d22d)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildHeadline() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: RichText(
        text: const TextSpan(
          style: TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.w900,
            height: 1.2,
            color: Color(0xFF2C3E50),
          ),
          children: [
            TextSpan(text: 'Bạn muốn\n'),
            TextSpan(
              text: 'nấu gì',
              style: TextStyle(color: Color(0xFF53d22d)),
            ),
            TextSpan(text: ' hôm nay?'),
          ],
        ),
      ),
    );
  }

  // ← FIX: Cải thiện search bar với suggestions overlay
  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          Container(
            height: 56,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: Colors.grey.shade100),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.05),
                  blurRadius: 12,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              children: [
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 16),
                  child: Icon(Icons.search, color: Colors.grey),
                ),
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    onChanged: _searchMeals, // ← Gọi khi gõ
                    onSubmitted: (_) => _navigateToSearch(),
                    decoration: const InputDecoration(
                      hintText: 'Tìm kiếm món ăn, nguyên liệu...',
                      border: InputBorder.none,
                      hintStyle: TextStyle(color: Colors.grey),
                    ),
                  ),
                ),
                Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _navigateToSearch,
                    borderRadius: const BorderRadius.only(
                      topRight: Radius.circular(16),
                      bottomRight: Radius.circular(16),
                    ),
                    child: Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        color: Color(0xFF53d22d),
                        borderRadius: BorderRadius.only(
                          topRight: Radius.circular(16),
                          bottomRight: Radius.circular(16),
                        ),
                      ),
                      child: const Icon(Icons.search, color: Colors.white),
                    ),
                  ),
                ),
              ],
            ),
          ),

          // ← THÊM: Suggestions dropdown
          if (showSuggestions && searchSuggestions.isNotEmpty)
            Container(
              margin: const EdgeInsets.only(top: 8),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: Colors.grey.shade100),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 12,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        const Icon(Icons.history, size: 18, color: Colors.grey),
                        const SizedBox(width: 8),
                        Text(
                          _searchController.text.trim().isEmpty
                              ? 'Gợi ý cho bạn'
                              : 'Kết quả tìm kiếm',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey.shade600,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const Spacer(),
                        GestureDetector(
                          onTap: () {
                            setState(() => showSuggestions = false);
                          },
                          child: Icon(
                            Icons.close,
                            size: 18,
                            color: Colors.grey.shade400,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Divider(height: 1, color: Colors.grey.shade100),
                  ...searchSuggestions.map((meal) {
                    return Material(
                      color: Colors.transparent,
                      child: InkWell(
                        onTap: () {
                          setState(() => showSuggestions = false);
                          _searchFocusNode.unfocus();
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (_) => MealDetailScreen(meal: meal),
                            ),
                          );
                        },
                        child: Container(
                          padding: const EdgeInsets.all(12),
                          child: Row(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.network(
                                  meal.thumbnail,
                                  width: 48,
                                  height: 48,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      meal.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w600,
                                        color: Color(0xFF2C3E50),
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${meal.category} • ${meal.area}',
                                      style: TextStyle(
                                        fontSize: 11,
                                        color: Colors.grey.shade600,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              Icon(
                                Icons.arrow_forward_ios,
                                size: 14,
                                color: Colors.grey.shade400,
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  }).toList(),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildChips() {
    return SizedBox(
      height: 44,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        scrollDirection: Axis.horizontal,
        itemCount: categories.length,
        itemBuilder: (context, index) {
          final category = categories[index];
          final isSelected = category == selectedCategory;
          return GestureDetector(
            onTap: () => _filterByCategory(category),
            child: Container(
              margin: const EdgeInsets.only(right: 8),
              child: Chip(
                label: Text(
                  category,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
                    color: isSelected ? Colors.white : Colors.grey.shade700,
                  ),
                ),
                backgroundColor: isSelected
                    ? const Color(0xFF53d22d)
                    : Colors.white,
                side: isSelected
                    ? BorderSide.none
                    : BorderSide(color: Colors.grey.shade200),
                elevation: isSelected ? 2 : 0,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildFeaturedSection() {
    if (featuredMeal == null) return const SizedBox();

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => MealDetailScreen(meal: featuredMeal!),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Container(
          height: 240,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(32),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF53d22d).withOpacity(0.3),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(32),
            child: Stack(
              children: [
                Positioned.fill(
                  child: Image.network(
                    featuredMeal!.thumbnail,
                    fit: BoxFit.cover,
                  ),
                ),
                Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        Colors.transparent,
                        Colors.black.withOpacity(0.8),
                      ],
                    ),
                  ),
                ),
                Positioned(
                  bottom: 24,
                  left: 24,
                  right: 24,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFF53d22d),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Text(
                          '🔥 Nổi bật',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      Text(
                        featuredMeal!.name,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 24,
                          fontWeight: FontWeight.w900,
                          shadows: [
                            Shadow(
                              offset: Offset(0, 2),
                              blurRadius: 4,
                              color: Colors.black26,
                            ),
                          ],
                        ),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          _tag(
                            featuredMeal!.category,
                            bg: Colors.orange.shade600,
                          ),
                          const SizedBox(width: 8),
                          _tag(featuredMeal!.area, bg: Colors.blue.shade600),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildExploreButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: widget.onNavigateToList,
          borderRadius: BorderRadius.circular(32),
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: const Color(0xFF53d22d),
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: const Color(0xFF53d22d).withOpacity(0.5),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              children: [
                const Expanded(
                  child: Padding(
                    padding: EdgeInsets.only(left: 32),
                    child: Text(
                      'Khám phá danh sách công thức',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                Container(
                  margin: const EdgeInsets.all(8),
                  width: 48,
                  height: 48,
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.restaurant_menu,
                    color: Color(0xFF53d22d),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildTodayMeals() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Món ngon hôm nay',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Color(0xFF2C3E50),
            ),
          ),
          const SizedBox(height: 16),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: 0.75,
            ),
            itemCount: todayMeals.length,
            itemBuilder: (context, index) {
              final meal = todayMeals[index];
              final isFavorite = favoriteData.isFavorite(meal.id);
              return GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MealDetailScreen(meal: meal),
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(24),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1),
                              blurRadius: 8,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(24),
                          child: Stack(
                            children: [
                              Positioned.fill(
                                child: Image.network(
                                  meal.thumbnail,
                                  fit: BoxFit.cover,
                                ),
                              ),
                              Positioned(
                                top: 12,
                                right: 12,
                                child: GestureDetector(
                                  onTap: () => _toggleFavorite(meal),
                                  child: Container(
                                    width: 32,
                                    height: 32,
                                    decoration: BoxDecoration(
                                      color: isFavorite
                                          ? const Color(0xFF53d22d)
                                          : Colors.black.withOpacity(0.3),
                                      shape: BoxShape.circle,
                                    ),
                                    child: Icon(
                                      isFavorite
                                          ? Icons.favorite
                                          : Icons.favorite_border,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      meal.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                        color: Color(0xFF2C3E50),
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFF53d22d).withOpacity(0.1),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            meal.category,
                            style: const TextStyle(
                              fontSize: 10,
                              color: Color(0xFF53d22d),
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 6),
                        Flexible(
                          child: Text(
                            '• ${meal.area}',
                            style: TextStyle(
                              fontSize: 10,
                              color: Colors.grey.shade600,
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _tag(String text, {required Color bg}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: bg.withOpacity(0.4),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 12,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}
