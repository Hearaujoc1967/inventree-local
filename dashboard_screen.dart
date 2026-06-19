import 'package:flutter/material.dart';
import '../services/item_service.dart';
import '../models/inventory_item.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final _itemService = ItemService();
  List<InventoryItem> _items = [];
  List<InventoryItem> _lowStock = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final items = await _itemService.getAll();
    final low = await _itemService.getLowStock();
    setState(() {
      _items = items;
      _lowStock = low;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    final totalValue = _items.fold<double>(
        0, (sum, item) => sum + (item.quantity * item.unitPrice));

    return RefreshIndicator(
      onRefresh: _load,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: _StatCard(
                  icon: Icons.inventory_2,
                  label: 'Artículos',
                  value: '${_items.length}',
                  color: Colors.blue,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.warning_amber,
                  label: 'Stock bajo',
                  value: '${_lowStock.length}',
                  color: Colors.orange,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _StatCard(
                  icon: Icons.attach_money,
                  label: 'Valor total',
                  value: totalValue.toStringAsFixed(2),
                  color: Colors.green,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          if (_lowStock.isNotEmpty) ...[
            Text('Artículos con stock bajo',
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 8),
            ..._lowStock.map((item) => Card(
                  child: ListTile(
                    leading: const Icon(Icons.warning_amber, color: Colors.orange),
                    title: Text(item.name),
                    subtitle: Text(
                        'Cantidad: ${item.quantity} (mínimo: ${item.minQuantity})'),
                  ),
                )),
          ] else
            const Center(
              child: Padding(
                padding: EdgeInsets.only(top: 40),
                child: Text('No hay artículos con stock bajo 🎉'),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.icon,
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Icon(icon, color: color, size: 28),
            const SizedBox(height: 8),
            Text(value,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold)),
            Text(label, style: Theme.of(context).textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}
