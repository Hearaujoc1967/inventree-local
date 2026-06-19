import 'package:flutter/material.dart';
import '../models/inventory_item.dart';
import '../models/category.dart';
import '../models/stock_location.dart';
import '../services/item_service.dart';
import '../services/category_service.dart';
import '../services/location_service.dart';

class ItemEditScreen extends StatefulWidget {
  final InventoryItem? item;
  const ItemEditScreen({super.key, this.item});

  @override
  State<ItemEditScreen> createState() => _ItemEditScreenState();
}

class _ItemEditScreenState extends State<ItemEditScreen> {
  final _formKey = GlobalKey<FormState>();
  final _itemService = ItemService();
  final _categoryService = CategoryService();
  final _locationService = LocationService();

  late TextEditingController _nameController;
  late TextEditingController _skuController;
  late TextEditingController _descController;
  late TextEditingController _quantityController;
  late TextEditingController _minQuantityController;
  late TextEditingController _priceController;

  List<Category> _categories = [];
  List<StockLocation> _locations = [];
  int? _categoryId;
  int? _locationId;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _nameController = TextEditingController(text: item?.name ?? '');
    _skuController = TextEditingController(text: item?.sku ?? '');
    _descController = TextEditingController(text: item?.description ?? '');
    _quantityController =
        TextEditingController(text: item?.quantity.toString() ?? '0');
    _minQuantityController =
        TextEditingController(text: item?.minQuantity.toString() ?? '0');
    _priceController =
        TextEditingController(text: item?.unitPrice.toString() ?? '0');
    _categoryId = item?.categoryId;
    _locationId = item?.locationId;
    _loadOptions();
  }

  Future<void> _loadOptions() async {
    final categories = await _categoryService.getAll();
    final locations = await _locationService.getAll();
    setState(() {
      _categories = categories;
      _locations = locations;
      _loading = false;
    });
  }

  Future<void> _save() async {
    if (!_formKey.currentState!.validate()) return;

    final item = InventoryItem(
      id: widget.item?.id,
      name: _nameController.text.trim(),
      sku: _skuController.text.trim(),
      description: _descController.text.trim(),
      categoryId: _categoryId,
      locationId: _locationId,
      quantity: double.tryParse(_quantityController.text) ?? 0,
      minQuantity: double.tryParse(_minQuantityController.text) ?? 0,
      unitPrice: double.tryParse(_priceController.text) ?? 0,
      createdAt: widget.item?.createdAt,
    );

    if (widget.item == null) {
      await _itemService.create(item);
    } else {
      await _itemService.update(item);
    }

    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.item == null ? 'Nuevo artículo' : 'Editar artículo'),
        actions: [
          IconButton(onPressed: _save, icon: const Icon(Icons.save)),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Form(
              key: _formKey,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  TextFormField(
                    controller: _nameController,
                    decoration: const InputDecoration(labelText: 'Nombre *'),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _skuController,
                    decoration: const InputDecoration(labelText: 'SKU / Código'),
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _descController,
                    decoration: const InputDecoration(labelText: 'Descripción'),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: _categoryId,
                    decoration: const InputDecoration(labelText: 'Categoría'),
                    items: _categories
                        .map((c) => DropdownMenuItem(
                            value: c.id, child: Text(c.name)))
                        .toList(),
                    onChanged: (v) => setState(() => _categoryId = v),
                  ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<int>(
                    value: _locationId,
                    decoration: const InputDecoration(labelText: 'Ubicación'),
                    items: _locations
                        .map((l) => DropdownMenuItem(
                            value: l.id, child: Text(l.name)))
                        .toList(),
                    onChanged: (v) => setState(() => _locationId = v),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: _quantityController,
                          decoration:
                              const InputDecoration(labelText: 'Cantidad'),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: TextFormField(
                          controller: _minQuantityController,
                          decoration: const InputDecoration(
                              labelText: 'Cantidad mínima'),
                          keyboardType: TextInputType.number,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _priceController,
                    decoration:
                        const InputDecoration(labelText: 'Precio unitario'),
                    keyboardType: TextInputType.number,
                  ),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: _save,
                    icon: const Icon(Icons.save),
                    label: const Text('Guardar'),
                  ),
                ],
              ),
            ),
    );
  }
}
