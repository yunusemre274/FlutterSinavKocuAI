import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/exam_metadata_model.dart';

/// Deneme Sınavı Sonuçları Firestore Servisi
class ExamResultService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final String _collectionName = 'exam_results';

  /// Deneme sonucunu Firestore'a kaydet
  Future<String> saveExamResult({
    required ExamResult result,
    required String userId,
  }) async {
    try {
      // Firebase başlatılmamışsa hata fırlat
      if (!_isFirebaseInitialized()) {
        throw Exception(
            'Firebase henüz başlatılmadı. Lütfen main.dart\'da Firebase.initializeApp() çağırın.');
      }

      // Sonucu JSON'a çevir ve userId ekle
      final data = result.toJson();
      data['userId'] = userId;

      // Firestore'a kaydet
      final docRef = await _firestore.collection(_collectionName).add(data);

      return docRef.id;
    } catch (e) {
      throw Exception('Sonuç kaydedilemedi: $e');
    }
  }

  /// Firebase'in başlatılıp başlatılmadığını kontrol et
  bool _isFirebaseInitialized() {
    try {
      FirebaseFirestore.instance;
      return true;
    } catch (e) {
      return false;
    }
  }

  /// Kullanıcının tüm deneme sonuçlarını getir
  Stream<List<ExamResult>> getUserExamResults(String userId) {
    return _firestore
        .collection(_collectionName)
        .where('userId', isEqualTo: userId)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
      return snapshot.docs.map((doc) {
        final data = doc.data();
        // Document ID'yi data'ya ekle
        data['id'] = doc.id;
        return ExamResult.fromJson(data);
      }).toList();
    });
  }

  /// Belirli bir deneme sonucunu getir
  Future<ExamResult?> getExamResult(String resultId) async {
    try {
      final doc =
          await _firestore.collection(_collectionName).doc(resultId).get();

      if (!doc.exists) return null;

      final data = doc.data()!;
      data['id'] = doc.id;
      return ExamResult.fromJson(data);
    } catch (e) {
      throw Exception('Sonuç getirilemedi: $e');
    }
  }

  /// Deneme sonucunu sil
  Future<void> deleteExamResult(String resultId) async {
    try {
      await _firestore.collection(_collectionName).doc(resultId).delete();
    } catch (e) {
      throw Exception('Sonuç silinemedi: $e');
    }
  }

  /// Kullanıcının toplam deneme sayısını getir
  Future<int> getUserExamCount(String userId) async {
    try {
      final snapshot = await _firestore
          .collection(_collectionName)
          .where('userId', isEqualTo: userId)
          .get();
      return snapshot.docs.length;
    } catch (e) {
      throw Exception('Deneme sayısı alınamadı: $e');
    }
  }

  /// Son N deneme sonucunu getir
  Future<List<ExamResult>> getRecentExamResults({
    required String userId,
    int limit = 10,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(_collectionName)
          .where('userId', isEqualTo: userId)
          .orderBy('createdAt', descending: true)
          .limit(limit)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return ExamResult.fromJson(data);
      }).toList();
    } catch (e) {
      throw Exception('Son denemeler alınamadı: $e');
    }
  }

  /// Ortalama TYT netini hesapla
  Future<double> getAverageTytNet(String userId) async {
    try {
      final results = await getRecentExamResults(userId: userId, limit: 100);
      if (results.isEmpty) return 0;

      double total = 0;
      for (var result in results) {
        total += result.totalNetTyt;
      }
      return total / results.length;
    } catch (e) {
      return 0;
    }
  }

  /// Ortalama AYT netini hesapla
  Future<double> getAverageAytNet(String userId) async {
    try {
      final results = await getRecentExamResults(userId: userId, limit: 100);
      if (results.isEmpty) return 0;

      // Sadece AYT içeren sonuçları filtrele
      final aytResults = results.where((r) => r.totalNetAyt > 0).toList();
      if (aytResults.isEmpty) return 0;

      double total = 0;
      for (var result in aytResults) {
        total += result.totalNetAyt;
      }
      return total / aytResults.length;
    } catch (e) {
      return 0;
    }
  }

  /// En yüksek TYT puanını getir
  Future<double> getHighestTytScore(String userId) async {
    try {
      final results = await getRecentExamResults(userId: userId, limit: 100);
      if (results.isEmpty) return 0;

      double highest = 0;
      for (var result in results) {
        if (result.hamPuanTyt != null && result.hamPuanTyt! > highest) {
          highest = result.hamPuanTyt!;
        }
      }
      return highest;
    } catch (e) {
      return 0;
    }
  }

  /// Deneme sonuçlarını tarih aralığına göre getir
  Future<List<ExamResult>> getExamResultsByDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final snapshot = await _firestore
          .collection(_collectionName)
          .where('userId', isEqualTo: userId)
          .where('examDate',
              isGreaterThanOrEqualTo: startDate.toIso8601String())
          .where('examDate', isLessThanOrEqualTo: endDate.toIso8601String())
          .orderBy('examDate', descending: false)
          .get();

      return snapshot.docs.map((doc) {
        final data = doc.data();
        data['id'] = doc.id;
        return ExamResult.fromJson(data);
      }).toList();
    } catch (e) {
      throw Exception('Tarih aralığına göre sonuçlar alınamadı: $e');
    }
  }
}
