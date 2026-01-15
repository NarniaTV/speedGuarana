import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:speed_guarana/core/constants/firebase_constants.dart';
import 'package:speed_guarana/features/products/data/models/product_model.dart';

class FirebaseProductsDatasource {
  final FirebaseFirestore _firestore;

  FirebaseProductsDatasource({FirebaseFirestore? firestore})
      : _firestore = firestore ?? FirebaseFirestore.instance;

  CollectionReference get _productsCollection =>
      _firestore.collection(FirebaseConstants.productsCollection);

  Stream<List<ProductModel>> watchProducts(String companyId) {
    return _productsCollection
        .where('companyId', isEqualTo: companyId)
        .orderBy('sortOrder')
        .snapshots()
        .map((snapshot) {
      return snapshot.docs
          .map((doc) => ProductModel.fromFirestore(doc))
          .toList();
    });
  }

  Future<List<ProductModel>> getProducts(String companyId) async {
    final snapshot = await _productsCollection
        .where('companyId', isEqualTo: companyId)
        .orderBy('sortOrder')
        .get();

    return snapshot.docs
        .map((doc) => ProductModel.fromFirestore(doc))
        .toList();
  }

  Future<ProductModel> getProductById(String productId) async {
    final doc = await _productsCollection.doc(productId).get();

    if (!doc.exists) {
      throw Exception('Produto não encontrado');
    }

    return ProductModel.fromFirestore(doc);
  }

  Future<List<ProductModel>> getProductsByCategory(
    String companyId,
    ProductCategory category,
  ) async {
    final snapshot = await _productsCollection
        .where('companyId', isEqualTo: companyId)
        .where('category', isEqualTo: category.name)
        .orderBy('sortOrder')
        .get();

    return snapshot.docs
        .map((doc) => ProductModel.fromFirestore(doc))
        .toList();
  }

  Future<List<ProductModel>> getFeaturedProducts(String companyId) async {
    final snapshot = await _productsCollection
        .where('companyId', isEqualTo: companyId)
        .where('isFeatured', isEqualTo: true)
        .where('isAvailable', isEqualTo: true)
        .orderBy('sortOrder')
        .get();

    return snapshot.docs
        .map((doc) => ProductModel.fromFirestore(doc))
        .toList();
  }

  Future<List<ProductModel>> searchProducts(
    String companyId,
    String query,
  ) async {
    // Busca simples por tags
    // Para busca mais avançada, considere usar Algolia ou similar
    final snapshot = await _productsCollection
        .where('companyId', isEqualTo: companyId)
        .where('tags', arrayContainsAny: [query.toLowerCase()])
        .get();

    return snapshot.docs
        .map((doc) => ProductModel.fromFirestore(doc))
        .toList();
  }

  Future<ProductModel> createProduct(ProductModel product) async {
    final docRef = await _productsCollection.add(product.toFirestore());
    final doc = await docRef.get();
    return ProductModel.fromFirestore(doc);
  }

  Future<ProductModel> updateProduct(ProductModel product) async {
    await _productsCollection
        .doc(product.id)
        .update(product.copyWith(updatedAt: DateTime.now()).toFirestore());

    final doc = await _productsCollection.doc(product.id).get();
    return ProductModel.fromFirestore(doc);
  }

  Future<void> deleteProduct(String productId) async {
    await _productsCollection.doc(productId).delete();
  }

  Future<void> toggleAvailability(String productId, bool isAvailable) async {
    await _productsCollection.doc(productId).update({
      'isAvailable': isAvailable,
      'updatedAt': FieldValue.serverTimestamp(),
    });
  }
}
