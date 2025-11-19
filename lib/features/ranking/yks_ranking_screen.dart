import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/services/ranking_service.dart';

class YksRankingScreen extends StatefulWidget {
  const YksRankingScreen({super.key});

  @override
  State<YksRankingScreen> createState() => _YksRankingScreenState();
}

class _YksRankingScreenState extends State<YksRankingScreen> {
  final _formKey = GlobalKey<FormState>();
  final _yksScoreController = TextEditingController();
  final _obpController = TextEditingController();

  Map<String, RankingEstimate>? _estimates;
  bool _isCalculated = false;

  @override
  void dispose() {
    _yksScoreController.dispose();
    _obpController.dispose();
    super.dispose();
  }

  void _calculateRanking() {
    if (_formKey.currentState!.validate()) {
      final yksScore = double.parse(_yksScoreController.text);
      final obp = double.parse(_obpController.text);

      setState(() {
        _estimates = RankingService.estimateRanking(
          yksScore: yksScore,
          obp: obp,
        );
        _isCalculated = true;
      });
    }
  }

  void _reset() {
    setState(() {
      _yksScoreController.clear();
      _obpController.clear();
      _estimates = null;
      _isCalculated = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('YKS Sıralama Tahmini'),
        actions: [
          if (_isCalculated)
            IconButton(
              icon: const Icon(Icons.refresh),
              onPressed: _reset,
              tooltip: 'Sıfırla',
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Bilgi kartı
              Card(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        color: Theme.of(context).colorScheme.onPrimaryContainer,
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'YKS puanınız ve OBP\'nizi girerek son 6 yıla göre (2020-2025) sıralama tahmini alabilirsiniz.',
                          style: TextStyle(
                            color: Theme.of(context)
                                .colorScheme
                                .onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),

              // YKS Puanı girişi
              TextFormField(
                controller: _yksScoreController,
                decoration: const InputDecoration(
                  labelText: 'YKS Puanınız',
                  hintText: '450.75',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.school),
                  suffixText: '/ 600',
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Lütfen YKS puanınızı girin';
                  }
                  final score = double.tryParse(value);
                  if (score == null || score < 0 || score > 600) {
                    return 'Geçerli bir puan girin (0-600)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // OBP girişi
              TextFormField(
                controller: _obpController,
                decoration: const InputDecoration(
                  labelText: 'OBP (Lise Başarı Puanı)',
                  hintText: '85.50',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.stars),
                  suffixText: '/ 100',
                ),
                keyboardType:
                    const TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'^\d+\.?\d{0,2}')),
                ],
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Lütfen OBP\'nizi girin';
                  }
                  final obp = double.tryParse(value);
                  if (obp == null || obp < 0 || obp > 100) {
                    return 'Geçerli bir OBP girin (0-100)';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),

              // Hesapla butonu
              FilledButton.icon(
                onPressed: _calculateRanking,
                icon: const Icon(Icons.calculate),
                label: const Text('Sıralamayı Hesapla'),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.all(16),
                ),
              ),
              const SizedBox(height: 32),

              // Sonuçlar
              if (_isCalculated && _estimates != null) ...[
                Text(
                  'Tahmini Sıralamalar',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Toplam Puan: ${_estimates!.values.first.totalScore.toStringAsFixed(2)}',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                        color: Theme.of(context).colorScheme.primary,
                        fontWeight: FontWeight.w600,
                      ),
                ),
                const SizedBox(height: 16),

                // Yıllara göre sonuçlar
                ..._estimates!.entries.map((entry) {
                  final year = entry.key;
                  final estimate = entry.value;
                  return _RankingCard(
                    year: year,
                    estimate: estimate,
                  );
                }),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _RankingCard extends StatelessWidget {
  final String year;
  final RankingEstimate estimate;

  const _RankingCard({
    required this.year,
    required this.estimate,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      elevation: 2,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Yıl başlığı
            Row(
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.secondaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    year,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSecondaryContainer,
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Tahmini sıralama
            Row(
              children: [
                Icon(
                  Icons.emoji_events,
                  color: Theme.of(context).colorScheme.primary,
                  size: 32,
                ),
                const SizedBox(width: 12),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Tahmini Sıralamanız',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                      ),
                    ),
                    Text(
                      estimate.formattedRank,
                      style:
                          Theme.of(context).textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 8),

            // Sıralama aralığı
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.trending_flat,
                    size: 20,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
                  const SizedBox(width: 8),
                  Text(
                    'Olası Aralık: ${estimate.rankRange}',
                    style: TextStyle(
                      fontSize: 13,
                      color: Theme.of(context).colorScheme.onSurface,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
