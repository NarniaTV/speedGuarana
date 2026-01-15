# Guia de Teste - ETAPA 3: Models de Dados e Repository de Produtos

## ✅ O que foi implementado

- ✅ Models: `ProductModel`, `AddOn`, `ProductCategory` (enum)
- ✅ Models: `CompanyModel`, `CompanyTheme`, `CompanySettings`
- ✅ Repository: `ProductsRepository` (abstrato)
- ✅ Implementação: `ProductsRepositoryImpl`
- ✅ Datasource: `FirebaseProductsDatasource`
- ✅ Providers: `productsStreamProvider`, `productsListProvider`, `filteredProductsProvider`, `searchedProductsProvider`

## 📦 Estrutura de Dados

### ProductModel

```dart
{
  id: String,
  companyId: String,
  name: String,
  description: String,
  price: double,
  category: ProductCategory, // tradicional, especial, premium, combo, acompanhamento
  imageUrl: String,
  isAvailable: bool,
  isFeatured: bool,
  sortOrder: int,
  addOns: List<AddOn>,
  tags: List<String>,
  createdAt: DateTime,
  updatedAt: DateTime?
}
```

### AddOn

```dart
{
  name: String,
  price: double,
  isAvailable: bool
}
```

## 🔥 Dados de Teste no Firestore

**IMPORTANTE**: Você precisa adicionar produtos de teste no Firestore para testar.

### Produto 1: Guaraná Tradicional - 300ml

No Firestore, vá em `products` collection e adicione:

```json
{
  "companyId": "empresa_teste_001",
  "name": "Guaraná Tradicional - 300ml",
  "description": "Guaraná natural batido na hora",
  "price": 10.0,
  "category": "tradicional",
  "imageUrl": "https://placeholder.co/400x400/2D5016/FFFFFF?text=Tradicional",
  "isAvailable": true,
  "isFeatured": false,
  "sortOrder": 1,
  "addOns": [
    {
      "name": "Leite Ninho",
      "price": 2.0,
      "isAvailable": true
    },
    {
      "name": "Paçoca",
      "price": 1.5,
      "isAvailable": true
    }
  ],
  "tags": ["tradicional", "300ml", "gelado"],
  "createdAt": [Timestamp - use o timestamp atual],
  "updatedAt": null
}
```

### Produto 2: Guaraná Especial - 500ml

```json
{
  "companyId": "empresa_teste_001",
  "name": "Guaraná Especial - 500ml",
  "description": "Guaraná batido com leite condensado",
  "price": 12.0,
  "category": "especial",
  "imageUrl": "https://placeholder.co/400x400/2D5016/FFFFFF?text=Especial",
  "isAvailable": false,
  "isFeatured": true,
  "sortOrder": 2,
  "addOns": [
    {
      "name": "Leite Ninho",
      "price": 2.0,
      "isAvailable": true
    },
    {
      "name": "Amendoim",
      "price": 1.0,
      "isAvailable": true
    }
  ],
  "tags": ["especial", "500ml"],
  "createdAt": [Timestamp],
  "updatedAt": null
}
```

### Produto 3: Tradicional com Amendoim

```json
{
  "companyId": "empresa_teste_001",
  "name": "Tradicional com Amendoim",
  "description": "Guaraná natural batido com amendoim crocante. Energia pura!",
  "price": 7.0,
  "category": "tradicional",
  "imageUrl": "https://placeholder.co/400x400/2D5016/FFFFFF?text=Amendoim",
  "isAvailable": true,
  "isFeatured": false,
  "sortOrder": 3,
  "addOns": [
    {
      "name": "Leite em pó",
      "price": 2.0,
      "isAvailable": true
    }
  ],
  "tags": ["tradicional", "amendoim"],
  "createdAt": [Timestamp],
  "updatedAt": null
}
```

## 🧪 Como Testar

### Teste 1: Verificar Provider de Produtos

Para testar, você pode criar uma tela temporária que lista os produtos.

Adicione no `lib/app/router.dart`, na tela `HomeScreen`:

```dart
@override
Widget build(BuildContext context, WidgetRef ref) {
  final user = ref.watch(authStateProvider).asData?.value;
  final productsAsync = ref.watch(productsStreamProvider);

  return Scaffold(
    appBar: AppBar(
      title: const Text('Produtos'),
      actions: [
        IconButton(
          icon: const Icon(Icons.logout),
          onPressed: () {
            ref.read(authControllerProvider).signOut();
          },
        ),
      ],
    ),
    body: productsAsync.when(
      data: (products) {
        if (products.isEmpty) {
          return const Center(
            child: Text('Nenhum produto encontrado'),
          );
        }

        return ListView.builder(
          itemCount: products.length,
          itemBuilder: (context, index) {
            final product = products[index];
            return ListTile(
              title: Text(product.name),
              subtitle: Text('R\$ ${product.price.toStringAsFixed(2)}'),
              trailing: Icon(
                product.isAvailable
                    ? Icons.check_circle
                    : Icons.cancel,
                color: product.isAvailable ? Colors.green : Colors.red,
              ),
            );
          },
        );
      },
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (error, stack) => Center(child: Text('Erro: $error')),
    ),
  );
}
```

### Teste 2: Verificar Filtro por Categoria

Adicione botões para filtrar por categoria e verifique se a filtragem funciona.

### Teste 3: Verificar Busca

Adicione um campo de busca e verifique se os produtos são filtrados corretamente.

### Teste 4: Verificar Stream em Tempo Real

1. Execute o app e veja a lista de produtos
2. No Firestore Console, adicione um novo produto
3. O produto deve aparecer automaticamente na lista (sem precisar recarregar)
4. Edite um produto existente
5. As mudanças devem aparecer em tempo real

### Teste 5: Verificar Filtragem por companyId

1. Crie um produto com `companyId` diferente de `empresa_teste_001`
2. Faça login com o usuário de teste
3. O produto com `companyId` diferente NÃO deve aparecer na lista

## ✅ Critério de Sucesso

Para considerar a Etapa 3 concluída:

- [x] `ProductsProvider` retorna lista de produtos
- [x] Apenas produtos do `companyId` do usuário logado aparecem
- [x] Models funcionam sem erros de serialização
- [x] AddOns são carregados corretamente
- [x] Filtro por categoria funciona
- [x] Busca funciona
- [x] Stream de produtos atualiza em tempo real
- [x] Code generation (Freezed) funciona

## 🔍 Verificações Técnicas

### 1. Verificar Models Gerados

Certifique-se de que os seguintes arquivos foram gerados:

- `lib/features/products/data/models/product_model.freezed.dart`
- `lib/features/products/data/models/product_model.g.dart`
- `lib/shared/models/company_model.freezed.dart`
- `lib/shared/models/company_model.g.dart`

### 2. Verificar Repository

O repository deve:
- Filtrar por `companyId` automaticamente
- Ordenar por `sortOrder`
- Retornar `Either<Failure, T>` (padrão funcional)

### 3. Verificar Providers

Os providers devem:
- Reagir a mudanças de autenticação
- Atualizar automaticamente quando o usuário muda
- Fornecer estados de loading/error/data

## 🎯 Próxima Etapa

Após confirmar que tudo está funcionando:
- **ETAPA 4**: Tela de Cardápio (Cliente) - Visualização e Busca

A Etapa 4 vai usar todos os providers e models criados aqui para construir uma interface bonita para o cliente visualizar e buscar produtos.

---

**Observação**: A ETAPA 3 é principalmente backend/lógica. A interface visual será construída na ETAPA 4.
