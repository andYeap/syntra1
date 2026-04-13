import 'package:erp_flutter/presentation/auth/auth_controller.dart';
import 'package:erp_flutter/presentation/expenses/expense_controller.dart';
import 'package:erp_flutter/presentation/products/product_controller.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ProductController>().loadProducts();
      context.read<ExpenseController>().loadExpenses();
    });
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthController>();
    final products = context.watch<ProductController>();
    final expenses = context.watch<ExpenseController>();
    final theme = Theme.of(context);
    final currFmt = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    final userName = auth.currentSession?.user.name ?? 'Pengguna';

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard'), centerTitle: false),
      body: RefreshIndicator(
        onRefresh: () async {
          await products.loadProducts();
          await expenses.loadExpenses();
        },
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Greeting
            Text('Selamat datang,', style: theme.textTheme.bodyLarge),
            Text(
              userName,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 24),

            // Stat cards
            if (products.isLoading || expenses.isLoading)
              const Center(child: CircularProgressIndicator())
            else ...[
              _buildStatGrid(context, [
                _StatData(
                  icon: Icons.inventory_2_outlined,
                  label: 'Total Produk',
                  value: '${products.products.length} item',
                  color: theme.colorScheme.primaryContainer,
                  iconColor: theme.colorScheme.onPrimaryContainer,
                ),
                _StatData(
                  icon: Icons.layers_outlined,
                  label: 'Total Stok',
                  value: '${products.totalStok} pcs',
                  color: theme.colorScheme.secondaryContainer,
                  iconColor: theme.colorScheme.onSecondaryContainer,
                ),
                _StatData(
                  icon: Icons.monetization_on_outlined,
                  label: 'Nilai Produk',
                  value: currFmt.format(products.totalNilaiStok),
                  color: theme.colorScheme.tertiaryContainer,
                  iconColor: theme.colorScheme.onTertiaryContainer,
                ),
                _StatData(
                  icon: Icons.receipt_long_outlined,
                  label: 'Pengeluaran Bulan Ini',
                  value: currFmt.format(expenses.totalBulanIni),
                  color: const Color(0xFFFFE0E0),
                  iconColor: Colors.red.shade700,
                ),
              ]),
            ],

            if (products.error != null || expenses.error != null) ...[
              const SizedBox(height: 16),
              _ErrorBanner(message: products.error ?? expenses.error ?? ''),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildStatGrid(BuildContext context, List<_StatData> stats) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final crossCount = constraints.maxWidth > 500 ? 4 : 2;
        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossCount,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 1.15,
          ),
          itemCount: stats.length,
          itemBuilder: (context, i) => _StatCard(data: stats[i]),
        );
      },
    );
  }
}

class _StatData {
  const _StatData({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
    required this.iconColor,
  });
  final IconData icon;
  final String label;
  final String value;
  final Color color;
  final Color iconColor;
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.data});
  final _StatData data;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: data.color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(data.icon, color: data.iconColor, size: 22),
            ),
            const Spacer(),
            Text(
              data.value,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 2),
            Text(
              data.label,
              style: theme.textTheme.bodySmall,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.red.shade50,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: Colors.red.shade700),
          const SizedBox(width: 8),
          Expanded(
            child: Text(message, style: TextStyle(color: Colors.red.shade900)),
          ),
        ],
      ),
    );
  }
}
