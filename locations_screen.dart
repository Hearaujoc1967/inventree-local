import 'package:flutter/material.dart';
import '../models/stock_location.dart';
import '../services/location_service.dart';

class LocationsScreen extends StatefulWidget {
  const LocationsScreen({super.key});

  @override
  State<LocationsScreen> createState() => _LocationsScreenState();
}

class _LocationsScreenState extends State<LocationsScreen> {
  final _service = LocationService();
  List<StockLocation> _locations = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    setState(() => _loading = true);
    final locations = await _service.getAll();
    setState(() {
      _locations = locations;
      _loading = false;
    });
  }

  Future<void> _showEditDialog({StockLocation? location}) async {
    final nameController = TextEditingController(text: location?.name ?? '');
    final descController =
        TextEditingController(text: location?.description ?? '');

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(location == null ? 'Nueva ubicación' : 'Editar ubicación'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: const InputDecoration(labelText: 'Nombre'),
              autofocus: true,
            ),
            TextField(
              controller: descController,
              decoration: const InputDecoration(labelText: 'Descripción'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Guardar')),
        ],
      ),
    );

    if (confirmed == true && nameController.text.trim().isNotEmpty) {
      if (location == null) {
        await _service.create(StockLocation(
          name: nameController.text.trim(),
          description: descController.text.trim(),
        ));
      } else {
        await _service.update(StockLocation(
          id: location.id,
          name: nameController.text.trim(),
          description: descController.text.trim(),
          parentId: location.parentId,
        ));
      }
      _load();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _locations.isEmpty
              ? const Center(child: Text('No hay ubicaciones todavía.'))
              : ListView.builder(
                  itemCount: _locations.length,
                  itemBuilder: (context, index) {
                    final l = _locations[index];
                    return ListTile(
                      leading: const Icon(Icons.location_on),
                      title: Text(l.name),
                      subtitle:
                          l.description != null ? Text(l.description!) : null,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit, size: 20),
                            onPressed: () => _showEditDialog(location: l),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline, size: 20),
                            onPressed: () async {
                              await _service.delete(l.id!);
                              _load();
                            },
                          ),
                        ],
                      ),
                    );
                  },
                ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showEditDialog(),
        child: const Icon(Icons.add),
      ),
    );
  }
}
