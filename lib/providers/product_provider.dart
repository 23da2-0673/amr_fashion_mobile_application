import 'package:flutter/foundation.dart';
import '../models/product.dart';
import '../services/firestore_service.dart';

/// Manages product listing state including search,
/// filtering by category, and loading state.
class ProductProvider extends ChangeNotifier {

  final FirestoreService _firestoreService =
      FirestoreService();

  // =========================
  // STATE
  // =========================

  List<Product> _allProducts = [];
  List<Product> _filteredProducts = [];
  String _selectedCategory = 'All';
  String _searchQuery = '';
  bool _isLoading = false;
  String? _errorMessage;

  // =========================
  // GETTERS
  // =========================

  List<Product> get products => _filteredProducts;
  String get selectedCategory => _selectedCategory;
  String get searchQuery => _searchQuery;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  List<String> get categories {
    final cats = _allProducts
        .map((p) => p.category)
        .toSet()
        .toList();
    cats.sort();
    return ['All', ...cats];
  }

  // =========================
  // LOAD PRODUCTS
  // =========================

  void loadProducts() {

    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    _firestoreService.getProducts().listen(

      (products) {
        _allProducts = products;
        _applyFilters();
        _isLoading = false;
        notifyListeners();
      },

      onError: (error) {
        _errorMessage = 'Failed to load products. Please try again.';
        _isLoading = false;
        notifyListeners();
      },
    );
  }

  // =========================
  // FILTER BY CATEGORY
  // =========================

  void setCategory(String category) {
    _selectedCategory = category;
    _applyFilters();
    notifyListeners();
  }

  // =========================
  // SEARCH
  // =========================

  void setSearchQuery(String query) {
    _searchQuery = query.toLowerCase();
    _applyFilters();
    notifyListeners();
  }

  void clearSearch() {
    _searchQuery = '';
    _applyFilters();
    notifyListeners();
  }

  // =========================
  // APPLY FILTERS
  // =========================

  void _applyFilters() {

    List<Product> result = List.from(_allProducts);

    // CATEGORY FILTER
    if (_selectedCategory != 'All') {
      result = result
          .where((p) => p.category == _selectedCategory)
          .toList();
    }

    // SEARCH FILTER
    if (_searchQuery.isNotEmpty) {
      result = result
          .where((p) =>
              p.name.toLowerCase().contains(_searchQuery) ||
              p.category.toLowerCase().contains(_searchQuery))
          .toList();
    }

    _filteredProducts = result;
  }

  // =========================
  // GET SINGLE PRODUCT
  // =========================

  Product? getProductById(String id) {
    try {
      return _allProducts.firstWhere((p) => p.id == id);
    } catch (_) {
      return null;
    }
  }
}
