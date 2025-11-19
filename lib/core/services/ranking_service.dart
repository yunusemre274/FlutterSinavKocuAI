// Simüle edilmiş YKS sıralama tahmini servisi
class RankingService {
  // Farklı yıllara ait simüle edilmiş sıralama bantları
  // Format: Puan aralığı -> Sıralama aralığı
  static const Map<String, List<RankingBand>> _rankingData = {
    '2025': [
      RankingBand(minScore: 550, maxScore: 600, minRank: 1, maxRank: 520),
      RankingBand(minScore: 500, maxScore: 549.99, minRank: 521, maxRank: 2100),
      RankingBand(minScore: 450, maxScore: 499.99, minRank: 2101, maxRank: 5300),
      RankingBand(minScore: 400, maxScore: 449.99, minRank: 5301, maxRank: 15800),
      RankingBand(minScore: 350, maxScore: 399.99, minRank: 15801, maxRank: 42000),
      RankingBand(minScore: 300, maxScore: 349.99, minRank: 42001, maxRank: 102000),
      RankingBand(minScore: 250, maxScore: 299.99, minRank: 102001, maxRank: 255000),
      RankingBand(minScore: 200, maxScore: 249.99, minRank: 255001, maxRank: 510000),
      RankingBand(minScore: 150, maxScore: 199.99, minRank: 510001, maxRank: 1020000),
      RankingBand(minScore: 0, maxScore: 149.99, minRank: 1020001, maxRank: 2050000),
    ],
    '2024': [
      RankingBand(minScore: 550, maxScore: 600, minRank: 1, maxRank: 510),
      RankingBand(minScore: 500, maxScore: 549.99, minRank: 511, maxRank: 2050),
      RankingBand(minScore: 450, maxScore: 499.99, minRank: 2051, maxRank: 5100),
      RankingBand(minScore: 400, maxScore: 449.99, minRank: 5101, maxRank: 15200),
      RankingBand(minScore: 350, maxScore: 399.99, minRank: 15201, maxRank: 41000),
      RankingBand(minScore: 300, maxScore: 349.99, minRank: 41001, maxRank: 101000),
      RankingBand(minScore: 250, maxScore: 299.99, minRank: 101001, maxRank: 252000),
      RankingBand(minScore: 200, maxScore: 249.99, minRank: 252001, maxRank: 505000),
      RankingBand(minScore: 150, maxScore: 199.99, minRank: 505001, maxRank: 1010000),
      RankingBand(minScore: 0, maxScore: 149.99, minRank: 1010001, maxRank: 2020000),
    ],
    '2023': [
      RankingBand(minScore: 550, maxScore: 600, minRank: 1, maxRank: 500),
      RankingBand(minScore: 500, maxScore: 549.99, minRank: 501, maxRank: 2000),
      RankingBand(minScore: 450, maxScore: 499.99, minRank: 2001, maxRank: 5000),
      RankingBand(minScore: 400, maxScore: 449.99, minRank: 5001, maxRank: 15000),
      RankingBand(minScore: 350, maxScore: 399.99, minRank: 15001, maxRank: 40000),
      RankingBand(minScore: 300, maxScore: 349.99, minRank: 40001, maxRank: 100000),
      RankingBand(minScore: 250, maxScore: 299.99, minRank: 100001, maxRank: 250000),
      RankingBand(minScore: 200, maxScore: 249.99, minRank: 250001, maxRank: 500000),
      RankingBand(minScore: 150, maxScore: 199.99, minRank: 500001, maxRank: 1000000),
      RankingBand(minScore: 0, maxScore: 149.99, minRank: 1000001, maxRank: 2000000),
    ],
    '2022': [
      RankingBand(minScore: 550, maxScore: 600, minRank: 1, maxRank: 450),
      RankingBand(minScore: 500, maxScore: 549.99, minRank: 451, maxRank: 1800),
      RankingBand(minScore: 450, maxScore: 499.99, minRank: 1801, maxRank: 4800),
      RankingBand(minScore: 400, maxScore: 449.99, minRank: 4801, maxRank: 14000),
      RankingBand(minScore: 350, maxScore: 399.99, minRank: 14001, maxRank: 38000),
      RankingBand(minScore: 300, maxScore: 349.99, minRank: 38001, maxRank: 95000),
      RankingBand(minScore: 250, maxScore: 299.99, minRank: 95001, maxRank: 240000),
      RankingBand(minScore: 200, maxScore: 249.99, minRank: 240001, maxRank: 480000),
      RankingBand(minScore: 150, maxScore: 199.99, minRank: 480001, maxRank: 950000),
      RankingBand(minScore: 0, maxScore: 149.99, minRank: 950001, maxRank: 1900000),
    ],
    '2021': [
      RankingBand(minScore: 550, maxScore: 600, minRank: 1, maxRank: 480),
      RankingBand(minScore: 500, maxScore: 549.99, minRank: 481, maxRank: 1900),
      RankingBand(minScore: 450, maxScore: 499.99, minRank: 1901, maxRank: 5200),
      RankingBand(minScore: 400, maxScore: 449.99, minRank: 5201, maxRank: 15500),
      RankingBand(minScore: 350, maxScore: 399.99, minRank: 15501, maxRank: 42000),
      RankingBand(minScore: 300, maxScore: 349.99, minRank: 42001, maxRank: 105000),
      RankingBand(minScore: 250, maxScore: 299.99, minRank: 105001, maxRank: 260000),
      RankingBand(minScore: 200, maxScore: 249.99, minRank: 260001, maxRank: 520000),
      RankingBand(minScore: 150, maxScore: 199.99, minRank: 520001, maxRank: 1050000),
      RankingBand(minScore: 0, maxScore: 149.99, minRank: 1050001, maxRank: 2100000),
    ],
    '2020': [
      RankingBand(minScore: 550, maxScore: 600, minRank: 1, maxRank: 470),
      RankingBand(minScore: 500, maxScore: 549.99, minRank: 471, maxRank: 1850),
      RankingBand(minScore: 450, maxScore: 499.99, minRank: 1851, maxRank: 5000),
      RankingBand(minScore: 400, maxScore: 449.99, minRank: 5001, maxRank: 14800),
      RankingBand(minScore: 350, maxScore: 399.99, minRank: 14801, maxRank: 39000),
      RankingBand(minScore: 300, maxScore: 349.99, minRank: 39001, maxRank: 98000),
      RankingBand(minScore: 250, maxScore: 299.99, minRank: 98001, maxRank: 245000),
      RankingBand(minScore: 200, maxScore: 249.99, minRank: 245001, maxRank: 490000),
      RankingBand(minScore: 150, maxScore: 199.99, minRank: 490001, maxRank: 980000),
      RankingBand(minScore: 0, maxScore: 149.99, minRank: 980001, maxRank: 1960000),
    ],
  };

