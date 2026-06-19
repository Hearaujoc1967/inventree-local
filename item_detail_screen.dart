import 'package:flutter/material.dart';
import '../models/inventory_item.dart';
import '../models/stock_movement.dart';
import '../services/item_service.dart';
import 'item_edit_screen.dart';

class ItemDetailScreen extends StatefulWidget {
  final int itemId;
  const ItemDetailScreen({super.key, required this.itemId});

  @override
  State<ItemDetailScreen> createState() => _ItemDetailScreenState();
}

class _ItemDetailScreenState extends State<ItemDetailScreen> {
  final _itemService = ItemService();
  InventoryItem? _item;
  List<StockMovement> _movements = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final item = await _itemService.getById(widget.itemId);
    final movements = await _itemService.getMovementsForItem(widget.itemId);
    setState(() {
      _item = item;
      _movements = movements;
      _loading = false;
    });
  }

  Future<void> _showMovementDialog(MovementType type) async {
    final controller = TextEditingController();
    final noteController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(type == MovementType.stockIn
            ? 'Registrar entrada'
            : type == MovementType.stockOut
                ? 'Registrar salida'
                : 'Ajustar cantidad'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: controller,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Cantidad'),
              autofocus: true,
            ),
            TextField(
              controller: noteController,
              decoration: const InputDecoration(labelText: 'Nota (opcional)'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Confirmar')),
        ],
      ),
    );

    if (confirmed == true) {
      final qty = double.tryParse(controller.text) ?? 0;
      if (qty <= 0 && type != MovementType.adjustment) return;
      await _itemService.registerMovement(StockMovement(
        itemId: widget.itemId,
        type: type,
        quantity: qty,
        note: noteController.text.trim().isEmpty
            ? null
            : noteController.text.trim(),
      ));
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    if (_item == null) {
      return const Scaffold(body: Center(child: Text('Artículo no encontrado')));
    }

    final item = _item!;

    return Scaffold(
      appBar: AppBar(
        title: Text(item.name),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => ItemEditScreen(item: item)),
              );
              _load();
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline),
            onPressed: () async {
              final confirmed = await showDialog<bool>(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Eliminar artículo'),
                  content: const Text(
                      '¿Seguro que deseas eliminar este artículo? Esta acción no se puede deshacer.'),
                  actions: [
                    TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text('Cancelar')),
                    FilledButton(
                        onPressed: () => Navigator.pop(context, true),
                        child: const Text('Eliminar')),
                  ],
                ),
              );
              if (confirmed == true) {
                await _itemService.delete(item.id!);
                if (mounted) Navigator.pop(context);
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('SKU: ${item.sku ?? '-'}'),
                  if (item.description != null && item.description!.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(item.description!),
                    ),
                  const Divider(height: 24),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Cantidad actual: ${item.quantity}',
                          style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: item.isLowStock ? Colors.orange : null)),
                      Text('Mínimo: ${item.minQuantity}'),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text('Precio unitario: ${item.unitPrice}'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: () => _showMovementDialog(MovementType.stockIn),
                  icon: const Icon(Icons.add),
                  label: const Text('Entrada'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: FilledButton.tonalIcon(
                  onPressed: () => _showMovementDialog(MovementType.stockOut),
                  icon: const Icon(Icons.remove),
                  label: const Text('Salida'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () =>
                      _showMovementDialog(MovementType.adjustment),
                  icon: const Icon(Icons.tune),
                  label: const Text('Ajustar'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text('Historial de movimientos',
              style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: 8),
          if (_movements.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Text('Sin movimientos registrados.'),
            )
          else
            ..._movements.map((m) => ListTile(
                  leading: Icon(
                    m.type == MovementType.stockIn
                        ? Icons.arrow_downward
                        : m.type == MovementType.stockOut
                            ? Icons.arrow_upward
                            : Icons.tune,
                    color: m.type == MovementType.stockIn
                        ? Colors.green
                        : m.type == MovementType.stockOut
                            ? Colors.red
                            : Colors.blue,
                  ),
                  title: Text('${m.type.label}: ${m.quantity}'),
                  subtitle: Text(
                      '${m.date.toLocal()}'.split('.').first +
                          (m.note != null ? ' — ${m.note}' : '')),
                )),
        ],
      ),
    );
  }
}
