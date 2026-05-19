import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/product.dart';
import '../providers/perfume_provider.dart';
import '../theme/app_theme.dart';

class ProductDetailScreen extends StatelessWidget {
  final Product product;

  const ProductDetailScreen({super.key, required this.product});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      body: Consumer<PerfumeProvider>(
        builder: (context, provider, child) {
          final isInCart = provider.isProductInCart(product.id);
          final cartQty = provider.getProductQuantityInCart(product.id);

          return CustomScrollView(
            slivers: [
              // Premium AppBar with Hero image
              SliverAppBar(
                expandedHeight: 400,
                pinned: true,
                backgroundColor: AppTheme.darkBackground,
                leading: Container(
                  margin: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.black.withOpacity(0.5),
                    shape: BoxShape.circle,
                  ),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_ios_new, color: AppTheme.goldPrimary, size: 18),
                    onPressed: () => Navigator.of(context).pop(),
                  ),
                ),
                actions: [
                  Container(
                    margin: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.5),
                      shape: BoxShape.circle,
                    ),
                    child: IconButton(
                      icon: Icon(
                        product.isFavorite ? Icons.favorite : Icons.favorite_border,
                        color: product.isFavorite ? AppTheme.favoriteRed : AppTheme.goldPrimary,
                        size: 20,
                      ),
                      onPressed: () => provider.toggleFavorite(product.id),
                    ),
                  ),
                ],
                flexibleSpace: FlexibleSpaceBar(
                  background: Stack(
                    fit: StackFit.expand,
                    children: [
                      Hero(
                        tag: 'product-img-${product.id}',
                        child: Image.network(
                          product.imageUrl,
                          fit: BoxFit.cover,
                        ),
                      ),
                      // Bottom elegant gradient shadow
                      Positioned.fill(
                        child: Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                AppTheme.darkBackground.withOpacity(0.5),
                                AppTheme.darkBackground,
                              ],
                              stops: const [0.6, 0.9, 1.0],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              // Product details content
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Category & Rating
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                            decoration: BoxDecoration(
                              color: AppTheme.goldPrimary.withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: AppTheme.goldPrimary.withOpacity(0.3), width: 0.8),
                            ),
                            child: Text(
                              product.category,
                              style: const TextStyle(
                                color: AppTheme.goldPrimary,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Row(
                            children: [
                              const Icon(Icons.star, color: AppTheme.goldAccent, size: 18),
                              const SizedBox(width: 4),
                              Text(
                                product.rating.toString(),
                                style: const TextStyle(
                                  color: AppTheme.textLight,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 4),
                              const Text(
                                '(124 تقييم)',
                                style: TextStyle(
                                  color: AppTheme.textMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),

                      // Name
                      Text(
                        product.name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: AppTheme.textLight,
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Price
                      Text(
                        '${product.price.toStringAsFixed(0)} ر.س',
                        style: const TextStyle(
                          color: AppTheme.priceGold,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 20),

                      const Divider(color: AppTheme.darkDivider),
                      const SizedBox(height: 12),

                      // Olfactory notes (التوليفة العطرية)
                      const Text(
                        'التوليفة العطرية النادرة',
                        style: TextStyle(
                          color: AppTheme.goldPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Column(
                        children: product.notes.map((note) {
                          // split note into header and content if possible, or display as card
                          final parts = note.split(':');
                          final title = parts.isNotEmpty ? parts[0] : '';
                          final content = parts.length > 1 ? parts[1] : '';

                          return Container(
                            margin: const EdgeInsets.only(bottom: 8),
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: AppTheme.darkCard,
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(color: AppTheme.goldPrimary.withOpacity(0.15), width: 0.8),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.blur_on_sharp, color: AppTheme.goldPrimary, size: 20),
                                const SizedBox(width: 12),
                                if (content.isNotEmpty) ...[
                                  Text(
                                    '$title: ',
                                    style: const TextStyle(
                                      color: AppTheme.goldPrimary,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 13,
                                    ),
                                  ),
                                  Expanded(
                                    child: Text(
                                      content.trim(),
                                      style: const TextStyle(
                                        color: AppTheme.textLight,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ] else ...[
                                  Expanded(
                                    child: Text(
                                      note,
                                      style: const TextStyle(
                                        color: AppTheme.textLight,
                                        fontSize: 13,
                                      ),
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                      
                      const SizedBox(height: 20),
                      const Divider(color: AppTheme.darkDivider),
                      const SizedBox(height: 12),

                      // Description
                      const Text(
                        'عن العطر',
                        style: TextStyle(
                          color: AppTheme.goldPrimary,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        product.description,
                        style: const TextStyle(
                          color: AppTheme.textLight,
                          fontSize: 14,
                          height: 1.6,
                        ),
                      ),
                      const SizedBox(height: 100), // Spacing for sticky bottom bar
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
      
      // Sticky premium bottom bar
      bottomSheet: Consumer<PerfumeProvider>(
        builder: (context, provider, child) {
          final isInCart = provider.isProductInCart(product.id);
          final cartQty = provider.getProductQuantityInCart(product.id);

          return Container(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            decoration: BoxDecoration(
              color: AppTheme.darkCard,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(16),
                topRight: Radius.circular(16),
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.4),
                  blurRadius: 10,
                  offset: const Offset(0, -5),
                ),
              ],
              border: const Border(
                top: BorderSide(color: AppTheme.darkDivider, width: 1),
              ),
            ),
            child: SafeArea(
              child: Row(
                children: [
                  // Total / Qty indication
                  Expanded(
                    flex: 1,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'الإجمالي',
                          style: TextStyle(color: AppTheme.textMuted, fontSize: 12),
                        ),
                        Text(
                          '${((isInCart ? cartQty : 1) * product.price).toStringAsFixed(0)} ر.س',
                          style: const TextStyle(
                            color: AppTheme.priceGold,
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  // Action button or quantity counter
                  Expanded(
                    flex: 2,
                    child: AnimatedCrossFade(
                      firstChild: ElevatedButton(
                        onPressed: () {
                          provider.addToCart(product);
                          ScaffoldMessenger.of(context).clearSnackBars();
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text('تمت إضافة ${product.name} إلى السلة'),
                              backgroundColor: AppTheme.goldPrimary,
                            ),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(Icons.add_shopping_cart, color: AppTheme.darkBackground),
                            SizedBox(width: 8),
                            Text(
                              'أضف إلى السلة',
                              style: TextStyle(color: AppTheme.darkBackground, fontWeight: FontWeight.bold),
                            ),
                          ],
                        ),
                      ),
                      secondChild: Container(
                        height: 50,
                        decoration: BoxDecoration(
                          color: AppTheme.goldPrimary.withOpacity(0.15),
                          borderRadius: BorderRadius.circular(8),
                          border: Border.all(color: AppTheme.goldPrimary.withOpacity(0.5), width: 1.5),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, color: AppTheme.goldPrimary),
                              onPressed: () => provider.decrementQuantity(product.id),
                            ),
                            Text(
                              'في السلة ($cartQty)',
                              style: const TextStyle(
                                color: AppTheme.goldAccent,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(Icons.add, color: AppTheme.goldPrimary),
                              onPressed: () => provider.incrementQuantity(product.id),
                            ),
                          ],
                        ),
                      ),
                      crossFadeState: isInCart ? CrossFadeState.showSecond : CrossFadeState.showFirst,
                      duration: const Duration(milliseconds: 250),
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
