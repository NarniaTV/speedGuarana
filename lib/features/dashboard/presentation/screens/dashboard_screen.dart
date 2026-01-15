import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:speed_guarana/app/theme/app_theme.dart';
import 'package:speed_guarana/features/auth/presentation/providers/auth_provider.dart';
import 'package:speed_guarana/features/dashboard/data/repositories/analytics_repository.dart';
import 'package:speed_guarana/features/orders/data/models/order_model.dart';

// Provider do repository
final analyticsRepositoryProvider = Provider<AnalyticsRepository>((ref) {
  return AnalyticsRepository();
});

// Provider de métricas do dashboard
final dashboardMetricsProvider = FutureProvider<DashboardMetrics>((ref) async {
  final user = ref.watch(authStateProvider).asData?.value;
  if (user == null) {
    return DashboardMetrics.empty();
  }

  final repository = ref.watch(analyticsRepositoryProvider);

  final totalSales = await repository.getTotalSales(user.companyId);
  final todaySales = await repository.getTodaySales(user.companyId);
  final ordersCount = await repository.getOrdersCountByStatus(user.companyId);
  final averageTicket = await repository.getAverageTicket(user.companyId);
  final topProducts = await repository.getTopProducts(user.companyId);

  return DashboardMetrics(
    totalSales: totalSales,
    todaySales: todaySales,
    ordersCount: ordersCount,
    averageTicket: averageTicket,
    topProducts: topProducts,
  );
});

class DashboardMetrics {
  final double totalSales;
  final double todaySales;
  final Map<OrderStatus, int> ordersCount;
  final double averageTicket;
  final List<TopProduct> topProducts;

  DashboardMetrics({
    required this.totalSales,
    required this.todaySales,
    required this.ordersCount,
    required this.averageTicket,
    required this.topProducts,
  });

  factory DashboardMetrics.empty() {
    return DashboardMetrics(
      totalSales: 0.0,
      todaySales: 0.0,
      ordersCount: {},
      averageTicket: 0.0,
      topProducts: [],
    );
  }

  int get totalOrders => ordersCount.values.fold(0, (sum, count) => sum + count);
}

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final metricsAsync = ref.watch(dashboardMetricsProvider);
    final user = ref.watch(authStateProvider).asData?.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Dashboard Financeiro'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              ref.invalidate(dashboardMetricsProvider);
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              ref.read(authControllerProvider).signOut();
            },
          ),
        ],
      ),
      body: metricsAsync.when(
        data: (metrics) => RefreshIndicator(
          onRefresh: () async {
            ref.invalidate(dashboardMetricsProvider);
          },
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(
                'Olá, ${user?.name ?? "Admin"}! 👋',
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                'Aqui está o resumo do seu negócio',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),
              
              // Cards de métricas principais
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      title: 'Saldo Total',
                      value: _formatCurrency(metrics.totalSales),
                      icon: Icons.account_balance_wallet,
                      color: AppTheme.primaryGreen,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      title: 'Vendas Hoje',
                      value: _formatCurrency(metrics.todaySales),
                      icon: Icons.today,
                      color: Colors.blue,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: _MetricCard(
                      title: 'Ticket Médio',
                      value: _formatCurrency(metrics.averageTicket),
                      icon: Icons.receipt,
                      color: Colors.orange,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _MetricCard(
                      title: 'Total Pedidos',
                      value: metrics.totalOrders.toString(),
                      icon: Icons.shopping_bag,
                      color: Colors.purple,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              
              // Status dos Pedidos
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Status dos Pedidos',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      _StatusRow(
                        label: 'Pendentes',
                        count: metrics.ordersCount[OrderStatus.pending] ?? 0,
                        color: Colors.orange,
                      ),
                      _StatusRow(
                        label: 'Em Preparo',
                        count: metrics.ordersCount[OrderStatus.preparing] ?? 0,
                        color: Colors.blue,
                      ),
                      _StatusRow(
                        label: 'Prontos',
                        count: metrics.ordersCount[OrderStatus.ready] ?? 0,
                        color: Colors.green,
                      ),
                      _StatusRow(
                        label: 'Concluídos',
                        count: metrics.ordersCount[OrderStatus.completed] ?? 0,
                        color: Colors.grey,
                      ),
                      _StatusRow(
                        label: 'Cancelados',
                        count: metrics.ordersCount[OrderStatus.cancelled] ?? 0,
                        color: Colors.red,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              
              // Top Produtos
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Top 5 Produtos Mais Vendidos',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      if (metrics.topProducts.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(16.0),
                          child: Text('Nenhum produto vendido ainda'),
                        )
                      else
                        ...metrics.topProducts.asMap().entries.map((entry) {
                          final index = entry.key;
                          final product = entry.value;
                          return _ProductRow(
                            position: index + 1,
                            name: product.productName,
                            quantity: product.quantitySold,
                            revenue: product.totalRevenue,
                          );
                        }),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, stack) => Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.error_outline, size: 64, color: Colors.red[300]),
              const SizedBox(height: 16),
              Text('Erro ao carregar dashboard: $error'),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: () {
                  ref.invalidate(dashboardMetricsProvider);
                },
                child: const Text('Tentar Novamente'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatCurrency(double value) {
    final format = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
      decimalDigits: 2,
    );
    return format.format(value);
  }
}

class _MetricCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;

  const _MetricCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(icon, color: color, size: 24),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              title,
              style: TextStyle(
                fontSize: 13,
                color: Colors.grey[600],
              ),
            ),
            const SizedBox(height: 4),
            Text(
              value,
              style: const TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  final String label;
  final int count;
  final Color color;

  const _StatusRow({
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(label)),
          Text(
            count.toString(),
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProductRow extends StatelessWidget {
  final int position;
  final String name;
  final int quantity;
  final double revenue;

  const _ProductRow({
    required this.position,
    required this.name,
    required this.quantity,
    required this.revenue,
  });

  @override
  Widget build(BuildContext context) {
    final format = NumberFormat.currency(
      locale: 'pt_BR',
      symbol: 'R\$',
      decimalDigits: 2,
    );

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(
              color: AppTheme.primaryGreen.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Center(
              child: Text(
                '$position',
                style: TextStyle(
                  color: AppTheme.primaryGreen,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  name,
                  style: const TextStyle(fontWeight: FontWeight.w500),
                ),
                Text(
                  '$quantity ${quantity == 1 ? "venda" : "vendas"}',
                  style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
          ),
          Text(
            format.format(revenue),
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