  /// YKS puanı ve OBP'ye göre sıralama tahmini yap
  /// [yksScore]: YKS Puanı (0-600 arası)
  /// [obp]: Ortaöğretim Başarı Puanı (0-100 arası)
  /// Returns: Yıllara göre tahmin edilen sıralama Map'i
  static Map<String, RankingEstimate> estimateRanking({
    required double yksScore,
    required double obp,
  }) {
    final Map<String, RankingEstimate> estimates = {};

    // OBP'den gelen bonus (OBP * 0.12 formülü kullanılır)
    final obpBonus = obp * 0.12;
    final totalScore = yksScore + obpBonus;

    // Her yıl için tahmin yap
    _rankingData.forEach((year, bands) {
      final estimate = _estimateForYear(totalScore, bands, year);
      estimates[year] = estimate;
    });

    return estimates;
  }

  static RankingEstimate _estimateForYear(
    double totalScore,
    List<RankingBand> bands,
    String year,
  ) {
    // İlgili puanın hangi banda düştüğünü bul
    for (var band in bands) {
      if (totalScore >= band.minScore && totalScore <= band.maxScore) {
        // Bant içinde lineer interpolasyon yap
        final scoreRange = band.maxScore - band.minScore;
        final rankRange = band.maxRank - band.minRank;
        final scorePosition = totalScore - band.minScore;
        final rankPosition = (scorePosition / scoreRange) * rankRange;
        final estimatedRank = (band.minRank + rankPosition).round();

        return RankingEstimate(
          year: year,
          estimatedRank: estimatedRank,
          minPossibleRank: band.minRank,
          maxPossibleRank: band.maxRank,
          totalScore: totalScore,
        );
      }
    }

    // Eğer hiçbir banda uymuyorsa, en düşük veya en yüksek bandı döndür
    if (totalScore > bands.first.maxScore) {
      return RankingEstimate(
        year: year,
        estimatedRank: bands.first.minRank,
        minPossibleRank: bands.first.minRank,
        maxPossibleRank: bands.first.maxRank,
        totalScore: totalScore,
      );
    } else {
      return RankingEstimate(
        year: year,
        estimatedRank: bands.last.maxRank,
        minPossibleRank: bands.last.minRank,
        maxPossibleRank: bands.last.maxRank,
        totalScore: totalScore,
      );
    }
  }
}

// Sıralama bandı modeli
class RankingBand {
  final double minScore;
  final double maxScore;
  final int minRank;
  final int maxRank;

  const RankingBand({
    required this.minScore,
    required this.maxScore,
    required this.minRank,
    required this.maxRank,
  });
}

// Sıralama tahmini sonucu
class RankingEstimate {
  final String year;
  final int estimatedRank;
  final int minPossibleRank;
  final int maxPossibleRank;
  final double totalScore;

  RankingEstimate({
    required this.year,
    required this.estimatedRank,
    required this.minPossibleRank,
    required this.maxPossibleRank,
    required this.totalScore,
  });

  String get formattedRank {
    return estimatedRank.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
  }

  String get rankRange {
    final min = minPossibleRank.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    final max = maxPossibleRank.toString().replaceAllMapped(
          RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
          (Match m) => '${m[1]}.',
        );
    return '$min - $max';
  }
}
