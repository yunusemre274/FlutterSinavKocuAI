/// ÖSYM YKS Kılavuzu Simülasyonu
/// 2025 güncel verilerine göre sınav tipleri ve ders yapıları
class ExamMetadata {
  final String examType; // 'TYT', 'AYT', 'MSÜ', 'YDT'
  final List<SubjectInfo> subjects;

  ExamMetadata({
    required this.examType,
    required this.subjects,
  });

  /// ÖSYM 2025 Kılavuzu - Tüm Sınav Tipleri
  static ExamMetadata getMetadata(String examType) {
    switch (examType) {
      case 'TYT':
        return ExamMetadata(
          examType: 'TYT',
          subjects: [
            SubjectInfo(name: 'Türkçe', maxQuestions: 40, coefficient: 3),
            SubjectInfo(name: 'Matematik', maxQuestions: 40, coefficient: 3),
            SubjectInfo(
                name: 'Sosyal Bilimler', maxQuestions: 20, coefficient: 1.5),
            SubjectInfo(
                name: 'Fen Bilimleri', maxQuestions: 20, coefficient: 1.5),
          ],
        );
      case 'AYT':
        return ExamMetadata(
          examType: 'AYT',
          subjects: [
            SubjectInfo(name: 'Matematik', maxQuestions: 40, coefficient: 3),
            SubjectInfo(name: 'Fizik', maxQuestions: 14, coefficient: 2),
            SubjectInfo(name: 'Kimya', maxQuestions: 13, coefficient: 2),
            SubjectInfo(name: 'Biyoloji', maxQuestions: 13, coefficient: 2),
            SubjectInfo(name: 'Edebiyat', maxQuestions: 24, coefficient: 2),
            SubjectInfo(name: 'Tarih-1', maxQuestions: 10, coefficient: 1.5),
            SubjectInfo(name: 'Coğrafya-1', maxQuestions: 6, coefficient: 1.5),
            SubjectInfo(name: 'Tarih-2', maxQuestions: 11, coefficient: 1.5),
            SubjectInfo(name: 'Coğrafya-2', maxQuestions: 11, coefficient: 1.5),
            SubjectInfo(name: 'Felsefe', maxQuestions: 12, coefficient: 1.5),
            SubjectInfo(name: 'Din Kültürü', maxQuestions: 6, coefficient: 1),
          ],
        );
      case 'MSÜ':
        return ExamMetadata(
          examType: 'MSÜ',
          subjects: [
            SubjectInfo(name: 'Türkçe', maxQuestions: 30, coefficient: 3),
            SubjectInfo(name: 'Matematik', maxQuestions: 30, coefficient: 4),
            SubjectInfo(
                name: 'Fen Bilimleri', maxQuestions: 30, coefficient: 2),
            SubjectInfo(
                name: 'Sosyal Bilimler', maxQuestions: 30, coefficient: 2),
          ],
        );
      case 'YDT':
        return ExamMetadata(
          examType: 'YDT',
          subjects: [
            SubjectInfo(name: 'İngilizce', maxQuestions: 80, coefficient: 5),
          ],
        );
      default:
        return ExamMetadata(examType: 'TYT', subjects: []);
    }
  }

  /// Alan Bazlı Puan Türleri (SAY, SÖZ, EA, DİL)
  static Map<String, List<String>> getFieldSubjects(String field) {
    switch (field) {
      case 'SAY':
        return {
          'TYT': ['Türkçe', 'Matematik', 'Sosyal Bilimler', 'Fen Bilimleri'],
          'AYT': ['Matematik', 'Fizik', 'Kimya', 'Biyoloji'],
        };
      case 'SÖZ':
        return {
          'TYT': ['Türkçe', 'Matematik', 'Sosyal Bilimler', 'Fen Bilimleri'],
          'AYT': [
            'Edebiyat',
            'Tarih-1',
            'Coğrafya-1',
            'Tarih-2',
            'Coğrafya-2',
            'Felsefe',
            'Din Kültürü'
          ],
        };
      case 'EA':
        return {
          'TYT': ['Türkçe', 'Matematik', 'Sosyal Bilimler', 'Fen Bilimleri'],
          'AYT': [
            'Matematik',
            'Edebiyat',
            'Tarih-1',
            'Coğrafya-1',
            'Tarih-2',
            'Coğrafya-2',
            'Felsefe'
          ],
        };
      case 'DİL':
        return {
          'TYT': ['Türkçe', 'Matematik', 'Sosyal Bilimler', 'Fen Bilimleri'],
          'YDT': ['İngilizce'],
        };
      default:
        return {};
    }
  }
}

