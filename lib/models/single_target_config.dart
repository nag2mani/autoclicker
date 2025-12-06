class SingleTargetConfig {
  final double x;
  final double y;
  final int intervalMs;
  final int? durationMs;
  final bool runIndefinitely;
  final int? repeatCount;

  SingleTargetConfig({
    required this.x,
    required this.y,
    required this.intervalMs,
    this.durationMs,
    this.runIndefinitely = false,
    this.repeatCount,
  });

  Map<String, dynamic> toJson() {
    return {
      'x': x,
      'y': y,
      'intervalMs': intervalMs,
      'durationMs': durationMs,
      'runIndefinitely': runIndefinitely,
      'repeatCount': repeatCount,
    };
  }

  factory SingleTargetConfig.fromJson(Map<String, dynamic> json) {
    return SingleTargetConfig(
      x: (json['x'] as num).toDouble(),
      y: (json['y'] as num).toDouble(),
      intervalMs: json['intervalMs'] ?? 1000,
      durationMs: json['durationMs'],
      runIndefinitely: json['runIndefinitely'] ?? false,
      repeatCount: json['repeatCount'],
    );
  }

  SingleTargetConfig copyWith({
    double? x,
    double? y,
    int? intervalMs,
    int? durationMs,
    bool? runIndefinitely,
    int? repeatCount,
  }) {
    return SingleTargetConfig(
      x: x ?? this.x,
      y: y ?? this.y,
      intervalMs: intervalMs ?? this.intervalMs,
      durationMs: durationMs ?? this.durationMs,
      runIndefinitely: runIndefinitely ?? this.runIndefinitely,
      repeatCount: repeatCount ?? this.repeatCount,
    );
  }
}
