import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speed_guarana/features/auth/presentation/providers/auth_provider.dart';
import 'package:speed_guarana/features/products/data/models/product_model.dart';
import 'package:speed_guarana/features/products/data/repositories/products_repository_impl.dart';
import 'package:speed_guarana/features/products/domain/repositories/products_repository.dart';

// Provider do repository
final productsRepositoryProvider = Provider<ProductsRepository>((ref) {
  return ProductsRepositoryImpl();
});

// Provider do stream de produtos (atualização em tempo real)
final productsStreamProvider = StreamProvider<List<ProductModel>>((ref) {
  final user = ref.watch(authStateProvider).asData?.value;
  
  if (user == null) {
    return Stream.value([]);
  }

  final repository = ref.watch(productsRepositoryProvider);
  return repository.watchProducts(user.companyId);
});

// Provider da lista de produtos
final productsListProvider = FutureProvider<List<ProductModel>>((ref) async {
  final user = ref.watch(authStateProvider).asData?.value;
  
  if (user == null) {
    return [];
  }

  final repository = ref.watch(productsRepositoryProvider);
  final result = await repository.getProducts(user.companyId);
  
  return result.fold(
    (failure) => [],
    (products) => products,
  );
});

// Provider de filtro por categoria
final selectedCategoryProvider = StateProvider<ProductCategory?>((ref) => null);

// Provider de produtos filtrados por categoria
final filteredProductsProvider = Provider<AsyncValue<List<ProductModel>>>((ref) {
  final productsAsync = ref.watch(productsStreamProvider);
  final selectedCategory = ref.watch(selectedCategoryProvider);

  return productsAsync.whenData((products) {
    if (selectedCategory == null) {
      return products;
    }
    
    return products
        .where((product) => product.category == selectedCategory)
        .toList();
  });
});

// Provider de busca
final searchQueryProvider = StateProvider<String>((ref) => '');

// Provider de produtos filtrados por busca
final searchedProductsProvider = Provider<AsyncValue<List<ProductModel>>>((ref) {
  final productsAsync = ref.watch(filteredProductsProvider);
  final searchQuery = ref.watch(searchQueryProvider);

  if (searchQuery.isEmpty) {
    return productsAsync;
  }

  return productsAsync.whenData((products) {
    final query = searchQuery.toLowerCase();
    return products.where((product) {
      final nameLower = product.name.toLowerCase();
      final descLower = product.description.toLowerCase();
      
      return nameLower.contains(query) ||
          descLower.contains(query) ||
          product.tags.any((tag) => tag.toLowerCase().contains(query));
    }).toList();
  });
});

// Provider de produtos em destaque
final featuredProductsProvider = FutureProvider<List<ProductModel>>((ref) async {
  final user = ref.watch(authStateProvider).asData?.value;
  
  if (user == null) {
    return [];
  }

  final repository = ref.watch(productsRepositoryProvider);
  final result = await repository.getFeaturedProducts(user.companyId);
  
  return result.fold(
    (failure) => [],
    (products) => products,
  );
});

// Controller para ações de produtos
final productsControllerProvider = Provider<ProductsController>((ref) {
  return ProductsController(ref);
});

class ProductsController {
  final Ref _ref;

  ProductsController(this._ref);

  ProductsRepository get _repository => _ref.read(productsRepositoryProvider);

  Future<bool> createProduct(ProductModel product) async {
    final result = await _repository.createProduct(product);
    return result.isRight();
  }

  Future<bool> updateProduct(ProductModel product) async {
    final result = await _repository.updateProduct(product);
    return result.isRight();
  }

  Future<bool> deleteProduct(String productId) async {
    final result = await _repository.deleteProduct(productId);
    return result.isRight();
  }

  Future<bool> toggleAvailability(String productId, bool isAvailable) async {
    final result = await _repository.toggleAvailability(productId, isAvailable);
    return result.isRight();
  }
}
