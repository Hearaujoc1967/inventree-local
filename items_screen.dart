import 'package:flutter/material.dart';
import '../models/inventory_item.dart';
import '../services/item_service.dart';
import 'item_detail_screen.dart';
import 'item_edit_screen.dart';

class ItemsScreen extends StatefulWidget {
  const ItemsScreen({super.key});

  @override
  State<ItemsScreen> createState() => _ItemsScreenState();
}

class _ItemsScreenState extends State<ItemsScreen> {
  final _itemService = ItemService();
  final _searchController = TextEditingController();
  List<InventoryItem> _items = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load({String? query}) async {
    setState(() => _loading = true);
    final items = await _itemService.getAll(query: query);
    setState(() {
      _items = items;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Buscar por nombre o SKU...',
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12)),
              ),
              onChanged: (value) => _load(query: value),
            ),
          ),
          Expanded(
            child: _loading
                ? const Center(child: CircularProgressIndicator())
                : _items.isEmpty
                    ? const Center(child: Text('No hay artículos todavía.'))
                    : ListView.builder(
                        itemCount: _items.length,
                        itemBuilder: (context, index) {
                          final item = _items[index];
                          return Card(
                            margin: const EdgeInsets.symmetric(
                                horizontal: 12, vertical: 4),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: item.isLowStock
                                    ? Colors.orange.withOpacity(0.2)
                                    : Theme.of(context)
                                        .colorScheme
                                        .primaryContainer,
                                child: Icon(
                                  Icons.inventory_2,
                                  color: item.isLowStock
                                      ? Colors.orange
                                      : Theme.of(context).colorScheme.primary,
                                ),
                              ),
                              title: Text(item.name),
                              subtitle: Text(
                                  'SKU: ${item.sku ?? '-'}  •  Cantidad: ${item.quantity}'),
                              trailing: item.isLowStock
                                  ? const Icon(Icons.warning_amber,
                                      color: Colors.orange)
                                  : null,
                              onTap: () async {
                                await Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        ItemDetailScreen(itemId: item.id!),
                                  ),
                                );
                                _load(query: _searchController.text);
                              },
                            ),
                          );
                        },
                      ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const ItemEditScreen()),
          );
          _load(query: _searchController.text);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}
