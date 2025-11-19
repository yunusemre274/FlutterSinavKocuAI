import 'package:cloud_firestore/cloud_firestore.dart';

class PomodoroSessionModel {
  final String id;
  final String userId;
  final int durationMinutes; // Çalışılan dakika
  final DateTime dateCompleted; // Tamamlanma tarihi
  final String subject; // Ders (örn: "Matematik")
  final String topic; // Konu (örn: "Fonksiyonlar")
  final bool isSuccessful; // Başarılı mı tamamlandı?

  PomodoroSessionModel({
    required this.id,
    required this.userId,
    required this.durationMinutes,
    required this.dateCompleted,
    required this.subject,
    required this.topic,
    required this.isSuccessful,
  });

  // CopyWith method
  PomodoroSessionModel copyWith({
    String? id,
    String? userId,
    int? durationMinutes,
    DateTime? dateCompleted,
    String? subject,
    String? topic,
    bool? isSuccessful,
  }) {
    return PomodoroSessionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      durationMinutes: durationMinutes ?? this.durationMinutes,
      dateCompleted: dateCompleted ?? this.dateCompleted,
      subject: subject ?? this.subject,
      topic: topic ?? this.topic,
      isSuccessful: isSuccessful ?? this.isSuccessful,
    );
  }

  // ToJson method
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'durationMinutes': durationMinutes,
      'dateCompleted': Timestamp.fromDate(dateCompleted),
      'subject': subject,
      'topic': topic,
      'isSuccessful': isSuccessful,
    };
  }

  // FromJson method
  factory PomodoroSessionModel.fromJson(Map<String, dynamic> json) {
    return PomodoroSessionModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      durationMinutes: json['durationMinutes'] as int,
      dateCompleted: (json['dateCompleted'] as Timestamp).toDate(),
      subject: json['subject'] as String,
      topic: json['topic'] as String,
      isSuccessful: json['isSuccessful'] as bool? ?? true,
    );
  }

  // FromFirestore method
  factory PomodoroSessionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return PomodoroSessionModel.fromJson({...data, 'id': doc.id});
  }

  // Saat:Dakika formatında süre döndür
  String get formattedDuration {
    final hours = durationMinutes ~/ 60;
    final minutes = durationMinutes % 60;
    if (hours > 0) {
      return '$hours Sa $minutes Dk';
    }
    return '$minutes Dk';
  }
}
