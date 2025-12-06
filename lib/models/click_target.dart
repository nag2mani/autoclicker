import 'package:uuid/uuid.dart';

enum ActionType {
  tap,
  swipeUp,
  swipeDown,
  swipeLeft,
  swipeRight,
  swipeCustom,
}

class ClickTarget {
  final String id;
  final ActionType type;
  final double x;
  final double y;
  final double? endX;
  final double? endY;
  final int delayAfterMs;
  final int repeatCount;
  final int? longPressDurationMs;
  final int? swipeSpeed;

  ClickTarget({
    String? id,
    required this.type,
    required this.x,
    required this.y,
    this.endX,
    this.endY,
    this.delayAfterMs = 1000,
    this.repeatCount = 1,
    this.longPressDurationMs,
    this.swipeSpeed,
  }) : id = id ?? const Uuid().v4();

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'type': type.name,
      'x': x,
      'y': y,
      'endX': endX,
      'endY': endY,
      'delayAfterMs': delayAfterMs,
      'repeatCount': repeatCount,
      'longPressDurationMs': longPressDurationMs,
      'swipeSpeed': swipeSpeed,
    };
  }

  factory ClickTarget.fromJson(Map<String, dynamic> json) {
    return ClickTarget(
      id: json['id'],
      type: ActionType.values.firstWhere(
        (e) => e.name == json['type'],
        orElse: () => ActionType.tap,
      ),
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      endX: json['endX'] != null ? (json['endX'] as num).toDouble() : null,
      endY: json['endY'] != null ? (json['endY'] as num).toDouble() : null,
      delayAfterMs: json['delayAfterMs'] ?? 1000,
      repeatCount: json['repeatCount'] ?? 1,
      longPressDurationMs: json['longPressDurationMs'],
      swipeSpeed: json['swipeSpeed'],
    );
  }

  ClickTarget copyWith({
    String? id,
    ActionType? type,
    double? x,
    double? y,
    double? endX,
    double? endY,
    int? delayAfterMs,
    int? repeatCount,
    int? longPressDurationMs,
    int? swipeSpeed,
  }) {
    return ClickTarget(
      id: id ?? this.id,
      type: type ?? this.type,
      x: x ?? this.x,
      y: y ?? this.y,
      endX: endX ?? this.endX,
      endY: endY ?? this.endY,
      delayAfterMs: delayAfterMs ?? this.delayAfterMs,
      repeatCount: repeatCount ?? this.repeatCount,
      longPressDurationMs: longPressDurationMs ?? this.longPressDurationMs,
      swipeSpeed: swipeSpeed ?? this.swipeSpeed,
    );
  }
}