class SubjectInfo {
  final String name;
  final int maxQuestions;
  final double coefficient; // YKS puan hesaplama katsayısı

  SubjectInfo({
    required this.name,
    required this.maxQuestions,
    required this.coefficient,
  });

  /// Net hesaplama: Doğru - (Yanlış / 4)
  double calculateNet(int correct, int incorrect) {
    return (correct - (incorrect / 4)).clamp(0.0, maxQuestions.toDouble());
  }

  /// Ders bazında puan: Net * Katsayı
  double calculateScore(int correct, int incorrect) {
    return calculateNet(correct, incorrect) * coefficient;
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'maxQuestions': maxQuestions,
      'coefficient': coefficient,
    };
  }
}

/// Gelişmiş Hesaplama Sonuç Modeli - ÖSYM 2025 Uyumlu
class ExamResult {
  final String id; // Firestore document ID
  final String examType; // 'TYT', 'AYT', 'TYT+AYT'
  final String denemeAdi; // Kullanıcının verdiği deneme adı
  final DateTime examDate; // Deneme tarihi
  final int obpGirisDegeri; // OBP (0-500)

  // TYT Puanları
  final double? hamPuanTyt; // Ham puan (standart puan)
  final double? yerlestirmePuanTyt; // Ham puan + (OBP * 0.12)
  final String? hamSiralamasiTyt; // Tahmini ham sıralama
  final String? yerlestirmeSiralamasiTyt; // Tahmini yerleştirme sıralaması

  // AYT Puanları
  final double? hamPuanAyt;
  final double? yerlestirmePuanAyt;
  final String? hamSiralamasiAyt;
  final String? yerlestirmeSiralamasiAyt;

  // Puan Türleri (SAY, EA, SÖZ)
  final double? hamPuanSAY;
  final double? yerlestirmePuanSAY;
  final double? hamPuanEA;
  final double? yerlestirmePuanEA;
  final double? hamPuanSOZ;
  final double? yerlestirmePuanSOZ;

  // Net Bilgileri
  final Map<String, SubjectResult> subjectResults; // Ders bazında detaylar
  final double totalNetTyt; // TYT toplam net
  final double totalNetAyt; // AYT toplam net
  final double totalNet; // Genel toplam net

  final DateTime createdAt; // Kayıt zamanı

  ExamResult({
    required this.id,
    required this.examType,
    required this.denemeAdi,
    required this.examDate,
    required this.obpGirisDegeri,
    this.hamPuanTyt,
    this.yerlestirmePuanTyt,
    this.hamSiralamasiTyt,
    this.yerlestirmeSiralamasiTyt,
    this.hamPuanAyt,
    this.yerlestirmePuanAyt,
    this.hamSiralamasiAyt,
    this.yerlestirmeSiralamasiAyt,
    this.hamPuanSAY,
    this.yerlestirmePuanSAY,
    this.hamPuanEA,
    this.yerlestirmePuanEA,
    this.hamPuanSOZ,
    this.yerlestirmePuanSOZ,
    required this.subjectResults,
    required this.totalNetTyt,
    required this.totalNetAyt,
    required this.totalNet,
    required this.createdAt,
  });

  /// ÖSYM Standart Puan Hesaplama Formülü
  /// Z = (X - μ) / σ
  /// ÖSYM Standart Puan Hesaplama: SP = 50 + 10 * ((Ham - Ortalama) / Std Sapma)
  static double _calculateStandardScore({
    required double rawScore,
    required double mean,
    required double stdDev,
  }) {
    if (stdDev == 0) return 50;
    final z = (rawScore - mean) / stdDev;
    return 50 + (10 * z);
  }

