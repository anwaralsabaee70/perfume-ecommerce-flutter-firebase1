import 'dart:math';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/perfume_provider.dart';
import '../theme/app_theme.dart';

class CartScreen extends StatelessWidget {
  final VoidCallback? onNavigateToHome;

  const CartScreen({super.key, this.onNavigateToHome});

  // Generates a random realistic luxury order number
  String _generateOrderNumber() {
    final rand = Random();
    return 'LXP-${rand.nextInt(90000) + 10000}';
  }

  // Show a premium checkout success dialog
  void _showSuccessDialog(BuildContext context, PerfumeProvider provider) {
    final orderNum = _generateOrderNumber();
    final totalAmount = provider.totalAmount;
    
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => Dialog(
        backgroundColor: AppTheme.darkCard,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: const BorderSide(color: AppTheme.goldPrimary, width: 1),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Sparkly Gold checkmark icon
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.goldPrimary.withOpacity(0.15),
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.goldPrimary, width: 2),
                ),
                child: const Icon(
                  Icons.check_circle_outline,
                  color: AppTheme.goldAccent,
                  size: 64,
                ),
              ),
              const SizedBox(height: 24),
              
              const Text(
                'طلبك قيد التحضير الفاخر',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppTheme.textLight,
                ),
              ),
              const SizedBox(height: 8),
              
              const Text(
                'نشكرك على تسوقك من متجرنا. تم تأكيد طلبك بنجاح وجاري إعداده بأعلى معايير الجودة والتعطير الملكي.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  color: AppTheme.textMuted,
                  height: 1.6,
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Order info container
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.darkBackground,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppTheme.darkDivider, width: 0.8),
                ),
                child: Column(
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('رقم الطلب:', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                        Text(orderNum, style: const TextStyle(color: AppTheme.goldAccent, fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('القيمة الإجمالية:', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                        Text('${totalAmount.toStringAsFixed(0)} ر.س', style: const TextStyle(color: AppTheme.priceGold, fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ),
                    const SizedBox(height: 8),
                    const Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text('حالة الدفع:', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                        Text('الدفع عند الاستلام', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)),
                      ],
                    ),
                  ],
                ),
              ),
              
              const SizedBox(height: 32),
              
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    // Clear the cart
                    provider.clearCart();
                    // Close dialog
                    Navigator.of(ctx).pop();
                    // Navigate home
                    if (onNavigateToHome != null) {
                      onNavigateToHome!();
                    }
                  },
                  child: const Text('العودة للرئيسية'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.darkBackground,
      appBar: AppBar(
        title: const Text('سلة المقتنيات'),
        actions: [
          Consumer<PerfumeProvider>(
            builder: (context, provider, child) {
              if (provider.cartItems.isEmpty) return const SizedBox();
              return IconButton(
                icon: const Icon(Icons.delete_sweep, color: AppTheme.favoriteRed),
                tooltip: 'تفريغ السلة',
                onPressed: () {
                  showDialog(
                    context: context,
                    builder: (ctx) => AlertDialog(
                      backgroundColor: AppTheme.darkCard,
                      title: const Text('تفريغ السلة', style: TextStyle(color: AppTheme.goldPrimary)),
                      content: const Text('هل أنت متأكد من رغبتك في حذف جميع العناصر من السلة؟', style: TextStyle(color: AppTheme.textLight)),
                      actions: [
                        TextButton(
                          child: const Text('إلغاء', style: TextStyle(color: AppTheme.textMuted)),
                          onPressed: () => Navigator.of(ctx).pop(),
                        ),
                        TextButton(
                          child: const Text('نعم، احذف', style: TextStyle(color: AppTheme.favoriteRed)),
                          onPressed: () {
                            provider.clearCart();
                            Navigator.of(ctx).pop();
                          },
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          )
        ],
      ),
      body: Consumer<PerfumeProvider>(
        builder: (context, provider, child) {
          final cartItems = provider.cartItems;

          if (cartItems.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    // Golden Circle with Shopping Bag outline
                    Container(
                      padding: const EdgeInsets.all(28),
                      decoration: BoxDecoration(
                        color: AppTheme.darkCard,
                        shape: BoxShape.circle,
                        border: Border.all(color: AppTheme.goldPrimary.withOpacity(0.3), width: 1.5),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.goldPrimary.withOpacity(0.05),
                            blurRadius: 15,
                            spreadRadius: 2,
                          ),
                        ],
                      ),
                      child: const Icon(
                        Icons.shopping_bag_outlined,
                        color: AppTheme.goldPrimary,
                        size: 48,
                      ),
                    ),
                    const SizedBox(height: 24),
                    const Text(
                      'سلتك فارغة تماماً',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppTheme.textLight,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'أضف عطرك المفضل وعبر عن أناقتك وجاذبيتك بلمسة واحدة.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppTheme.textMuted,
                        height: 1.5,
                      ),
                    ),
                    const SizedBox(height: 28),
                    ElevatedButton(
                      onPressed: onNavigateToHome,
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 12),
                      ),
                      child: const Text('ابدأ التسوق الآن'),
                    ),
                  ],
                ),
              ),
            );
          }

          return Column(
            children: [
              // Cart List View
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: cartItems.length,
                  itemBuilder: (ctx, index) {
                    final item = cartItems[index];
                    final product = item.product;

                    return Card(
                      margin: const EdgeInsets.only(bottom: 16),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Product Image Thumbnail
                            Container(
                              width: 80,
                              height: 80,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(8),
                                image: DecorationImage(
                                  image: NetworkImage(product.imageUrl),
                                  fit: BoxFit.cover,
                                ),
                                border: Border.all(color: AppTheme.darkDivider, width: 0.8),
                              ),
                            ),
                            const SizedBox(width: 14),

                            // Product details & Quantity
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    product.name,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 14,
                                      color: AppTheme.textLight,
                                    ),
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    product.category,
                                    style: const TextStyle(
                                      fontSize: 11,
                                      color: AppTheme.goldPrimary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '${product.price.toStringAsFixed(0)} ر.س',
                                    style: const TextStyle(
                                      color: AppTheme.priceGold,
                                      fontWeight: FontWeight.w600,
                                      fontSize: 13,
                                    ),
                                  ),
                                ],
                              ),
                            ),

                            // Controls (Add/Remove & Total price)
                            Column(
                              crossAxisAlignment: CrossAxisAlignment.end,
                              children: [
                                // Remove completely button
                                IconButton(
                                  icon: const Icon(Icons.delete_outline, color: AppTheme.favoriteRed, size: 20),
                                  onPressed: () => provider.removeFromCart(product.id),
                                  padding: EdgeInsets.zero,
                                  constraints: const BoxConstraints(),
                                ),
                                const SizedBox(height: 12),
                                // Incrementor/Decrementor
                                Container(
                                  decoration: BoxDecoration(
                                    color: AppTheme.goldPrimary.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: AppTheme.goldPrimary.withOpacity(0.3), width: 0.8),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      GestureDetector(
                                        onTap: () => provider.decrementQuantity(product.id),
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          child: Icon(Icons.remove, color: AppTheme.goldPrimary, size: 14),
                                        ),
                                      ),
                                      Text(
                                        item.quantity.toString(),
                                        style: const TextStyle(
                                          color: AppTheme.goldAccent,
                                          fontWeight: FontWeight.bold,
                                          fontSize: 13,
                                        ),
                                      ),
                                      GestureDetector(
                                        onTap: () => provider.incrementQuantity(product.id),
                                        child: const Padding(
                                          padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                          child: Icon(Icons.add, color: AppTheme.goldPrimary, size: 14),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),

              // Dynamic Order Summary Panel
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: AppTheme.darkCard,
                  borderRadius: const BorderRadius.only(
                    topLeft: Radius.circular(16),
                    topRight: Radius.circular(16),
                  ),
                  border: const Border(
                    top: BorderSide(color: AppTheme.darkDivider, width: 1),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.3),
                      blurRadius: 10,
                      offset: const Offset(0, -4),
                    ),
                  ],
                ),
                child: SafeArea(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('المجموع الفرعي', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                          Text('${provider.totalAmount.toStringAsFixed(0)} ر.س', style: const TextStyle(color: AppTheme.textLight, fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 8),
                      const Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text('تكاليف الشحن والسرفيس', style: TextStyle(color: AppTheme.textMuted, fontSize: 13)),
                          Text('مجاني', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 13)),
                        ],
                      ),
                      const SizedBox(height: 12),
                      const Divider(color: AppTheme.darkDivider, height: 1),
                      const SizedBox(height: 12),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            'الإجمالي النهائي',
                            style: TextStyle(color: AppTheme.textLight, fontWeight: FontWeight.bold, fontSize: 16),
                          ),
                          Text(
                            '${provider.totalAmount.toStringAsFixed(0)} ر.س',
                            style: const TextStyle(
                              color: AppTheme.priceGold,
                              fontWeight: FontWeight.bold,
                              fontSize: 20,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 48,
                        child: ElevatedButton(
                          onPressed: () => _showSuccessDialog(context, provider),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.payment_outlined, color: AppTheme.darkBackground),
                              SizedBox(width: 8),
                              Text(
                                'تأكيد وإتمام الطلب الفاخر',
                                style: TextStyle(color: AppTheme.darkBackground, fontWeight: FontWeight.bold),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
