import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/exam_metadata_model.dart';

/// Local Storage Service for Exam Results
class LocalStorageService {
  static const String _examResultsKey = 'exam_results';

  /// Save exam result to local storage
  Future<String> saveExamResult({
    required ExamResult result,
    required String userId,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();

      // Get existing results
      final List<Map<String, dynamic>> results = await _getResultsList();

      // Create new result with metadata
      final resultData = result.toJson();
      resultData['userId'] = userId;
      resultData['id'] = DateTime.now().millisecondsSinceEpoch.toString();
      resultData['createdAt'] = DateTime.now().toIso8601String();

      // Add to results list
      results.insert(0, resultData); // Add at beginning for most recent first

      // Save back to storage
      final jsonString = jsonEncode(results);
      await prefs.setString(_examResultsKey, jsonString);

      return resultData['id'] as String;
    } catch (e) {
      throw Exception('Sonuç kaydedilemedi: $e');
    }
  }

  /// Get all exam results for a user
  Future<List<ExamResult>> getUserExamResults(String userId) async {
    try {
      final results = await _getResultsList();

      // Filter by userId and convert to ExamResult objects
      return results
          .where((r) => r['userId'] == userId)
          .map((r) {
            try {
              return ExamResult.fromJson(r);
            } catch (e) {
              // Skip invalid results
              return null;
            }
          })
          .whereType<ExamResult>()
          .toList();
    } catch (e) {
      return [];
    }
  }

  /// Get a specific exam result by ID
  Future<ExamResult?> getExamResult(String resultId) async {
    try {
      final results = await _getResultsList();
      final resultData = results.firstWhere(
        (r) => r['id'] == resultId,
        orElse: () => {},
      );

      if (resultData.isEmpty) return null;
      return ExamResult.fromJson(resultData);
    } catch (e) {
      return null;
    }
  }

  /// Update an existing exam result
  Future<void> updateExamResult({
    required String resultId,
    required ExamResult result,
  }) async {
    try {
      final results = await _getResultsList();
      final index = results.indexWhere((r) => r['id'] == resultId);

      if (index != -1) {
        final resultData = result.toJson();
        resultData['id'] = resultId;
        resultData['updatedAt'] = DateTime.now().toIso8601String();
        results[index] = resultData;

        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_examResultsKey, jsonEncode(results));
      }
    } catch (e) {
      throw Exception('Sonuç güncellenemedi: $e');
    }
  }

  /// Delete an exam result
  Future<void> deleteExamResult(String resultId) async {
    try {
      final results = await _getResultsList();
      results.removeWhere((r) => r['id'] == resultId);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_examResultsKey, jsonEncode(results));
    } catch (e) {
      throw Exception('Sonuç silinemedi: $e');
    }
  }

  /// Get exam results within a date range
  Future<List<ExamResult>> getExamResultsByDateRange({
    required String userId,
    required DateTime startDate,
    required DateTime endDate,
  }) async {
    try {
      final allResults = await getUserExamResults(userId);

      return allResults.where((result) {
        final examDate = result.examDate;
        return examDate.isAfter(startDate) && examDate.isBefore(endDate);
      }).toList();
    } catch (e) {
      return [];
    }
  }

  /// Get results list from storage
  Future<List<Map<String, dynamic>>> _getResultsList() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final jsonString = prefs.getString(_examResultsKey);

      if (jsonString == null || jsonString.isEmpty) {
        return [];
      }

      final List<dynamic> decoded = jsonDecode(jsonString);
      return decoded.cast<Map<String, dynamic>>();
    } catch (e) {
      return [];
    }
  }

  /// Clear all exam results (for testing/reset)
  Future<void> clearAllResults() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_examResultsKey);
  }

  /// Get statistics for a user
  Future<Map<String, dynamic>> getUserStatistics(String userId) async {
    try {
      final results = await getUserExamResults(userId);

      if (results.isEmpty) {
        return {
          'totalExams': 0,
          'averageTYT': 0.0,
          'averageAYT': 0.0,
          'bestTYT': 0.0,
          'bestAYT': 0.0,
        };
      }

      double totalTYT = 0;
      double totalAYT = 0;
      double bestTYT = 0;
      double bestAYT = 0;
      int aytCount = 0;

      for (var result in results) {
        final tyt = result.yerlestirmePuanTyt ?? 0;
        totalTYT += tyt;
        if (tyt > bestTYT) bestTYT = tyt;

        if (result.yerlestirmePuanAyt != null) {
          final ayt = result.yerlestirmePuanAyt!;
          totalAYT += ayt;
          aytCount++;
          if (ayt > bestAYT) bestAYT = ayt;
        }
      }

      return {
        'totalExams': results.length,
        'averageTYT': totalTYT / results.length,
        'averageAYT': aytCount > 0 ? totalAYT / aytCount : 0.0,
        'bestTYT': bestTYT,
        'bestAYT': bestAYT,
      };
    } catch (e) {
      return {
        'totalExams': 0,
        'averageTYT': 0.0,
        'averageAYT': 0.0,
        'bestTYT': 0.0,
        'bestAYT': 0.0,
      };
    }
  }
}
