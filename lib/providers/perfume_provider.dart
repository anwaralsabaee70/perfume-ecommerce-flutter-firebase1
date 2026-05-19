import 'dart:async';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/product.dart';
import '../models/cart_item.dart';

enum ProductStatus { loading, loaded, error }

class PerfumeProvider with ChangeNotifier {
  // Internal state
  List<Product> _products = [];
  List<Product> _favoriteProductsList = [];
  final Map<String, CartItem> _cartItems = {};
  String _selectedCategory = 'الكل';
  ProductStatus _status = ProductStatus.loading;
  String _errorMessage = '';
  bool _isOffline = false;

  // Stream Subscriptions for real-time Firebase sync
  StreamSubscription<User?>? _authSubscription;
  StreamSubscription<QuerySnapshot>? _productsSubscription;
  StreamSubscription<QuerySnapshot>? _favoritesSubscription;

  // Getters
  ProductStatus get status => _status;
  String get errorMessage => _errorMessage;
  bool get isOffline => _isOffline;
  
  List<String> get categories => ['الكل', 'عطور شرقية', 'عطور فرنسية', 'دهن العود', 'بخور'];
  String get selectedCategory => _selectedCategory;

  // Get products based on current category selection
  List<Product> get products {
    if (_selectedCategory == 'الكل') {
      return [..._products];
    }
    return _products.where((prod) => prod.category == _selectedCategory).toList();
  }

  // Get all products unmodified
  List<Product> get allProducts => [..._products];

  // Get favorite products
  List<Product> get favoriteProducts => _favoriteProductsList;

  // Get items added to cart
  List<CartItem> get cartItems => _cartItems.values.toList();

  // Count items in cart (sum of quantities)
  int get cartCount {
    int total = 0;
    _cartItems.forEach((key, cartItem) {
      total += cartItem.quantity;
    });
    return total;
  }

  // Calculate total amount in cart
  double get totalAmount {
    double total = 0.0;
    _cartItems.forEach((key, cartItem) {
      total += cartItem.totalPrice;
    });
    return total;
  }

  // Constructor
  PerfumeProvider() {
    _initFirebaseSync();
  }

  // Initialize all Firebase and Firestore synchronizations
  void _initFirebaseSync() {
    // 1. Seed products into Firestore if they don't exist, and listen to changes
    seedProductsIfEmpty().then((_) {
      _listenToProducts();
    });

    // 2. Listen to authentication changes to update user-specific favorites
    _authSubscription = FirebaseAuth.instance.authStateChanges().listen((user) {
      if (user != null) {
        _listenToFavorites(user.uid);
      } else {
        _clearFavorites();
      }
    });
  }

  @override
  void dispose() {
    _authSubscription?.cancel();
    _productsSubscription?.cancel();
    _favoritesSubscription?.cancel();
    super.dispose();
  }

  // ==========================================
  // Cloud Firestore Seeding & Real-Time Sync
  // ==========================================

