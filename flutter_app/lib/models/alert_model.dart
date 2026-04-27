enum AlertLevel { info, warning, danger }

class AlertModel {
  final String     id;
  final String     title;
  final String     message;
  final DateTime   timestamp;
  final AlertLevel level;
  final bool       isRead;

  AlertModel({
    required this.id,
    required this.title,
    required this.message,
    required this.timestamp,
    this.level   = AlertLevel.warning,
    this.isRead  = false,
  });

  String get timeLabel {
    final now  = DateTime.now();
    final diff = now.difference(timestamp);
    if (diff.inMinutes < 1)  return 'À l\'instant';
    if (diff.inHours   < 1)  return 'Il y a ${diff.inMinutes} min';
    if (diff.inHours   < 24) return 'Il y a ${diff.inHours}h';
    return 'Hier, ${timestamp.hour.toString().padLeft(2,'0')}:${timestamp.minute.toString().padLeft(2,'0')}';
  }

  bool get isWarning => level == AlertLevel.warning;
  bool get isDanger  => level == AlertLevel.danger;

  factory AlertModel.fromJson(Map<String, dynamic> json) {
    return AlertModel(
      id:        json['id']      as String,
      title:     json['title']   as String,
      message:   json['message'] as String,
      timestamp: DateTime.parse(json['timestamp'] as String),
      level:     _levelFromString(json['level'] as String? ?? 'warning'),
      isRead:    json['is_read'] as bool? ?? false,
    );
  }

  static AlertLevel _levelFromString(String s) {
    switch (s) {
      case 'danger':  return AlertLevel.danger;
      case 'info':    return AlertLevel.info;
      default:        return AlertLevel.warning;
    }
  }

  // Génère une alerte locale quand un seuil est dépassé
  factory AlertModel.threshold({
    required String sensorName,
    required double value,
    required String unit,
    required AlertLevel level,
  }) {
    final label = level == AlertLevel.danger ? 'CRITIQUE' : 'Attention';
    return AlertModel(
      id:        DateTime.now().millisecondsSinceEpoch.toString(),
      title:     '$label : $sensorName',
      message:   'Valeur mesurée : $value$unit',
      timestamp: DateTime.now(),
      level:     level,
    );
  }
}
