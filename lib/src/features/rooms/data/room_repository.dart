import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/room_model.dart';

class RoomRepository {
  static const String _key = 'nestora.rooms.v1';

  Future<List<RoomModel>> getAll() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null || raw.isEmpty) return [];
    try {
      final data = jsonDecode(raw) as List<dynamic>;
      return data
          .map((item) => RoomModel.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> save(RoomModel room) async {
    final rooms = await getAll();
    final index = rooms.indexWhere((item) => item.id == room.id);
    if (index == -1) {
      rooms.add(room);
    } else {
      rooms[index] = room;
    }
    await _write(rooms);
  }

  Future<void> clearAll() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  Future<void> delete(String id) async {
    final rooms = await getAll();
    rooms.removeWhere((room) => room.id == id);
    await _write(rooms);
  }

  Future<void> _write(List<RoomModel> rooms) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(rooms.map((room) => room.toJson()).toList()),
    );
  }
}