  factory ExamResult.calculate({
    required String denemeAdi,
    required DateTime examDate,
    required int obpGirisDegeri,
    required Map<String, Map<String, int>> tytAnswers,
    Map<String, Map<String, int>>? aytAnswers,
  }) {
    // TYT Hesaplama
    final tytMetadata = ExamMetadata.getMetadata('TYT');
    final Map<String, SubjectResult> allResults = {};
    double totalNetTyt = 0;

    for (var subject in tytMetadata.subjects) {
      final answer = tytAnswers[subject.name];
      if (answer != null) {
        final correct = answer['correct'] ?? 0;
        final incorrect = answer['incorrect'] ?? 0;
        final net = subject.calculateNet(correct, incorrect);
        final score = subject.calculateScore(correct, incorrect);

        allResults[subject.name] = SubjectResult(
          subjectName: subject.name,
          examType: 'TYT',
          correct: correct,
          incorrect: incorrect,
          empty: subject.maxQuestions - correct - incorrect,
          net: net,
          score: score,
        );

        totalNetTyt += net;
      }
    }

    // TYT Ham Puan Hesaplama: (Total Net / 120) * 100
    final tytHamPuan = (totalNetTyt / 120) * 100;

    // TYT Standart Puan (Ortalama: 40, Std Sapma: 15 - simüle edilmiş değerler)
    final hamPuanTyt = _calculateStandardScore(
      rawScore: tytHamPuan,
      mean: 40.0, // Gerçek sınavlarda her yıl değişir
      stdDev: 15.0, // Gerçek sınavlarda her yıl değişir
    );

    // TYT'yi 500 tabanına çevir: SP * 5
    final tytStandartPuan500 = hamPuanTyt * 5;

    // Yerleştirme Puanı: TYT (500 tabanlı) + OBP * 0.12
    final yerlestirmePuanTyt = tytStandartPuan500 + (obpGirisDegeri * 0.12);

    // AYT Hesaplama (opsiyonel)
    double totalNetAyt = 0;
    double? hamPuanAyt;
    double? yerlestirmePuanAyt;
    String? hamSiralamasiAyt;
    String? yerlestirmeSiralamasiAyt;

    if (aytAnswers != null && aytAnswers.isNotEmpty) {
      final aytMetadata = ExamMetadata.getMetadata('AYT');
      for (var subject in aytMetadata.subjects) {
        final answer = aytAnswers[subject.name];
        if (answer != null) {
          final correct = answer['correct'] ?? 0;
          final incorrect = answer['incorrect'] ?? 0;
          final net = subject.calculateNet(correct, incorrect);
          final score = subject.calculateScore(correct, incorrect);

          allResults[subject.name] = SubjectResult(
            subjectName: subject.name,
            examType: 'AYT',
            correct: correct,
            incorrect: incorrect,
            empty: subject.maxQuestions - correct - incorrect,
            net: net,
            score: score,
          );

          totalNetAyt += net;
        }
      }

      // AYT Ham Puan: (Total Net / 140) * 100
      final aytHamPuan = (totalNetAyt / 140) * 100;

      // AYT Standart Puan
      hamPuanAyt = _calculateStandardScore(
        rawScore: aytHamPuan,
        mean: 35.0, // Mock - gerçekte her yıl değişir
        stdDev: 12.0, // Mock - gerçekte her yıl değişir
      );

      // AYT'yi 500 tabanına çevir
      final aytStandartPuan500 = hamPuanAyt * 5;

      // Genel AYT yerleştirme (tüm dersler)
      yerlestirmePuanAyt = (tytStandartPuan500 * 0.4) +
          (aytStandartPuan500 * 0.6) +
          (obpGirisDegeri * 0.12);

      hamSiralamasiAyt = _estimateRanking('AYT', aytStandartPuan500);
      yerlestirmeSiralamasiAyt = _estimateRanking('AYT', yerlestirmePuanAyt);
    }

    String examType =
        aytAnswers != null && aytAnswers.isNotEmpty ? 'TYT+AYT' : 'TYT';

    // Puan Türleri Hesaplama (SAY, EA, SÖZ)
    double? hamPuanSAY;
    double? yerlestirmePuanSAY;
    double? hamPuanEA;
    double? yerlestirmePuanEA;
    double? hamPuanSOZ;
    double? yerlestirmePuanSOZ;

    if (aytAnswers != null && aytAnswers.isNotEmpty && hamPuanAyt != null) {
      final obpContribution = obpGirisDegeri * 0.12;

      // SAY: Sayısal (Mat, Fiz, Kim, Bio)
      final saySubjects = ['Matematik', 'Fizik', 'Kimya', 'Biyoloji'];
      double sayNetAyt = 0;
      for (var subject in saySubjects) {
        if (allResults.containsKey(subject)) {
          sayNetAyt += allResults[subject]!.net;
        }
      }
      final sayHamPuanAyt =
          (sayNetAyt / 80) * 100; // SAY dersleri toplamı 80 soru
      final sayStandartAyt = _calculateStandardScore(
        rawScore: sayHamPuanAyt,
        mean: 35.0,
        stdDev: 12.0,
      );
      hamPuanSAY = (tytStandartPuan500 * 0.4) + (sayStandartAyt * 5 * 0.6);
      yerlestirmePuanSAY = hamPuanSAY + obpContribution;

      // EA: Eşit Ağırlık (Mat, Edebiyat, Tarih-1, Coğrafya-1, Tarih-2, Coğrafya-2, Felsefe)
      final eaSubjects = [
        'Matematik',
        'Edebiyat',
        'Tarih-1',
        'Coğrafya-1',
        'Tarih-2',
        'Coğrafya-2',
        'Felsefe'
      ];
      double eaNetAyt = 0;
      for (var subject in eaSubjects) {
        if (allResults.containsKey(subject)) {
          eaNetAyt += allResults[subject]!.net;
        }
      }
      final eaHamPuanAyt =
          (eaNetAyt / 113) * 100; // EA dersleri toplamı 113 soru
      final eaStandartAyt = _calculateStandardScore(
        rawScore: eaHamPuanAyt,
        mean: 35.0,
        stdDev: 12.0,
      );
      hamPuanEA = (tytStandartPuan500 * 0.4) + (eaStandartAyt * 5 * 0.6);
      yerlestirmePuanEA = hamPuanEA + obpContribution;

      // SÖZ: Sözel (Edebiyat, Tarih-1, Coğrafya-1, Tarih-2, Coğrafya-2, Felsefe, Din Kültürü)
      final sozSubjects = [
        'Edebiyat',
        'Tarih-1',
        'Coğrafya-1',
        'Tarih-2',
        'Coğrafya-2',
        'Felsefe',
        'Din Kültürü'
      ];
      double sozNetAyt = 0;
      for (var subject in sozSubjects) {
        if (allResults.containsKey(subject)) {
          sozNetAyt += allResults[subject]!.net;
        }
      }
      final sozHamPuanAyt =
          (sozNetAyt / 80) * 100; // SÖZ dersleri toplamı 80 soru
      final sozStandartAyt = _calculateStandardScore(
        rawScore: sozHamPuanAyt,
        mean: 35.0,
        stdDev: 12.0,
      );
      hamPuanSOZ = (tytStandartPuan500 * 0.4) + (sozStandartAyt * 5 * 0.6);
      yerlestirmePuanSOZ = hamPuanSOZ + obpContribution;
    }

    return ExamResult(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      examType: examType,
      denemeAdi: denemeAdi,
      examDate: examDate,
      obpGirisDegeri: obpGirisDegeri,
      hamPuanTyt: tytStandartPuan500,
      yerlestirmePuanTyt: yerlestirmePuanTyt,
      hamSiralamasiTyt: _estimateRanking('TYT', tytStandartPuan500),
      yerlestirmeSiralamasiTyt: _estimateRanking('TYT', yerlestirmePuanTyt),
      hamPuanAyt: hamPuanAyt,
      yerlestirmePuanAyt: yerlestirmePuanAyt,
      hamSiralamasiAyt: hamSiralamasiAyt,
      yerlestirmeSiralamasiAyt: yerlestirmeSiralamasiAyt,
      hamPuanSAY: hamPuanSAY,
      yerlestirmePuanSAY: yerlestirmePuanSAY,
      hamPuanEA: hamPuanEA,
      yerlestirmePuanEA: yerlestirmePuanEA,
      hamPuanSOZ: hamPuanSOZ,
      yerlestirmePuanSOZ: yerlestirmePuanSOZ,
      subjectResults: allResults,
      totalNetTyt: totalNetTyt,
      totalNetAyt: totalNetAyt,
      totalNet: totalNetTyt + totalNetAyt,
      createdAt: DateTime.now(),
    );
  }

