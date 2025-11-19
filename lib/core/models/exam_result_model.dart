import 'package:cloud_firestore/cloud_firestore.dart';

class SubjectScore {
  final int correct;
  final int incorrect;
  final int empty;

  SubjectScore({
    required this.correct,
    required this.incorrect,
    required this.empty,
  });

  double get net => correct - (incorrect * 0.25);

  SubjectScore copyWith({
    int? correct,
    int? incorrect,
    int? empty,
  }) {
    return SubjectScore(
      correct: correct ?? this.correct,
      incorrect: incorrect ?? this.incorrect,
      empty: empty ?? this.empty,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'correct': correct,
      'incorrect': incorrect,
      'empty': empty,
    };
  }

  factory SubjectScore.fromJson(Map<String, dynamic> json) {
    return SubjectScore(
      correct: json['correct'] as int,
      incorrect: json['incorrect'] as int,
      empty: json['empty'] as int,
    );
  }
}

class ExamResultModel {
  final String id;
  final String userId;
  final String examName;
  final DateTime examDate;
  final Map<String, SubjectScore>
      subjects; // Örn: {'Matematik': SubjectScore(...), 'Türkçe': SubjectScore(...)}
  final DateTime createdAt;

  ExamResultModel({
    required this.id,
    required this.userId,
    required this.examName,
    required this.examDate,
    required this.subjects,
    required this.createdAt,
  });

  // Toplam net hesaplama
  double get totalNet {
    return subjects.values.fold(0.0, (prev, subject) => prev + subject.net);
  }

  // CopyWith method
  ExamResultModel copyWith({
    String? id,
    String? userId,
    String? examName,
    DateTime? examDate,
    Map<String, SubjectScore>? subjects,
    DateTime? createdAt,
  }) {
    return ExamResultModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      examName: examName ?? this.examName,
      examDate: examDate ?? this.examDate,
      subjects: subjects ?? this.subjects,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // ToJson method
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'examName': examName,
      'examDate': Timestamp.fromDate(examDate),
      'subjects': subjects.map((key, value) => MapEntry(key, value.toJson())),
      'createdAt': Timestamp.fromDate(createdAt),
    };
  }

  // FromJson method
  factory ExamResultModel.fromJson(Map<String, dynamic> json) {
    final subjectsData = json['subjects'] as Map<String, dynamic>;
    final subjects = subjectsData.map(
      (key, value) =>
          MapEntry(key, SubjectScore.fromJson(value as Map<String, dynamic>)),
    );

    return ExamResultModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      examName: json['examName'] as String,
      examDate: (json['examDate'] as Timestamp).toDate(),
      subjects: subjects,
      createdAt: (json['createdAt'] as Timestamp).toDate(),
    );
  }

  // FromFirestore method
  factory ExamResultModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ExamResultModel.fromJson({...data, 'id': doc.id});
  }
}
