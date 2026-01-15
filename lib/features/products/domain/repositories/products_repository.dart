import 'package:dartz/dartz.dart';
import 'package:speed_guarana/core/errors/failures.dart';
import 'package:speed_guarana/features/products/data/models/product_model.dart';

abstract class ProductsRepository {
  /// Stream de produtos da empresa
  Stream<List<ProductModel>> watchProducts(String companyId);
  
  /// Obter todos os produtos da empresa
  Future<Either<Failure, List<ProductModel>>> getProducts(String companyId);
  
  /// Obter produto por ID
  Future<Either<Failure, ProductModel>> getProductById(String productId);
  
  /// Obter produtos por categoria
  Future<Either<Failure, List<ProductModel>>> getProductsByCategory(
    String companyId,
    ProductCategory category,
  );
  
  /// Obter produtos em destaque
  Future<Either<Failure, List<ProductModel>>> getFeaturedProducts(String companyId);
  
  /// Buscar produtos
  Future<Either<Failure, List<ProductModel>>> searchProducts(
    String companyId,
    String query,
  );
  
  /// Criar produto
  Future<Either<Failure, ProductModel>> createProduct(ProductModel product);
  
  /// Atualizar produto
  Future<Either<Failure, ProductModel>> updateProduct(ProductModel product);
  
  /// Deletar produto
  Future<Either<Failure, void>> deleteProduct(String productId);
  
  /// Atualizar disponibilidade do produto
  Future<Either<Failure, void>> toggleAvailability(
    String productId,
    bool isAvailable,
  );
}
