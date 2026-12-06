class FurnitureItem {
  const FurnitureItem({
    required this.id,
    required this.type,
    required this.x,
    required this.y,
    required this.width,
    required this.height,
    this.rotation = 0,
    this.color = 0xFF8876D5,
  });

  final String id;
  final String type;
  final double x;
  final double y;
  final double width;
  final double height;
  final double rotation;
  final int color;

  FurnitureItem copyWith({
    double? x,
    double? y,
    double? rotation,
    int? color,
    double? width,
    double? height,
  }) =>
      FurnitureItem(
        id: id,
        type: type,
        x: x ?? this.x,
        y: y ?? this.y,
        width: width ?? this.width,
        height: height ?? this.height,
        rotation: rotation ?? this.rotation,
        color: color ?? this.color,
      );

  Map<String, Object?> toJson() => {
        'id': id,
        'type': type,
        'x': x,
        'y': y,
        'width': width,
        'height': height,
        'rotation': rotation,
        'color': color,
      };

  factory FurnitureItem.fromJson(Map<String, dynamic> json) => FurnitureItem(
        id: json['id'] as String,
        type: json['type'] as String,
        x: (json['x'] as num).toDouble(),
        y: (json['y'] as num).toDouble(),
        width: (json['width'] as num).toDouble(),
        height: (json['height'] as num).toDouble(),
        rotation: (json['rotation'] as num?)?.toDouble() ?? 0,
        color: json['color'] as int? ?? 0xFF8876D5,
      );
}
