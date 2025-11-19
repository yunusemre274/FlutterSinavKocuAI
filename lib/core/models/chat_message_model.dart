import 'package:cloud_firestore/cloud_firestore.dart';

class ChatMessageModel {
  final String id;
  final String userId;
  final String sender; // 'user' veya 'ai'
  final String text;
  final DateTime timestamp;

  ChatMessageModel({
    required this.id,
    required this.userId,
    required this.sender,
    required this.text,
    required this.timestamp,
  });

  bool get isUser => sender == 'user';
  bool get isAi => sender == 'ai';

  // CopyWith method
  ChatMessageModel copyWith({
    String? id,
    String? userId,
    String? sender,
    String? text,
    DateTime? timestamp,
  }) {
    return ChatMessageModel(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      sender: sender ?? this.sender,
      text: text ?? this.text,
      timestamp: timestamp ?? this.timestamp,
    );
  }

  // ToJson method
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'userId': userId,
      'sender': sender,
      'text': text,
      'timestamp': Timestamp.fromDate(timestamp),
    };
  }

  // FromJson method
  factory ChatMessageModel.fromJson(Map<String, dynamic> json) {
    return ChatMessageModel(
      id: json['id'] as String,
      userId: json['userId'] as String,
      sender: json['sender'] as String,
      text: json['text'] as String,
      timestamp: (json['timestamp'] as Timestamp).toDate(),
    );
  }

  // FromFirestore method
  factory ChatMessageModel.fromFirestore(DocumentSnapshot doc) {
    final data = doc.data() as Map<String, dynamic>;
    return ChatMessageModel.fromJson({...data, 'id': doc.id});
  }

  // Formatted timestamp (HH:MM)
  String get formattedTime {
    return '${timestamp.hour.toString().padLeft(2, '0')}:${timestamp.minute.toString().padLeft(2, '0')}';
  }

  // Formatted date (DD/MM/YYYY)
  String get formattedDate {
    return '${timestamp.day}/${timestamp.month}/${timestamp.year}';
  }
}
