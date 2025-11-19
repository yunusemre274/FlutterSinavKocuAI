// YKS için standart dersler
class AppConstants {
  static const List<String> yksSubjects = [
    'Türkçe',
    'Matematik',
    'Fizik',
    'Kimya',
    'Biyoloji',
    'Tarih',
    'Coğrafya',
    'Felsefe',
    'Din Kültürü',
    'İngilizce',
  ];

  // Her ders için maksimum soru sayıları (TYT/AYT ortalaması)
  static const Map<String, int> subjectMaxQuestions = {
    'Türkçe': 40,
    'Matematik': 40,
    'Fizik': 14,
    'Kimya': 13,
    'Biyoloji': 13,
    'Tarih': 10,
    'Coğrafya': 6,
    'Felsefe': 12,
    'Din Kültürü': 6,
    'İngilizce': 20,
  };

  // Firestore koleksiyon adları
  static const String usersCollection = 'users';
  static const String examResultsCollection = 'exam_results';
  static const String incorrectQuestionsCollection = 'incorrect_questions';
  static const String pomodoroSessionsCollection = 'pomodoro_sessions';
  static const String buildingsCollection = 'buildings';
  static const String chatMessagesCollection = 'chat_messages';
}
