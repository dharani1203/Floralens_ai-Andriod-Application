// lib/models/prediction_model.dart
class PredictionModel {
  final String id;
  final String userId;
  final String type; // 'medicinal' or 'disease'
  final String predictedClass;
  final double confidence;
  final String imagePath;
  final DateTime timestamp;

  PredictionModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.predictedClass,
    required this.confidence,
    required this.imagePath,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'userId': userId,
        'type': type,
        'predictedClass': predictedClass,
        'confidence': confidence,
        'imagePath': imagePath,
        'timestamp': timestamp.toIso8601String(),
      };

  factory PredictionModel.fromMap(Map<String, dynamic> map) => PredictionModel(
        id: map['id'] as String,
        userId: map['userId'] as String,
        type: map['type'] as String,
        predictedClass: map['predictedClass'] as String,
        confidence: (map['confidence'] as num).toDouble(),
        imagePath: map['imagePath'] as String,
        timestamp: DateTime.parse(map['timestamp'] as String),
      );
}
