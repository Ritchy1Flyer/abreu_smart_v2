enum SensorType { temperature, waterLevel }

enum SensorStatus { normal, warning, danger, unknown }

class SensorModel {
  final String      title;
  final double      value;
  final String      unit;
  final SensorType  type;
  final DateTime    updatedAt;
  final double?     levelPercentage;

  SensorModel({
    required this.title,
    required this.value,
    required this.unit,
    required this.type,
    required this.updatedAt,
    this.levelPercentage,
  });

  String get displayValue => type == SensorType.temperature
      ? value.toStringAsFixed(1)
      : value.toStringAsFixed(0);

  SensorStatus statusFor({
    double? tempMin,
    double? tempMax,
    double? levelMin,
  }) {
    if (type == SensorType.temperature) {
      final min = tempMin ?? 20.0;
      final max = tempMax ?? 28.0;
      if (value < min - 3 || value > max + 3) return SensorStatus.danger;
      if (value < min || value > max) return SensorStatus.warning;
      return SensorStatus.normal;
    } else {
      final min = levelMin ?? 20.0;
      if (value < min / 2) return SensorStatus.danger;
      if (value < min)     return SensorStatus.warning;
      return SensorStatus.normal;
    }
  }

  String statusTextFor({double? tempMin, double? tempMax, double? levelMin}) {
    switch (statusFor(tempMin: tempMin, tempMax: tempMax, levelMin: levelMin)) {
      case SensorStatus.normal:  return type == SensorType.temperature ? 'Optimale' : 'Suffisant';
      case SensorStatus.warning: return type == SensorType.temperature ? 'Attention' : 'Niveau bas';
      case SensorStatus.danger:  return type == SensorType.temperature ? 'Critique' : 'Vide !';
      case SensorStatus.unknown: return 'Inconnu';
    }
  }

  factory SensorModel.initial(SensorType type) {
    return SensorModel(
      title:      type == SensorType.temperature ? "Température Eau" : "Niveau d'Eau",
      value:      0,
      unit:       type == SensorType.temperature ? '°C' : '%',
      type:       type,
      updatedAt:  DateTime.now(),
      levelPercentage: type == SensorType.waterLevel ? 0.0 : null,
    );
  }

  SensorModel copyWith({double? value, DateTime? updatedAt}) {
    return SensorModel(
      title:           title,
      value:           value ?? this.value,
      unit:            unit,
      type:            type,
      updatedAt:       updatedAt ?? this.updatedAt,
      levelPercentage: type == SensorType.waterLevel
          ? ((value ?? this.value) / 100.0).clamp(0.0, 1.0)
          : null,
    );
  }
}

class SensorHistory {
  final DateTime timestamp;
  final double   temperature;
  final double   waterLevel;

  SensorHistory({
    required this.timestamp,
    required this.temperature,
    required this.waterLevel,
  });

  factory SensorHistory.fromJson(Map<String, dynamic> json) {
    return SensorHistory(
      timestamp:   DateTime.parse(json['time'] as String),
      temperature: (json['temperature'] as num).toDouble(),
      waterLevel:  (json['water_level'] as num).toDouble(),
    );
  }
}
