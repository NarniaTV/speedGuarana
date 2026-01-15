import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:speed_guarana/app/theme/app_theme.dart';
import 'package:speed_guarana/features/cart/presentation/providers/cart_provider.dart';
import 'package:speed_guarana/features/products/data/models/product_model.dart';
import 'package:speed_guarana/shared/widgets/custom_button.dart';
import 'package:speed_guarana/shared/widgets/custom_text_field.dart';

class ProductDetailSheet extends ConsumerStatefulWidget {
  final ProductModel product;

  const ProductDetailSheet({
    super.key,
    required this.product,
  });

  @override
  ConsumerState<ProductDetailSheet> createState() => _ProductDetailSheetState();
}

class _ProductDetailSheetState extends ConsumerState<ProductDetailSheet> {
  final Map<String, bool> _selectedAddOns = {};
  final _observationsController = TextEditingController();
  int _quantity = 1;

  @override
  void dispose() {
    _observationsController.dispose();
    super.dispose();
  }

  double get _totalPrice {
    double total = widget.product.price * _quantity;
    
    for (var addOn in widget.product.addOns) {
      if (_selectedAddOns[addOn.name] == true) {
        total += addOn.price * _quantity;
      }
    }
    
    return total;
  }

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
      decimalDigits: 2,
    );

    return DraggableScrollableSheet(
      initialChildSize: 0.9,
      minChildSize: 0.5,
      maxChildSize: 0.9,
      builder: (context, scrollController) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: Column(
            children: [
              // Indicador de arraste
              Container(
                margin: const EdgeInsets.symmetric(vertical: 8),
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              // Conteúdo
              Expanded(
                child: ListView(
                  controller: scrollController,
                  padding: EdgeInsets.zero,
                  children: [
                    // Imagem
                    AspectRatio(
                      aspectRatio: 1.5,
                      child: CachedNetworkImage(
                        imageUrl: widget.product.imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: Colors.grey[200],
                          child: const Center(
                            child: CircularProgressIndicator(),
                          ),
                        ),
                        errorWidget: (context, url, error) => Container(
                          color: Colors.grey[200],
                          child: Icon(
                            Icons.local_drink,
                            size: 100,
                            color: AppTheme.primaryGreen,
                          ),
                        ),
                      ),
                    ),
                    // Informações
                    Padding(
                      padding: const EdgeInsets.all(20.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  widget.product.name,
                                  style: const TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 6,
                                ),
                                decoration: BoxDecoration(
                                  color: AppTheme.accentGreen.withValues(alpha: 0.2),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  widget.product.categoryName,
                                  style: TextStyle(
                                    color: AppTheme.primaryGreen,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Text(
                            widget.product.description,
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.grey[700],
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 20),
                          Text(
                            currencyFormat.format(widget.product.price),
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: AppTheme.primaryGreen,
                            ),
                          ),
                          // Adicionais
                          if (widget.product.addOns.isNotEmpty) ...[
                            const SizedBox(height: 24),
                            const Text(
                              'Adicionais',
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 12),
                            ...widget.product.addOns.map((addOn) {
                              return CheckboxListTile(
                                value: _selectedAddOns[addOn.name] ?? false,
                                onChanged: addOn.isAvailable
                                    ? (value) {
                                        setState(() {
                                          _selectedAddOns[addOn.name] =
                                              value ?? false;
                                        });
                                      }
                                    : null,
                                title: Text(addOn.name),
                                subtitle: Text(
                                  addOn.isAvailable
                                      ? '+ ${currencyFormat.format(addOn.price)}'
                                      : 'Indisponível',
                                ),
                                activeColor: AppTheme.primaryGreen,
                                controlAffinity:
                                    ListTileControlAffinity.leading,
                              );
                            }),
                          ],
                          // Observações
                          const SizedBox(height: 24),
                          const Text(
                            'Observações',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          CustomTextField(
                            controller: _observationsController,
                            label: 'Observações (opcional)',
                            hint: 'Ex: Sem açúcar, bem gelado...',
                            maxLines: 3,
                          ),
                          // Quantidade
                          const SizedBox(height: 24),
                          const Text(
                            'Quantidade',
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              IconButton(
                                onPressed: _quantity > 1
                                    ? () => setState(() => _quantity--)
                                    : null,
                                icon: const Icon(Icons.remove_circle_outline),
                                iconSize: 32,
                                color: AppTheme.primaryGreen,
                              ),
                              const SizedBox(width: 16),
                              Text(
                                '$_quantity',
                                style: const TextStyle(
                                  fontSize: 24,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(width: 16),
                              IconButton(
                                onPressed: () => setState(() => _quantity++),
                                icon: const Icon(Icons.add_circle),
                                iconSize: 32,
                                color: AppTheme.primaryGreen,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              // Botão de adicionar
              Container(
                padding: const EdgeInsets.all(20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.1),
                      blurRadius: 10,
                      offset: const Offset(0, -2),
                    ),
                  ],
                ),
                child: SizedBox(
                  width: double.infinity,
                  child: CustomButton(
                    text: 'Adicionar - ${currencyFormat.format(_totalPrice)}',
                    onPressed: () {
                      // Adicionar ao carrinho
                      final selectedAddOnsList = widget.product.addOns
                          .where((addOn) => _selectedAddOns[addOn.name] == true)
                          .toList();

                      ref.read(cartProvider.notifier).addItem(
                            product: widget.product,
                            quantity: _quantity,
                            selectedAddOns: selectedAddOnsList,
                            observations: _observationsController.text.trim(),
                          );

                      Navigator.pop(context);
                      
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            '${widget.product.name} adicionado ao carrinho!',
                          ),
                          duration: const Duration(seconds: 2),
                        ),
                      );
                    },
                    icon: Icons.shopping_cart,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
