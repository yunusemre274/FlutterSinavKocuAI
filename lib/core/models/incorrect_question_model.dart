import 'package:cloud_firestore/cloud_firestore.dart';

class IncorrectQuestionModel {
  final String id;
  final String userId;
  final String examResultId; // Hangi denemeye ait
  final String subject; // Ders adı (örn: "Matematik")
  final String topic; // Konu adı (örn: "Fonksiyonlar")
  final String? questionText; // Sorunun metni (opsiyonel)
  final String? questionImageUrl; // Sorunun fotoğrafı (opsiyonel)
  final String aiSolutionText; // AI'ın ürettiği çözüm
  final bool isLearned; // Kullanıcı bu konuyu öğrendi mi?
  final DateTime createdAt;
  final DateTime? learnedAt; // Öğrenildi olarak işaretlenme tarihi

  IncorrectQuestionModel({
    required this.id,
    required this.userId,
    required this.examResultId,
    required this.subject,
    required this.topic,
    this.questionText,
    this.questionImageUrl,
    required this.aiSolutionText,
    this.isLearned = false,
    required this.createdAt,
    this.learnedAt,
  });

  // CopyWith method
  IncorrectQuestionModel copyWith({
    String? id,
    String? userId,
    String? examResultId,
    String? subject,
    String? topic,
    String? questionText,
    String? questionImageUrl,
    String? aiSolutionText,
    bool? isLearned,
    DateTime? createdAt,
    DateTime? learnedAt,
  }) {
    return IncorrectQuestionModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      examResultId: examResultId ?? this.examResultId,
      subject: subject ?? this.subject,
      topic: topic ?? this.topic,
      questionText: questionText ?? this.questionText,
      questionImageUrl: questionImageUrl ?? this.questionImageUrl,
      aiSolutionText: aiSolutionText ?? this.aiSolutionText,
      isLearned: isLearned ?? this.isLearned,
      createdAt: createdAt ?? this.createdAt,
      learnedAt: learnedAt ?? this.learnedAt,
    );
  }

  // ToJson method
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'examResultId': examResultId,
      'subject': subject,
      'topic': topic,
      'questionText': questionText,
      'questionImageUrl': questionImageUrl,
      'aiSolutionText': aiSolutionText,
      'isLearned': isLearned,
      'createdAt': Timestamp.fromDate(createdAt),
      'learnedAt': learnedAt != null ? Timestamp.fromDate(learnedAt!) : null,
    };
  }

  // FromJson method
  factory IncorrectQuestionModel.fromJson(Map<String, dynamic> json) {
    return IncorrectQuestionModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      examResultId: json['examResultId'] as String,
      subject: json['subject'] as String,
      topic: json['topic'] as String,
      questionText: json['questionText'] as String?,
      questionImageUrl: json['questionImageUrl'] as String?,
      aiSolutionText: json['aiSolutionText'] as String,
      isLearned: json['isLearned'] as bool? ?? false,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
      learnedAt: json['learnedAt'] != null
          ? (json['learnedAt'] as Timestamp).toDate()
          : null,
    );
  }

  // FromFirestore method
  factory IncorrectQuestionModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return IncorrectQuestionModel.fromJson({...data, 'id': doc.id});
  }
}
