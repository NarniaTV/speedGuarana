import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:speed_guarana/app/theme/app_theme.dart';
import 'package:speed_guarana/core/services/image_upload_service.dart';
import 'package:speed_guarana/features/auth/presentation/providers/auth_provider.dart';
import 'package:speed_guarana/features/products/data/models/product_model.dart';
import 'package:speed_guarana/features/products/presentation/providers/products_provider.dart';
import 'package:speed_guarana/shared/widgets/custom_button.dart';
import 'package:speed_guarana/shared/widgets/custom_text_field.dart';
import 'package:speed_guarana/shared/widgets/loading_overlay.dart';
import 'package:cached_network_image/cached_network_image.dart';

class AddEditProductScreen extends ConsumerStatefulWidget {
  final ProductModel? product;

  const AddEditProductScreen({super.key, this.product});

  @override
  ConsumerState<AddEditProductScreen> createState() =>
      _AddEditProductScreenState();
}

class _AddEditProductScreenState extends ConsumerState<AddEditProductScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _priceController = TextEditingController();
  final _imageUrlController = TextEditingController();
  final _sortOrderController = TextEditingController(text: '0');
  
  ProductCategory _selectedCategory = ProductCategory.tradicional;
  bool _isAvailable = true;
  bool _isFeatured = false;
  final List<AddOn> _addOns = [];
  final List<String> _tags = [];
  File? _selectedImage;
  bool _isLoading = false;

  final _imageUploadService = ImageUploadService();

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _loadProduct();
    }
  }

  void _loadProduct() {
    final product = widget.product!;
    _nameController.text = product.name;
    _descriptionController.text = product.description;
    _priceController.text = product.price.toString();
    _imageUrlController.text = product.imageUrl;
    _selectedCategory = product.category;
    _isAvailable = product.isAvailable;
    _isFeatured = product.isFeatured;
    _sortOrderController.text = product.sortOrder.toString();
    _addOns.addAll(product.addOns);
    _tags.addAll(product.tags);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descriptionController.dispose();
    _priceController.dispose();
    _imageUrlController.dispose();
    _sortOrderController.dispose();
    super.dispose();
  }

  Future<void> _pickImage() async {
    try {
      final image = await _imageUploadService.pickImageFromGallery();
      if (image != null) {
        setState(() {
          _selectedImage = File(image.path);
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro ao selecionar imagem: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _saveProduct() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final user = ref.read(authStateProvider).asData?.value;
      if (user == null) throw Exception('Usuário não autenticado');

      String imageUrl = _imageUrlController.text.trim();

      // Upload da nova imagem se selecionada
      if (_selectedImage != null) {
        imageUrl = await _imageUploadService.uploadProductImage(
          imageFile: _selectedImage!,
          companyId: user.companyId,
          productId: widget.product?.id,
        );
      }

      final product = ProductModel(
        id: widget.product?.id ?? '',
        companyId: user.companyId,
        name: _nameController.text.trim(),
        description: _descriptionController.text.trim(),
        price: double.parse(_priceController.text.trim()),
        category: _selectedCategory,
        imageUrl: imageUrl,
        isAvailable: _isAvailable,
        isFeatured: _isFeatured,
        sortOrder: int.parse(_sortOrderController.text.trim()),
        addOns: _addOns,
        tags: _tags,
        createdAt: widget.product?.createdAt ?? DateTime.now(),
        updatedAt: DateTime.now(),
      );

      final controller = ref.read(productsControllerProvider);
      final success = widget.product == null
          ? await controller.createProduct(product)
          : await controller.updateProduct(product);

      setState(() => _isLoading = false);

      if (mounted) {
        if (success) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(widget.product == null
                  ? 'Produto criado com sucesso!'
                  : 'Produto atualizado com sucesso!'),
              backgroundColor: Colors.green,
            ),
          );
        } else {
          throw Exception('Erro ao salvar produto');
        }
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erro: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.product == null ? 'Novo Produto' : 'Editar Produto'),
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        message: 'Salvando produto...',
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              // Imagem
              Center(
                child: GestureDetector(
                  onTap: _pickImage,
                  child: Container(
                    width: double.infinity,
                    height: 200,
                    decoration: BoxDecoration(
                      color: Colors.grey[200],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.grey[400]!),
                    ),
                    child: _selectedImage != null
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(12),
                            child: Image.file(
                              _selectedImage!,
                              fit: BoxFit.cover,
                            ),
                          )
                        : _imageUrlController.text.isNotEmpty
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(12),
                                child: CachedNetworkImage(
                                  imageUrl: _imageUrlController.text,
                                  fit: BoxFit.cover,
                                  errorWidget: (context, url, error) =>
                                      _buildPlaceholder(),
                                ),
                              )
                            : _buildPlaceholder(),
                  ),
                ),
              ),
              const SizedBox(height: 24),
              
              // Nome
              CustomTextField(
                controller: _nameController,
                label: 'Nome do Produto',
                hint: 'Ex: Guaraná Tradicional 300ml',
                prefixIcon: Icons.local_drink,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Digite o nome do produto';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Descrição
              CustomTextField(
                controller: _descriptionController,
                label: 'Descrição',
                hint: 'Descreva o produto',
                prefixIcon: Icons.description,
                maxLines: 3,
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Digite a descrição';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Preço
              CustomTextField(
                controller: _priceController,
                label: 'Preço (R\$)',
                hint: '10.00',
                prefixIcon: Icons.attach_money,
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Digite o preço';
                  }
                  if (double.tryParse(value) == null) {
                    return 'Preço inválido';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              
              // Categoria
              DropdownButtonFormField<ProductCategory>(
                initialValue: _selectedCategory,
                decoration: const InputDecoration(
                  labelText: 'Categoria',
                  prefixIcon: Icon(Icons.category),
                ),
                items: ProductCategory.values.map((category) {
                  return DropdownMenuItem(
                    value: category,
                    child: Text(_getCategoryLabel(category)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) {
                    setState(() => _selectedCategory = value);
                  }
                },
              ),
              const SizedBox(height: 16),
              
              // Ordem de exibição
              CustomTextField(
                controller: _sortOrderController,
                label: 'Ordem de Exibição',
                hint: '0',
                prefixIcon: Icons.sort,
                keyboardType: TextInputType.number,
              ),
              const SizedBox(height: 24),
              
              // Switches
              SwitchListTile(
                title: const Text('Disponível'),
                subtitle: const Text('Produto está disponível para venda'),
                value: _isAvailable,
                onChanged: (value) => setState(() => _isAvailable = value),
                activeThumbColor: AppTheme.primaryGreen,
              ),
              SwitchListTile(
                title: const Text('Produto em Destaque'),
                subtitle: const Text('Aparece no banner principal'),
                value: _isFeatured,
                onChanged: (value) => setState(() => _isFeatured = value),
                activeThumbColor: AppTheme.primaryGreen,
              ),
              
              const SizedBox(height: 24),
              
              // Adicionais
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Adicionais',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  IconButton(
                    icon: const Icon(Icons.add_circle),
                    color: AppTheme.primaryGreen,
                    onPressed: _showAddOnDialog,
                  ),
                ],
              ),
              if (_addOns.isEmpty)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Text('Nenhum adicional cadastrado'),
                ),
              ..._addOns.asMap().entries.map((entry) {
                final index = entry.key;
                final addOn = entry.value;
                return ListTile(
                  title: Text(addOn.name),
                  subtitle: Text('R\$ ${addOn.price.toStringAsFixed(2)}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete, color: Colors.red),
                    onPressed: () {
                      setState(() => _addOns.removeAt(index));
                    },
                  ),
                );
              }),
              
              const SizedBox(height: 40),
              
              // Botão salvar
              CustomButton(
                text: widget.product == null ? 'Criar Produto' : 'Atualizar Produto',
                onPressed: _saveProduct,
                icon: Icons.save,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(
          Icons.add_photo_alternate,
          size: 64,
          color: Colors.grey[400],
        ),
        const SizedBox(height: 8),
        Text(
          'Toque para adicionar foto',
          style: TextStyle(color: Colors.grey[600]),
        ),
      ],
    );
  }

  String _getCategoryLabel(ProductCategory category) {
    switch (category) {
      case ProductCategory.tradicional:
        return 'Tradicional';
      case ProductCategory.especial:
        return 'Especial';
      case ProductCategory.premium:
        return 'Premium';
      case ProductCategory.combo:
        return 'Combo';
      case ProductCategory.acompanhamento:
        return 'Acompanhamento';
    }
  }

  void _showAddOnDialog() {
    final nameController = TextEditingController();
    final priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Adicionar Adicional'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(
                labelText: 'Nome',
                hintText: 'Ex: Leite Ninho',
              ),
            ),
            const SizedBox(height: 16),
            TextField(
              controller: priceController,
              decoration: const InputDecoration(
                labelText: 'Preço (R\$)',
                hintText: '2.00',
              ),
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              if (nameController.text.isNotEmpty &&
                  priceController.text.isNotEmpty) {
                final price = double.tryParse(priceController.text);
                if (price != null) {
                  setState(() {
                    _addOns.add(AddOn(
                      name: nameController.text.trim(),
                      price: price,
                      isAvailable: true,
                    ));
                  });
                  Navigator.pop(context);
                }
              }
            },
            child: const Text('Adicionar'),
          ),
        ],
      ),
    );
  }
}
