import 'package:flutter/material.dart';
import 'package:speed_guarana/app/theme/app_theme.dart';
import 'package:speed_guarana/features/orders/data/models/order_model.dart';

class PaymentMethodSelector extends StatelessWidget {
  final PaymentMethod? selectedMethod;
  final Function(PaymentMethod) onMethodSelected;

  const PaymentMethodSelector({
    super.key,
    required this.selectedMethod,
    required this.onMethodSelected,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Forma de Pagamento',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 12),
        _PaymentMethodOption(
          method: PaymentMethod.pix,
          icon: Icons.qr_code_2,
          label: 'PIX',
          isSelected: selectedMethod == PaymentMethod.pix,
          onTap: () => onMethodSelected(PaymentMethod.pix),
        ),
        const SizedBox(height: 8),
        _PaymentMethodOption(
          method: PaymentMethod.cash,
          icon: Icons.monetization_on,
          label: 'Dinheiro',
          isSelected: selectedMethod == PaymentMethod.cash,
          onTap: () => onMethodSelected(PaymentMethod.cash),
        ),
        const SizedBox(height: 8),
        _PaymentMethodOption(
          method: PaymentMethod.creditCard,
          icon: Icons.credit_card,
          label: 'Cartão de Crédito',
          isSelected: selectedMethod == PaymentMethod.creditCard,
          onTap: () => onMethodSelected(PaymentMethod.creditCard),
        ),
        const SizedBox(height: 8),
        _PaymentMethodOption(
          method: PaymentMethod.debitCard,
          icon: Icons.credit_card,
          label: 'Cartão de Débito',
          isSelected: selectedMethod == PaymentMethod.debitCard,
          onTap: () => onMethodSelected(PaymentMethod.debitCard),
        ),
      ],
    );
  }
}

class _PaymentMethodOption extends StatelessWidget {
  final PaymentMethod method;
  final IconData icon;
  final String label;
  final bool isSelected;
  final VoidCallback onTap;

  const _PaymentMethodOption({
    required this.method,
    required this.icon,
    required this.label,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isSelected ? AppTheme.primaryGreen.withValues(alpha: 0.1) : Colors.white,
          border: Border.all(
            color: isSelected ? AppTheme.primaryGreen : Colors.grey[300]!,
            width: 2,
          ),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              color: isSelected ? AppTheme.primaryGreen : Colors.grey[600],
              size: 28,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  color: isSelected ? AppTheme.primaryGreen : Colors.black87,
                ),
              ),
            ),
            if (isSelected)
              Icon(
                Icons.check_circle,
                color: AppTheme.primaryGreen,
              ),
          ],
        ),
      ),
    );
  }
}