  /// Sıralama Tahmini (500 puan tabanında)
  static String _estimateRanking(String examType, double score) {
    // Yaklaşık sıralama - gerçek ÖSYM verilerine göre değişir
    if (score >= 480) return '1 - 5.000';
    if (score >= 450) return '5.000 - 20.000';
    if (score >= 420) return '20.000 - 50.000';
    if (score >= 390) return '50.000 - 100.000';
    if (score >= 360) return '100.000 - 200.000';
    if (score >= 330) return '200.000 - 400.000';
    if (score >= 300) return '400.000 - 700.000';
    if (score >= 250) return '700.000 - 1.200.000';
    if (score >= 200) return '1.200.000 - 1.800.000';
    if (score >= 150) return '1.800.000 - 2.500.000';
    return '2.500.000+'; // TYT barajının altı
  }

  /// Firestore'a kaydetmek için JSON dönüşümü
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'examType': examType,
      'denemeAdi': denemeAdi,
      'examDate': examDate.toIso8601String(),
      'obpGirisDegeri': obpGirisDegeri,
      'hamPuanTyt': hamPuanTyt,
      'yerlestirmePuanTyt': yerlestirmePuanTyt,
      'hamSiralamasiTyt': hamSiralamasiTyt,
      'yerlestirmeSiralamasiTyt': yerlestirmeSiralamasiTyt,
      'hamPuanAyt': hamPuanAyt,
      'yerlestirmePuanAyt': yerlestirmePuanAyt,
      'hamSiralamasiAyt': hamSiralamasiAyt,
      'yerlestirmeSiralamasiAyt': yerlestirmeSiralamasiAyt,
      'hamPuanSAY': hamPuanSAY,
      'yerlestirmePuanSAY': yerlestirmePuanSAY,
      'hamPuanEA': hamPuanEA,
      'yerlestirmePuanEA': yerlestirmePuanEA,
      'hamPuanSOZ': hamPuanSOZ,
      'yerlestirmePuanSOZ': yerlestirmePuanSOZ,
      'subjectResults':
          subjectResults.map((key, value) => MapEntry(key, value.toJson())),
      'totalNetTyt': totalNetTyt,
      'totalNetAyt': totalNetAyt,
      'totalNet': totalNet,
      'createdAt': createdAt.toIso8601String(),
    };
  }

  factory ExamResult.fromJson(Map<String, dynamic> json) {
    return ExamResult(
      id: json['id'],
      examType: json['examType'],
      denemeAdi: json['denemeAdi'],
      examDate: DateTime.parse(json['examDate']),
      obpGirisDegeri: json['obpGirisDegeri'],
      hamPuanTyt: json['hamPuanTyt']?.toDouble(),
      yerlestirmePuanTyt: json['yerlestirmePuanTyt']?.toDouble(),
      hamSiralamasiTyt: json['hamSiralamasiTyt'],
      yerlestirmeSiralamasiTyt: json['yerlestirmeSiralamasiTyt'],
      hamPuanAyt: json['hamPuanAyt']?.toDouble(),
      yerlestirmePuanAyt: json['yerlestirmePuanAyt']?.toDouble(),
      hamSiralamasiAyt: json['hamSiralamasiAyt'],
      yerlestirmeSiralamasiAyt: json['yerlestirmeSiralamasiAyt'],
      hamPuanSAY: json['hamPuanSAY']?.toDouble(),
      yerlestirmePuanSAY: json['yerlestirmePuanSAY']?.toDouble(),
      hamPuanEA: json['hamPuanEA']?.toDouble(),
      yerlestirmePuanEA: json['yerlestirmePuanEA']?.toDouble(),
      hamPuanSOZ: json['hamPuanSOZ']?.toDouble(),
      yerlestirmePuanSOZ: json['yerlestirmePuanSOZ']?.toDouble(),
      subjectResults: (json['subjectResults'] as Map<String, dynamic>).map(
        (key, value) => MapEntry(key, SubjectResult.fromJson(value)),
      ),
      totalNetTyt: json['totalNetTyt']?.toDouble() ?? 0,
      totalNetAyt: json['totalNetAyt']?.toDouble() ?? 0,
      totalNet: json['totalNet']?.toDouble() ?? 0,
      createdAt: DateTime.parse(json['createdAt']),
    );
  }
}

class SubjectResult {
  final String subjectName;
  final String examType; // 'TYT' veya 'AYT'
  final int correct;
  final int incorrect;
  final int empty;
  final double net;
  final double score;

  SubjectResult({
    required this.subjectName,
    required this.examType,
    required this.correct,
    required this.incorrect,
    required this.empty,
    required this.net,
    required this.score,
  });

  Map<String, dynamic> toJson() {
    return {
      'subjectName': subjectName,
      'examType': examType,
      'correct': correct,
      'incorrect': incorrect,
      'empty': empty,
      'net': net,
      'score': score,
    };
  }

  factory SubjectResult.fromJson(Map<String, dynamic> json) {
    return SubjectResult(
      subjectName: json['subjectName'],
      examType: json['examType'],
      correct: json['correct'],
      incorrect: json['incorrect'],
      empty: json['empty'],
      net: json['net']?.toDouble() ?? 0,
      score: json['score']?.toDouble() ?? 0,
    );
  }
}