  // Seeds default premium perfumes into Firestore if products collection is empty
  Future<void> seedProductsIfEmpty() async {
    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('products')
          .limit(1)
          .get();

      if (snapshot.docs.isEmpty) {
        final batch = FirebaseFirestore.instance.batch();
        for (var prod in _defaultProducts) {
          final docRef = FirebaseFirestore.instance.collection('products').doc(prod.id);
          batch.set(docRef, prod.toMap());
        }
        await batch.commit();
        debugPrint("Successfully seeded default products into Cloud Firestore.");
      }
    } catch (e) {
      debugPrint("Error seeding products into Firestore: $e");
    }
  }

  // Listens to Firestore products collection in real-time
  void _listenToProducts() {
    _status = ProductStatus.loading;
    notifyListeners();

    _productsSubscription?.cancel();
    _productsSubscription = FirebaseFirestore.instance
        .collection('products')
        .snapshots()
        .listen((snapshot) {
      _products = snapshot.docs.map((doc) {
        return Product.fromDoc(doc.data(), doc.id);
      }).toList();

      _syncFavorites();
      _status = ProductStatus.loaded;
      _isOffline = false;
      notifyListeners();
    }, onError: (error) {
      debugPrint("Error listening to products collection: $error");
      _errorMessage = 'حدث خطأ أثناء تحميل العطور: $error';
      _status = ProductStatus.error;
      notifyListeners();
    });
  }

  // Dummy method maintained for UI compatibility in main_screen
  Future<void> fetchProducts() async {
    _listenToProducts();
  }

  // ==========================================
  // User-Specific Favorites (Exercise 3)
  // ==========================================

  // Listens to user favorites collection real-time
  void _listenToFavorites(String userId) {
    _favoritesSubscription?.cancel();
    _favoritesSubscription = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .snapshots()
        .listen((snapshot) {
      final favDocs = snapshot.docs;
      final Set<String> favoriteIds = {};

      for (var doc in favDocs) {
        final data = doc.data();
        final isFav = data['isFavorite'] as bool? ?? false;
        if (isFav) {
          favoriteIds.add(doc.id);
        }
      }

      // Filter local products list by current favorites synchronized real-time
      _favoriteProductsList = _products.where((prod) => favoriteIds.contains(prod.id)).toList();
      _syncFavorites();
      notifyListeners();
    }, onError: (error) {
      debugPrint("Error listening to favorites: $error");
    });
  }

  // Sync favorites state flags across _products list
  void _syncFavorites() {
    final favIds = _favoriteProductsList.map((e) => e.id).toSet();
    for (var prod in _products) {
      prod.isFavorite = favIds.contains(prod.id);
    }
  }

  // Clear favorites when user logs out
  void _clearFavorites() {
    _favoritesSubscription?.cancel();
    _favoritesSubscription = null;
    _favoriteProductsList = [];
    _syncFavorites();
    notifyListeners();
  }

  // Toggles favorite state of a product using set(), update() and snapshots()
  Future<void> toggleFavorite(String productId) async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      debugPrint("Auth Error: Cannot toggle favorite without logged-in user.");
      return;
    }

    final userId = user.uid;
    final favRef = FirebaseFirestore.instance
        .collection('users')
        .doc(userId)
        .collection('favorites')
        .doc(productId);

    try {
      final docSnapshot = await favRef.get();
      if (!docSnapshot.exists) {
        // Doc doesn't exist, create it using set()
        await favRef.set({
          'id': productId,
          'isFavorite': true,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      } else {
        // Doc exists, toggle the state using update()
        final currentFavStatus = docSnapshot.get('isFavorite') as bool? ?? false;
        await favRef.update({
          'isFavorite': !currentFavStatus,
          'updatedAt': FieldValue.serverTimestamp(),
        });
      }
    } catch (e) {
      debugPrint("Firestore Toggle Favorite Error: $e");
    }
  }

  // ==========================================
  // Category Filtering
  // ==========================================

  void selectCategory(String category) {
    _selectedCategory = category;
    notifyListeners();
  }

  // ==========================================
  // Cart Management (Aesthetic & Provider State)
  // ==========================================

  // Add product to cart
  void addToCart(Product product) {
    if (_cartItems.containsKey(product.id)) {
      _cartItems.update(
        product.id,
        (existingItem) => CartItem(
          product: existingItem.product,
          quantity: existingItem.quantity + 1,
        ),
      );
    } else {
      _cartItems.putIfAbsent(
        product.id,
        () => CartItem(product: product, quantity: 1),
      );
    }
    notifyListeners();
  }

  // Decrement quantity of an item in cart
  void decrementQuantity(String productId) {
    if (!_cartItems.containsKey(productId)) return;

    if (_cartItems[productId]!.quantity > 1) {
      _cartItems.update(
        productId,
        (existingItem) => CartItem(
          product: existingItem.product,
          quantity: existingItem.quantity - 1,
        ),
      );
    } else {
      _cartItems.remove(productId);
    }
    notifyListeners();
  }

  // Increment quantity of an item in cart
  void incrementQuantity(String productId) {
    if (!_cartItems.containsKey(productId)) return;

    _cartItems.update(
      productId,
      (existingItem) => CartItem(
        product: existingItem.product,
        quantity: existingItem.quantity + 1,
      ),
    );
    notifyListeners();
  }

  // Remove completely from cart
  void removeFromCart(String productId) {
    _cartItems.remove(productId);
    notifyListeners();
  }

  // Check if a product is in cart
  bool isProductInCart(String productId) {
    return _cartItems.containsKey(productId);
  }

  // Get specific quantity in cart
  int getProductQuantityInCart(String productId) {
    if (!_cartItems.containsKey(productId)) return 0;
    return _cartItems[productId]!.quantity;
  }

  // Clear entire cart
  void clearCart() {
    _cartItems.clear();
    notifyListeners();
  }

  // ==========================================
  // Premium Fallback Mock Data
  // ==========================================
  static final List<Product> _defaultProducts = [
    Product(
      id: 'p1',
      name: 'عطر عود ملكي فاخر',
      description: 'عبير فاخر يمزج بين العود الكمبودي النادر ولمسات البخور الدافئة والمسك والورد الطائفي لتجربة ملكية لا تُنسى تعبر عن الفخامة والأصالة الشرقية.',
      price: 450.00,
      imageUrl: 'https://images.unsplash.com/photo-1523293182086-7651a899d37f?auto=format&fit=crop&w=600&q=80',
      category: 'عطور شرقية',
      rating: 4.9,
      notes: ['القمة: الهيل والزعفران', 'القلب: الورد الجوري والياسمين', 'القاعدة: العود الكمبودي والصندل'],
    ),
    Product(
      id: 'p2',
      name: 'ورد طائفي ملكي',
      description: 'أرقى أنواع الورد الطائفي المقطوف بعناية والممزوج بالمسك الأبيض النقي، يمنحك إحساساً بالنقاء والانتعاش والجاذبية طوال اليوم.',
      price: 380.00,
      imageUrl: 'https://images.unsplash.com/photo-1592945403244-b3fbafd7f539?auto=format&fit=crop&w=600&q=80',
      category: 'دهن العود',
      rating: 4.8,
      notes: ['القمة: الورد الطائفي النقي', 'القلب: زهرة البرتقال والبنفسج', 'القاعدة: المسك الأبيض الفاخر'],
    ),
    Product(
      id: 'p3',
      name: 'عنبر شرقي دافئ',
      description: 'توليفة ساحرة تأسر الحواس من العنبر الذهبي، التوابل الشرقية الدافئة، وأخشاب الأرز مع لمسة من الفانيليا الفرنسية الناعمة.',
      price: 290.00,
      imageUrl: 'https://images.unsplash.com/photo-1594035910387-fea47794261f?auto=format&fit=crop&w=600&q=80',
      category: 'عطور شرقية',
      rating: 4.7,
      notes: ['القمة: الفلفل الوردي والهيل', 'القلب: العنبر والباتشولي', 'القاعدة: الفانيليا وحجر الدم'],
    ),
    Product(
      id: 'p4',
      name: 'مسك الحرير النقي',
      description: 'رائحة ناعمة وهادئة تعكس نقاء المسك الأبيض الفاخر مع لمسات خفيفة من زهور الياسمين الفرنسي وزنبق الوادي الرقيق.',
      price: 240.00,
      imageUrl: 'https://images.unsplash.com/photo-1541643600914-78b084683601?auto=format&fit=crop&w=600&q=80',
      category: 'دهن العود',
      rating: 4.6,
      notes: ['القمة: براعم الياسمين', 'القلب: زنبق الوادي والورد', 'القاعدة: المسك الأبيض والبودرة'],
    ),
    Product(
      id: 'p5',
      name: 'شذا الياسمين الدمشقي',
      description: 'باقة عطرية فواحة تأخذك إلى حدائق الياسمين الدمشقي في ليلة ربيعية دافئة، غنية بالأنوثة والبهجة والجاذبية الكلاسيكية.',
      price: 310.00,
      imageUrl: 'https://images.unsplash.com/photo-1616949755610-8c9bbc08f138?auto=format&fit=crop&w=600&q=80',
      category: 'عطور فرنسية',
      rating: 4.8,
      notes: ['القمة: زهر البرتقال والكمثرى', 'القلب: الياسمين الدمشقي ومسك الروم', 'القاعدة: الباتشولي وخشب الكرز'],
    ),
    Product(
      id: 'p6',
      name: 'بخور النخبة الفاخر',
      description: 'مزيج فاخر من قطع العود الطبيعية المشبعة بأرقى الزيوت العطرية كالمسك ووردة طنجة والجلود الفاخرة، لإطلالة مهيبة وتواجد طاغٍ.',
      price: 500.00,
      imageUrl: 'https://images.unsplash.com/photo-1588405748373-122b2321bc31?auto=format&fit=crop&w=600&q=80',
      category: 'بخور',
      rating: 4.9,
      notes: ['القمة: البخور النقي والزعفران', 'القلب: خشب الأرز والجلود', 'القاعدة: رقائق العود والهيل'],
    ),
    Product(
      id: 'p7',
      name: 'عطر الصحراء الذهبية',
      description: 'رائحة غامضة تجسد دفء وجمال رمال الصحراء العربية برائحة الهيل الفاخر والزعفران والجلود السوداء وأخشاب الأرز العريقة.',
      price: 420.00,
      imageUrl: 'https://images.unsplash.com/photo-1595425970377-c9703cf48b6d?auto=format&fit=crop&w=600&q=80',
      category: 'عطور شرقية',
      rating: 4.8,
      notes: ['القمة: الهيل والليمون', 'القلب: الجلود والزعفران والبنفسج', 'القاعدة: العنبر ونجيل الهند'],
    ),
    Product(
      id: 'p8',
      name: 'سحر الفانيليا والبهارات',
      description: 'مزيج دافئ ولذيذ وجذاب من الفانيليا الاستوائية الغنية، خشب الصندل، ولمسة ناعمة من الكراميل المكرمل والبهارات العطرية الدافئة.',
      price: 330.00,
      imageUrl: 'https://images.unsplash.com/photo-1547887537-6158d64c35b3?auto=format&fit=crop&w=600&q=80',
      category: 'عطور فرنسية',
      rating: 4.7,
      notes: ['القمة: جوزة الطيب والقرفة', 'القلب: الكراميل واللوز والبرالين', 'القاعدة: الفانيليا المطلقة وخشب الصندل'],
    ),
  ];
}
