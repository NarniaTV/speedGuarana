import 'package:dartz/dartz.dart';
import 'package:speed_guarana/core/errors/failures.dart';
import 'package:speed_guarana/features/products/data/datasources/firebase_products_datasource.dart';
import 'package:speed_guarana/features/products/data/models/product_model.dart';
import 'package:speed_guarana/features/products/domain/repositories/products_repository.dart';

class ProductsRepositoryImpl implements ProductsRepository {
  final FirebaseProductsDatasource _datasource;

  ProductsRepositoryImpl({
    FirebaseProductsDatasource? datasource,
  }) : _datasource = datasource ?? FirebaseProductsDatasource();

  @override
  Stream<List<ProductModel>> watchProducts(String companyId) {
    return _datasource.watchProducts(companyId);
  }

  @override
  Future<Either<Failure, List<ProductModel>>> getProducts(
      String companyId) async {
    try {
      final products = await _datasource.getProducts(companyId);
      return Right(products);
    } catch (e) {
      return Left(ServerFailure('Erro ao buscar produtos: $e'));
    }
  }

  @override
  Future<Either<Failure, ProductModel>> getProductById(
      String productId) async {
    try {
      final product = await _datasource.getProductById(productId);
      return Right(product);
    } catch (e) {
      return Left(ServerFailure('Erro ao buscar produto: $e'));
    }
  }

  @override
  Future<Either<Failure, List<ProductModel>>> getProductsByCategory(
    String companyId,
    ProductCategory category,
  ) async {
    try {
      final products =
          await _datasource.getProductsByCategory(companyId, category);
      return Right(products);
    } catch (e) {
      return Left(ServerFailure('Erro ao buscar produtos por categoria: $e'));
    }
  }

  @override
  Future<Either<Failure, List<ProductModel>>> getFeaturedProducts(
      String companyId) async {
    try {
      final products = await _datasource.getFeaturedProducts(companyId);
      return Right(products);
    } catch (e) {
      return Left(ServerFailure('Erro ao buscar produtos em destaque: $e'));
    }
  }

  @override
  Future<Either<Failure, List<ProductModel>>> searchProducts(
    String companyId,
    String query,
  ) async {
    try {
      if (query.isEmpty) {
        return getProducts(companyId);
      }

      // Busca local por nome e tags
      final allProducts = await _datasource.getProducts(companyId);
      final filtered = allProducts.where((product) {
        final nameLower = product.name.toLowerCase();
        final descLower = product.description.toLowerCase();
        final queryLower = query.toLowerCase();

        return nameLower.contains(queryLower) ||
            descLower.contains(queryLower) ||
            product.tags.any((tag) => tag.toLowerCase().contains(queryLower));
      }).toList();

      return Right(filtered);
    } catch (e) {
      return Left(ServerFailure('Erro ao buscar produtos: $e'));
    }
  }

  @override
  Future<Either<Failure, ProductModel>> createProduct(
      ProductModel product) async {
    try {
      final created = await _datasource.createProduct(product);
      return Right(created);
    } catch (e) {
      return Left(ServerFailure('Erro ao criar produto: $e'));
    }
  }

  @override
  Future<Either<Failure, ProductModel>> updateProduct(
      ProductModel product) async {
    try {
      final updated = await _datasource.updateProduct(product);
      return Right(updated);
    } catch (e) {
      return Left(ServerFailure('Erro ao atualizar produto: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> deleteProduct(String productId) async {
    try {
      await _datasource.deleteProduct(productId);
      return const Right(null);
    } catch (e) {
      return Left(ServerFailure('Erro ao deletar produto: $e'));
    }
  }

  @override
  Future<Either<Failure, void>> toggleAvailability(
    String productId,
    bool isAvailable,
  ) async {
    try {
      await _datasource.toggleAvailability(productId, isAvailable);
      return const Right(null);
    } catch (e) {
      return Left(
          ServerFailure('Erro ao atualizar disponibilidade do produto: $e'));
    }
  }
}
