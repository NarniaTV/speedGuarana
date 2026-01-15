import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:speed_guarana/app/theme/app_theme.dart';
import 'package:speed_guarana/features/cart/presentation/providers/cart_provider.dart';
import 'package:speed_guarana/features/cart/presentation/widgets/cart_item_card.dart';
import 'package:speed_guarana/features/cart/presentation/widgets/payment_method_selector.dart';
import 'package:speed_guarana/features/orders/data/models/order_model.dart';
import 'package:speed_guarana/shared/widgets/custom_button.dart';
import 'package:speed_guarana/shared/widgets/custom_text_field.dart';
import 'package:speed_guarana/shared/widgets/loading_overlay.dart';

class CartScreen extends ConsumerStatefulWidget {
  const CartScreen({super.key});

  @override
  ConsumerState<CartScreen> createState() => _CartScreenState();
}

class _CartScreenState extends ConsumerState<CartScreen> {
  PaymentMethod? _selectedPaymentMethod;
  final _tableNumberController = TextEditingController();
  final _observationsController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _tableNumberController.dispose();
    _observationsController.dispose();
    super.dispose();
  }

  Future<void> _handleCheckout() async {
    if (_selectedPaymentMethod == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecione uma forma de pagamento'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() => _isLoading = true);

    final controller = ref.read(ordersControllerProvider);
    final success = await controller.createOrderFromCart(
      paymentMethod: _selectedPaymentMethod!,
      tableNumber: _tableNumberController.text.trim(),
      observations: _observationsController.text.trim(),
    );

    setState(() => _isLoading = false);

    if (mounted) {
      if (success) {
        Navigator.pop(context);
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pedido enviado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Erro ao enviar pedido. Tente novamente.'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cartState = ref.watch(cartProvider);
    final currencyFormat = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
      decimalDigits: 2,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('Carrinho'),
        actions: [
          if (cartState.items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep),
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (context) => AlertDialog(
                    title: const Text('Limpar Carrinho'),
                    content: const Text(
                      'Deseja remover todos os itens do carrinho?',
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context),
                        child: const Text('Cancelar'),
                      ),
                      TextButton(
                        onPressed: () {
                          ref.read(cartProvider.notifier).clear();
                          Navigator.pop(context);
                        },
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.red,
                        ),
                        child: const Text('Limpar'),
                      ),
                    ],
                  ),
                );
              },
            ),
        ],
      ),
      body: LoadingOverlay(
        isLoading: _isLoading,
        message: 'Enviando pedido...',
        child: cartState.isEmpty
            ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.shopping_cart_outlined,
                      size: 100,
                      color: Colors.grey[400],
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Seu carrinho está vazio',
                      style: TextStyle(
                        fontSize: 20,
                        color: Colors.grey[600],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Adicione produtos do cardápio',
                      style: TextStyle(
                        fontSize: 14,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              )
            : Column(
                children: [
                  // Lista de itens
                  Expanded(
                    child: ListView.builder(
                      itemCount: cartState.items.length,
                      itemBuilder: (context, index) {
                        final item = cartState.items[index];
                        return CartItemCard(
                          item: item,
                          index: index,
                          onIncrement: () {
                            ref
                                .read(cartProvider.notifier)
                                .incrementQuantity(index);
                          },
                          onDecrement: () {
                            ref
                                .read(cartProvider.notifier)
                                .decrementQuantity(index);
                          },
                          onRemove: () {
                            ref.read(cartProvider.notifier).removeItem(index);
                          },
                        );
                      },
                    ),
                  ),
                  // Resumo e checkout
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
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        // Número da mesa
                        CustomTextField(
                          controller: _tableNumberController,
                          label: 'Número da Mesa (opcional)',
                          hint: 'Ex: 5',
                          prefixIcon: Icons.table_bar,
                          keyboardType: TextInputType.number,
                        ),
                        const SizedBox(height: 12),
                        // Observações
                        CustomTextField(
                          controller: _observationsController,
                          label: 'Observações (opcional)',
                          hint: 'Ex: Entregar rápido',
                          prefixIcon: Icons.note,
                          maxLines: 2,
                        ),
                        const SizedBox(height: 20),
                        // Forma de pagamento
                        PaymentMethodSelector(
                          selectedMethod: _selectedPaymentMethod,
                          onMethodSelected: (method) {
                            setState(() {
                              _selectedPaymentMethod = method;
                            });
                          },
                        ),
                        const SizedBox(height: 20),
                        // Resumo de valores
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Subtotal:'),
                            Text(currencyFormat.format(cartState.subtotal)),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Taxa de entrega:'),
                            Text(currencyFormat.format(cartState.deliveryFee)),
                          ],
                        ),
                        const Divider(height: 24),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Total:',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            Text(
                              currencyFormat.format(cartState.total),
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: AppTheme.primaryGreen,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 20),
                        SizedBox(
                          width: double.infinity,
                          child: CustomButton(
                            text: 'Enviar Pedido',
                            onPressed: _handleCheckout,
                            icon: Icons.send,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
