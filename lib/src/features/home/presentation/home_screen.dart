import 'package:flutter/material.dart';
import '../../../core/localization/nestora_strings.dart';
import '../../../core/widgets/nestora_empty_state.dart';
import '../../rooms/data/room_repository.dart';
import '../../rooms/models/room_model.dart';
import '../../rooms/presentation/room_editor_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final RoomRepository _repository = RoomRepository();
  List<RoomModel> _rooms = [];
  bool _loading = true;

  NestoraStrings get _strings => NestoraStrings.of(context);

  @override
  void initState() {
    super.initState();
    _loadRooms();
  }

  Future<void> _loadRooms() async {
    final rooms = await _repository.getAll();
    if (!mounted) return;
    setState(() {
      _rooms = rooms;
      _loading = false;
    });
  }

  Future<void> _createRoom() async {
    final nameController = TextEditingController();
    final widthController = TextEditingController(text: '4');
    final lengthController = TextEditingController(text: '5');

    final result = await showDialog<RoomModel>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_strings.createRoom),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              decoration: InputDecoration(labelText: _strings.roomName),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: widthController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: '${_strings.width} (${_strings.meters})'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: lengthController,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(labelText: '${_strings.length} (${_strings.meters})'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(_strings.cancel),
          ),
          FilledButton(
            onPressed: () {
              final name = nameController.text.trim();
              final width = double.tryParse(widthController.text.trim());
              final length = double.tryParse(lengthController.text.trim());
              if (name.isEmpty || width == null || length == null ||
                  width <= 0 || length <= 0 || width > 30 || length > 30) {
                return;
              }
              Navigator.pop(
                dialogContext,
                RoomModel(
                  id: DateTime.now().microsecondsSinceEpoch.toString(),
                  name: name,
                  width: width,
                  length: length,
                ),
              );
            },
            child: Text(_strings.createRoom),
          ),
        ],
      ),
    );

    nameController.dispose();
    widthController.dispose();
    lengthController.dispose();

    if (result == null) return;
    await _repository.save(result);
    await _loadRooms();
    if (!mounted) return;
    _openEditor(result);
  }

  Future<void> _openEditor(RoomModel room) async {
    var updatedRoom = room;
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => RoomEditorScreen(
          initialRoom: room,
          onChanged: (value) => updatedRoom = value,
        ),
      ),
    );
    await _repository.save(updatedRoom);
    await _loadRooms();
  }

  Future<void> _deleteRoom(RoomModel room) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(_strings.delete),
        content: Text(room.name),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: Text(_strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: Text(_strings.delete),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await _repository.delete(room.id);
      await _loadRooms();
    }
  }

  @override
  Widget build(BuildContext context) {
    final isArabic = _strings.isArabic;
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'NESTORA',
          style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: 1.8),
        ),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _loadRooms,
            icon: const Icon(Icons.refresh_rounded),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _createRoom,
        icon: const Icon(Icons.add_rounded),
        label: Text(_strings.createRoom),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _rooms.isEmpty
              ? NestoraEmptyState(
                  title: _strings.noProjects,
                  message: _strings.startFirst,
                  action: FilledButton.icon(
                    onPressed: _createRoom,
                    icon: const Icon(Icons.add_rounded),
                    label: Text(_strings.createRoom),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 100),
                  children: [
                    Text(
                      isArabic ? 'مساحتك تبدأ من هنا' : 'Your space starts here',
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      isArabic
                          ? 'أنشئ غرفك ورتّب الأثاث بالطريقة التي تحبها.'
                          : 'Create rooms and arrange furniture your way.',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 22),
                    ..._rooms.map(
                      (room) => Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 10,
                          ),
                          leading: Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: Theme.of(context).colorScheme.primaryContainer,
                              borderRadius: BorderRadius.circular(15),
                            ),
                            child: Icon(
                              Icons.meeting_room_outlined,
                              color: Theme.of(context).colorScheme.primary,
                            ),
                          ),
                          title: Text(
                            room.name,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            '${room.width} × ${room.length} ${_strings.meters} · ${room.furniture.length} ${isArabic ? 'قطع أثاث' : 'items'}',
                          ),
                          onTap: () => _openEditor(room),
                          trailing: PopupMenuButton<String>(
                            onSelected: (value) {
                              if (value == 'delete') _deleteRoom(room);
                              if (value == 'edit') _openEditor(room);
                            },
                            itemBuilder: (_) => [
                              PopupMenuItem(
                                value: 'edit',
                                child: Text(_strings.edit),
                              ),
                              PopupMenuItem(
                                value: 'delete',
                                child: Text(_strings.delete),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }
}
