import 'package:flutter/material.dart';
import '../models/furniture_item.dart';
import '../models/room_model.dart';
import 'room_canvas.dart';

class RoomEditorScreen extends StatefulWidget {
  const RoomEditorScreen({
    super.key,
    required this.initialRoom,
    this.onChanged,
  });

  final RoomModel initialRoom;
  final ValueChanged<RoomModel>? onChanged;

  @override
  State<RoomEditorScreen> createState() => _RoomEditorScreenState();
}

class _RoomEditorScreenState extends State<RoomEditorScreen> {
  late RoomModel _room;
  String? _selectedId;

  @override
  void initState() {
    super.initState();
    _room = widget.initialRoom;
  }

  void _notify() => widget.onChanged?.call(_room);

  void _addFurniture(String type) {
    final item = FurnitureItem(
      id: DateTime.now().microsecondsSinceEpoch.toString(),
      type: type,
      x: .5,
      y: .5,
      width: type == 'bed' ? .34 : .24,
      height: type == 'bed' ? .25 : .18,
      color: type == 'bed' ? 0xFF7186A8 : 0xFF8876D5,
    );
    setState(() {
      _room = _room.copyWith(furniture: [..._room.furniture, item]);
      _selectedId = item.id;
    });
    _notify();
  }

  void _moveFurniture(String id, double x, double y) {
    setState(() {
      _room = _room.copyWith(
        furniture: _room.furniture
            .map((item) => item.id == id ? item.copyWith(x: x, y: y) : item)
            .toList(),
      );
    });
    _notify();
  }

  void _deleteSelected() {
    if (_selectedId == null) return;
    setState(() {
      _room = _room.copyWith(
        furniture: _room.furniture.where((item) => item.id != _selectedId).toList(),
      );
      _selectedId = null;
    });
    _notify();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_room.name),
        actions: [
          IconButton(
            tooltip: 'Delete selected furniture',
            onPressed: _selectedId == null ? null : _deleteSelected,
            icon: const Icon(Icons.delete_outline_rounded),
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: RoomCanvas(
                room: _room,
                selectedId: _selectedId,
                onSelected: (id) => setState(() => _selectedId = id),
                onMoved: _moveFurniture,
              ),
            ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  _tool(Icons.bed_rounded, 'Bed', 'bed'),
                  _tool(Icons.weekend_rounded, 'Sofa', 'sofa'),
                  _tool(Icons.table_restaurant_rounded, 'Table', 'table'),
                  _tool(Icons.door_sliding_rounded, 'Wardrobe', 'wardrobe'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _tool(IconData icon, String label, String type) {
    return OutlinedButton.icon(
      onPressed: () => _addFurniture(type),
      icon: Icon(icon),
      label: Text(label),
    );
  }
}
