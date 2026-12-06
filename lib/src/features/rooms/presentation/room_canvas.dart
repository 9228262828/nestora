import 'package:flutter/material.dart';
import '../models/room_model.dart';

class RoomCanvas extends StatelessWidget {
  const RoomCanvas({
    super.key,
    required this.room,
    this.selectedId,
    this.onSelected,
    this.onMoved,
  });

  final RoomModel room;
  final String? selectedId;
  final ValueChanged<String?>? onSelected;
  final void Function(String id, double x, double y)? onMoved;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final available = Size(constraints.maxWidth, constraints.maxHeight);
        final aspect = room.width / room.length;
        var width = available.width;
        var height = width / aspect;
        if (height > available.height) {
          height = available.height;
          width = height * aspect;
        }
        final rect = Rect.fromCenter(
          center: Offset(available.width / 2, available.height / 2),
          width: width,
          height: height,
        );

        return Stack(
          children: [
            Positioned.fromRect(
              rect: rect,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  color: Color(room.floorColor),
                  border: Border.all(color: const Color(0xFFB6AFA6), width: 5),
                  boxShadow: const [
                    BoxShadow(
                      color: Colors.black12,
                      blurRadius: 16,
                      offset: Offset(0, 7),
                    ),
                  ],
                ),
                child: CustomPaint(painter: _GridPainter()),
              ),
            ),
            ...room.furniture.map((item) {
              final itemWidth = rect.width * item.width;
              final itemHeight = rect.height * item.height;
              final center = Offset(
                rect.left + rect.width * item.x,
                rect.top + rect.height * item.y,
              );
              final selected = selectedId == item.id;

              return Positioned(
                left: center.dx - itemWidth / 2,
                top: center.dy - itemHeight / 2,
                width: itemWidth,
                height: itemHeight,
                child: GestureDetector(
                  onTap: () => onSelected?.call(item.id),
                  onPanStart: (_) => onSelected?.call(item.id),
                  onPanUpdate: (details) {
                    final x = ((center.dx + details.delta.dx - rect.left) /
                            rect.width)
                        .clamp(0.0, 1.0);
                    final y = ((center.dy + details.delta.dy - rect.top) /
                            rect.height)
                        .clamp(0.0, 1.0);
                    onMoved?.call(item.id, x, y);
                  },
                  child: Transform.rotate(
                    angle: item.rotation,
                    child: Container(
                      decoration: BoxDecoration(
                        color: Color(item.color),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                          color: selected ? Colors.white : Colors.black26,
                          width: selected ? 3 : 1,
                        ),
                      ),
                      child: Icon(
                        _iconFor(item.type),
                        color: Colors.white,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              );
            }),
          ],
        );
      },
    );
  }

  IconData _iconFor(String type) {
    switch (type.toLowerCase()) {
      case 'bed':
        return Icons.bed_rounded;
      case 'sofa':
        return Icons.weekend_rounded;
      case 'table':
        return Icons.table_restaurant_rounded;
      case 'wardrobe':
        return Icons.door_sliding_rounded;
      default:
        return Icons.chair_alt_rounded;
    }
  }
}

class _GridPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0x22000000)
      ..strokeWidth = .7;
    for (double x = 24; x < size.width; x += 24) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), paint);
    }
    for (double y = 24; y < size.height; y += 24) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
