import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../providers/perfume_provider.dart';
import '../widgets/product_card.dart';
import 'favorites_screen.dart';
import 'cart_screen.dart';
import '../theme/app_theme.dart';

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _fetchInitialProducts();
    });
  }

  Future<void> _fetchInitialProducts() async {
    final provider = Provider.of<PerfumeProvider>(context, listen: false);
    await provider.fetchProducts();

    if (mounted && provider.isOffline) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Row(
            children: [
              Icon(Icons.wifi_off, color: AppTheme.goldAccent, size: 20),
              SizedBox(width: 12),
              Expanded(
                child: Text(
                  'وضع التشغيل بدون إنترنت: عرض آخر المنتجات المحفوظة.',
                  style: TextStyle(
                    fontFamily: 'Tajawal',
                    color: AppTheme.textLight,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          duration: const Duration(seconds: 4),
          backgroundColor: AppTheme.darkCard,
          action: SnackBarAction(
            label: 'إعادة المحاولة',
            textColor: AppTheme.goldPrimary,
            onPressed: () {
              provider.fetchProducts();
            },
          ),
        ),
      );
    }
  }

  // Change tab function
  void _setSelectedIndex(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Home Dashboard view widget
  Widget _buildHomeDashboard(BuildContext context) {
    return Consumer<PerfumeProvider>(
      builder: (context, provider, child) {
        final products = provider.products;

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Welcome Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'مرحباً بك في عالم الفخامة',
                          style: TextStyle(
                            color: AppTheme.goldPrimary.withOpacity(0.8),
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          'متجر قصر العطور',
                          style: TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.bold,
                            color: AppTheme.textLight,
                          ),
                        ),
                      ],
                    ),
                    // Actions: Logout + Gold Crown
                    Row(
                      children: [
                        IconButton(
                          onPressed: () async {
                            await FirebaseAuth.instance.signOut();
                          },
                          icon: const Icon(
                            Icons.logout,
                            color: AppTheme.goldPrimary,
                          ),
                          tooltip: 'تسجيل الخروج',
                        ),
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.all(10),
                          decoration: BoxDecoration(
                            color: AppTheme.goldPrimary.withOpacity(0.1),
                            shape: BoxShape.circle,
                            border: Border.all(color: AppTheme.goldPrimary.withOpacity(0.3), width: 1.2),
                          ),
                          child: const Icon(
                            Icons.workspace_premium_outlined,
                            color: AppTheme.goldAccent,
                            size: 24,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),

              // Mock Search Bar (Aesthetic only)
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  decoration: BoxDecoration(
                    color: AppTheme.darkCard,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: AppTheme.darkDivider, width: 1),
                  ),
                  child: const Row(
                    children: [
                      Icon(Icons.search, color: AppTheme.goldPrimary, size: 20),
                      SizedBox(width: 12),
                      Text(
                        'ابحث عن عطر ملكي، عود، بخور...',
                        style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),

              // Premium Luxury Promo Banner
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [
                        Color(0xFF2E2419),
                        Color(0xFF140E0A),
                      ],
                    ),
                    border: Border.all(color: AppTheme.goldPrimary.withOpacity(0.4), width: 1),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                              decoration: BoxDecoration(
                                color: AppTheme.goldAccent,
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text(
                                'مجموعة النخبة',
                                style: TextStyle(
                                  color: AppTheme.darkBackground,
                                  fontSize: 10,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 8),
                            const Text(
                              'مستخلصات العود النادرة',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.textLight,
                              ),
                            ),
                            const SizedBox(height: 4),
                            const Text(
                              'خصم حصري 20% لفترة محدودة على أرقى أنواع البخور والعطور الملكية الشرقية.',
                              style: TextStyle(
                                fontSize: 11,
                                color: AppTheme.textMuted,
                                height: 1.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      // Decorative gold icon or image placeholder
                      const Icon(
                        Icons.local_fire_department_outlined,
                        size: 54,
                        color: AppTheme.goldAccent,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // Horizontal Category Chips
              const Padding(
                padding: EdgeInsets.symmetric(horizontal: 16),
                child: Text(
                  'التصنيفات الراقية',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppTheme.goldPrimary,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                height: 38,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: provider.categories.length,
                  itemBuilder: (context, idx) {
                    final cat = provider.categories[idx];
                    final isSel = provider.selectedCategory == cat;

                    return GestureDetector(
                      onTap: () => provider.selectCategory(cat),
                      child: Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                        decoration: BoxDecoration(
                          color: isSel ? AppTheme.goldPrimary : AppTheme.darkCard,
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: isSel ? AppTheme.goldAccent : AppTheme.goldPrimary.withOpacity(0.2),
                            width: 0.8,
                          ),
                        ),
                        child: Text(
                          cat,
                          style: TextStyle(
                            color: isSel ? AppTheme.darkBackground : AppTheme.textLight,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 20),

              // Product Catalog Header
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      provider.selectedCategory == 'الكل'
                          ? 'مجموعة العطور المتاحة'
                          : 'قسم ${provider.selectedCategory}',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textLight,
                      ),
                    ),
                    Text(
                      '(${products.length} منتجات)',
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppTheme.textMuted,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 8),

              // Grid of Product Cards (Handling States: Loading, Error, Loaded)
              if (provider.status == ProductStatus.loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 60),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        CircularProgressIndicator(color: AppTheme.goldPrimary),
                        SizedBox(height: 16),
                        Text(
                          'جاري تحميل تشكيلة العطور الفاخرة...',
                          style: TextStyle(color: AppTheme.textMuted, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                )
              else if (provider.status == ProductStatus.error)
                Center(
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Icon(Icons.wifi_off_outlined, color: AppTheme.goldPrimary, size: 40),
                        const SizedBox(height: 12),
                        Text(
                          provider.errorMessage.isNotEmpty ? provider.errorMessage : 'عذراً، فشل تحميل قائمة العطور.',
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: AppTheme.textLight, fontSize: 13),
                        ),
                        const SizedBox(height: 16),
                        ElevatedButton(
                          onPressed: () => provider.fetchProducts(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppTheme.goldPrimary,
                            foregroundColor: AppTheme.darkBackground,
                            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 10),
                          ),
                          child: const Text('إعادة المحاولة'),
                        ),
                      ],
                    ),
                  ),
                )
              else
                products.isEmpty
                    ? const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(vertical: 40),
                          child: Text(
                            'لا توجد منتجات في هذا القسم حالياً',
                            style: TextStyle(color: AppTheme.textMuted),
                          ),
                        ),
                      )
                    : Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: GridView.builder(
                          physics: const NeverScrollableScrollPhysics(),
                          shrinkWrap: true,
                          itemCount: products.length,
                          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            childAspectRatio: 0.68,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 10,
                          ),
                          itemBuilder: (ctx, index) {
                            return ProductCard(product: products[index]);
                          },
                        ),
                      ),
            ],
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    // Navigable subpages linked directly to tab resets
    final List<Widget> pages = [
      _buildHomeDashboard(context),
      FavoritesScreen(onNavigateToHome: () => _setSelectedIndex(0)),
      CartScreen(onNavigateToHome: () => _setSelectedIndex(0)),
    ];

    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: SafeArea(
        child: pages[_selectedIndex],
      ),
      bottomNavigationBar: Consumer<PerfumeProvider>(
        builder: (context, provider, child) {
          final count = provider.cartCount;

          return BottomNavigationBar(
            currentIndex: _selectedIndex,
            onTap: _setSelectedIndex,
            items: [
              const BottomNavigationBarItem(
                icon: Icon(Icons.explore_outlined),
                activeIcon: Icon(Icons.explore, color: AppTheme.goldAccent),
                label: 'الرئيسية',
              ),
              BottomNavigationBarItem(
                icon: Icon(
                  provider.favoriteProducts.isNotEmpty ? Icons.favorite : Icons.favorite_border_outlined,
                ),
                activeIcon: const Icon(Icons.favorite, color: AppTheme.goldAccent),
                label: 'المفضلة',
              ),
              BottomNavigationBarItem(
                icon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.shopping_bag_outlined),
                    if (count > 0)
                      Positioned(
                        right: -6,
                        top: -6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppTheme.goldAccent,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            count.toString(),
                            style: const TextStyle(
                              color: AppTheme.darkBackground,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
                activeIcon: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    const Icon(Icons.shopping_bag, color: AppTheme.goldAccent),
                    if (count > 0)
                      Positioned(
                        right: -6,
                        top: -6,
                        child: Container(
                          padding: const EdgeInsets.all(4),
                          decoration: const BoxDecoration(
                            color: AppTheme.goldAccent,
                            shape: BoxShape.circle,
                          ),
                          constraints: const BoxConstraints(
                            minWidth: 16,
                            minHeight: 16,
                          ),
                          child: Text(
                            count.toString(),
                            style: const TextStyle(
                              color: AppTheme.darkBackground,
                              fontSize: 9,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ),
                      ),
                  ],
                ),
                label: 'السلة',
              ),
            ],
          );
        },
      ),
    );
  }
}
