import 'furniture_item.dart';

class RoomModel {
  const RoomModel({
    required this.id,
    required this.name,
    required this.width,
    required this.length,
    this.wallColor = 0xFFF0EDE7,
    this.floorColor = 0xFFD8C8B5,
    this.furniture = const [],
  });

  final String id;
  final String name;
  final double width;
  final double length;
  final int wallColor;
  final int floorColor;
  final List<FurnitureItem> furniture;

  RoomModel copyWith({
    String? name,
    double? width,
    double? length,
    int? wallColor,
    int? floorColor,
    List<FurnitureItem>? furniture,
  }) =>
      RoomModel(
        id: id,
        name: name ?? this.name,
        width: width ?? this.width,
        length: length ?? this.length,
        wallColor: wallColor ?? this.wallColor,
        floorColor: floorColor ?? this.floorColor,
        furniture: furniture ?? this.furniture,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'name': name,
        'width': width,
        'length': length,
        'wallColor': wallColor,
        'floorColor': floorColor,
        'furniture': furniture.map((item) => item.toJson()).toList(),
      };

  factory RoomModel.fromJson(Map<String, dynamic> json) => RoomModel(
        id: json['id'] as String,
        name: json['name'] as String,
        width: (json['width'] as num).toDouble(),
        length: (json['length'] as num).toDouble(),
        wallColor: json['wallColor'] as int? ?? 0xFFF0EDE7,
        floorColor: json['floorColor'] as int? ?? 0xFFD8C8B5,
        furniture: (json['furniture'] as List<dynamic>? ?? [])
            .map((item) => FurnitureItem.fromJson(
                  Map<String, dynamic>.from(item as Map),
                ))
            .toList(),
      );
}
