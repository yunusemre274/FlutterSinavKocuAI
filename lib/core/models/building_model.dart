import 'package:cloud_firestore/cloud_firestore.dart';

class BuildingModel {
  final String id;
  final String userId;
  final String type; // 'market', 'ev', 'otel', 'kasap'
  final double posX; // X koordinatı
  final double posY; // Y koordinatı
  final DateTime dateCreated;

  BuildingModel({
    required this.id,
    required this.userId,
    required this.type,
    required this.posX,
    required this.posY,
    required this.dateCreated,
  });

  // CopyWith method
  BuildingModel copyWith({
    String? id,
    String? userId,
    String? type,
    double? posX,
    double? posY,
    DateTime? dateCreated,
  }) {
    return BuildingModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      type: type ?? this.type,
      posX: posX ?? this.posX,
      posY: posY ?? this.posY,
      dateCreated: dateCreated ?? this.dateCreated,
    );
  }

  // ToJson method
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'type': type,
      'posX': posX,
      'posY': posY,
      'dateCreated': Timestamp.fromDate(dateCreated),
    };
  }

  // FromJson method
  factory BuildingModel.fromJson(Map<String, dynamic> json) {
    return BuildingModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      type: json['type'] as String,
      posX: (json['posX'] as num).toDouble(),
      posY: (json['posY'] as num).toDouble(),
      dateCreated: (json['dateCreated'] as Timestamp).toDate(),
    );
  }

  // FromFirestore method
  factory BuildingModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return BuildingModel.fromJson({...data, 'id': doc.id});
  }

  // Bina türüne göre emoji/icon döndür
  String get emoji {
    switch (type.toLowerCase()) {
      case 'ev':
        return '🏠';
      case 'market':
        return '🏪';
      case 'otel':
        return '🏨';
      case 'kasap':
        return '🥩';
      default:
        return '🏢';
    }
  }
}
