import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/models/exam_metadata_model.dart';

/// Zedge-Style Modern Deneme Giriş Ekranı
/// ÖSYM 2025 Kılavuzuna Uyumlu Dinamik Yapı
class DenemeGirisScreen extends StatefulWidget {
  const DenemeGirisScreen({super.key});

  @override
  State<DenemeGirisScreen> createState() => _DenemeGirisScreenState();
}

class _DenemeGirisScreenState extends State<DenemeGirisScreen>
    with SingleTickerProviderStateMixin {
  final Map<String, Map<String, int>> _tytAnswers = {};
  final Map<String, Map<String, int>> _aytAnswers = {};
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;

  // Yeni: Deneme adı ve OBP kontrolörleri
  final TextEditingController _denemeAdiController = TextEditingController();
  final TextEditingController _obpController = TextEditingController();

  // AYT toggle durumu
  bool _includeAYT = false;

  @override
  void initState() {
    super.initState();
    _initializeAnswers();

    _animationController = AnimationController(
      duration: const Duration(milliseconds: 400),
      vsync: this,
    );
    _fadeAnimation = CurvedAnimation(
      parent: _animationController,
      curve: Curves.easeInOut,
    );
    _animationController.forward();
  }

  void _initializeAnswers() {
    // TYT için her zaman
    _tytAnswers.clear();
    final tytMetadata = ExamMetadata.getMetadata('TYT');
    for (var subject in tytMetadata.subjects) {
      _tytAnswers[subject.name] = {'correct': 0, 'incorrect': 0};
    }

    // AYT için
    _aytAnswers.clear();
    final aytMetadata = ExamMetadata.getMetadata('AYT');
    for (var subject in aytMetadata.subjects) {
      _aytAnswers[subject.name] = {'correct': 0, 'incorrect': 0};
    }
  }

  void _calculateResults() {
    // Validasyon
    if (_denemeAdiController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen deneme adı girin')),
      );
      return;
    }

    final obp = int.tryParse(_obpController.text) ?? 0;
    if (obp < 0 || obp > 500) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('OBP 0-500 arasında olmalı')),
      );
      return;
    }

    final result = ExamResult.calculate(
      denemeAdi: _denemeAdiController.text.trim(),
      examDate: DateTime.now(),
      obpGirisDegeri: obp,
      tytAnswers: _tytAnswers,
      aytAnswers: _includeAYT ? _aytAnswers : null,
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) => _ResultModal(result: result),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.surface,
      body: CustomScrollView(
        slivers: [
          // Modern App Bar
          SliverAppBar(
            expandedHeight: 200,
            floating: false,
            pinned: true,
            backgroundColor: theme.colorScheme.primary,
            flexibleSpace: FlexibleSpaceBar(
              title: Text(
                'Deneme Sınavı',
                style: TextStyle(
                  color: theme.colorScheme.onPrimary,
                  fontWeight: FontWeight.bold,
                ),
              ),
              background: Container(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.primaryContainer,
                    ],
                  ),
                ),
                child: Center(
                  child: Icon(
                    Icons.school,
                    size: 80,
                    color: theme.colorScheme.onPrimary.withValues(alpha: 0.3),
                  ),
                ),
              ),
            ),
          ),

          // Deneme Bilgileri Girişi (Yeni Bölüm)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Deneme Bilgileri',
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Deneme Adı
                  TextField(
                    controller: _denemeAdiController,
                    decoration: InputDecoration(
                      labelText: 'Deneme Adı *',
                      hintText: 'Örn: Üniversite Yayınları Deneme 5',
                      prefixIcon: const Icon(Icons.edit_note),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.3),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // OBP Giriş
                  TextField(
                    controller: _obpController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: InputDecoration(
                      labelText: 'Obp (0-500)',
                      hintText: 'Diploma notunuz',
                      prefixIcon: const Icon(Icons.grade),
                      suffixText: '/ 500',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                      filled: true,
                      fillColor: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.3),
                      helperText:
                          'OBP × 0.12 katsayısıyla yerleştirme puanınıza eklenir (maks. 60)',
                      helperMaxLines: 2,
                    ),
                  ),

                  const SizedBox(height: 16),

                  // AYT Toggle
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.surfaceContainerHighest
                          .withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: theme.colorScheme.primary.withValues(alpha: 0.3),
                      ),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.school_outlined,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'AYT de Girildi mi?',
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                'SAY, EA veya SÖZ puan türü için AYT gereklidir',
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        Switch(
                          value: _includeAYT,
                          onChanged: (value) {
                            setState(() {
                              _includeAYT = value;
                              _animationController.reset();
                              _animationController.forward();
                            });
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // TYT Başlık
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
              child: Row(
                children: [
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                    decoration: BoxDecoration(
                      color: Colors.blue.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.blue),
                    ),
                    child: Text(
                      'TYT (120 Soru)',
                      style: theme.textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.blue,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          // TYT Ders Giriş Alanları
          SliverPadding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            sliver: SliverList(
              delegate: SliverChildBuilderDelegate(
                (context, index) {
                  final tytMetadata = ExamMetadata.getMetadata('TYT');
                  final subject = tytMetadata.subjects[index];
                  return FadeTransition(
                    opacity: _fadeAnimation,
                    child: SlideTransition(
                      position: Tween<Offset>(
                        begin: const Offset(0.2, 0),
                        end: Offset.zero,
                      ).animate(_fadeAnimation),
                      child: _SubjectCard(
                        subject: subject,
                        onCorrectChanged: (value) {
                          setState(() {
                            _tytAnswers[subject.name]!['correct'] = value;
                          });
                        },
                        onIncorrectChanged: (value) {
                          setState(() {
                            _tytAnswers[subject.name]!['incorrect'] = value;
                          });
                        },
                      ),
                    ),
                  );
                },
                childCount: ExamMetadata.getMetadata('TYT').subjects.length,
              ),
            ),
          ),

          // AYT Başlık ve Dersler (opsiyonel)
          if (_includeAYT) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
                child: Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: Colors.purple.withValues(alpha: 0.1),
                        borderRadius: BorderRadius.circular(8),
                        border: Border.all(color: Colors.purple),
                      ),
                      child: Text(
                        'AYT (140 Soru)',
                        style:
                            Theme.of(context).textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: Colors.purple,
                                ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              sliver: SliverList(
                delegate: SliverChildBuilderDelegate(
                  (context, index) {
                    final aytMetadata = ExamMetadata.getMetadata('AYT');
                    final subject = aytMetadata.subjects[index];
                    return FadeTransition(
                      opacity: _fadeAnimation,
                      child: SlideTransition(
                        position: Tween<Offset>(
                          begin: const Offset(0.2, 0),
                          end: Offset.zero,
                        ).animate(_fadeAnimation),
                        child: _SubjectCard(
                          subject: subject,
                          onCorrectChanged: (value) {
                            setState(() {
                              _aytAnswers[subject.name]!['correct'] = value;
                            });
                          },
                          onIncorrectChanged: (value) {
                            setState(() {
                              _aytAnswers[subject.name]!['incorrect'] = value;
                            });
                          },
                        ),
                      ),
                    );
                  },
                  childCount: ExamMetadata.getMetadata('AYT').subjects.length,
                ),
              ),
            ),
          ],

          // Hesapla Butonu
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: ElevatedButton(
                onPressed: _calculateResults,
                style: ElevatedButton.styleFrom(
                  backgroundColor: theme.colorScheme.primary,
                  foregroundColor: theme.colorScheme.onPrimary,
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                  elevation: 4,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.calculate, size: 28),
                    const SizedBox(width: 12),
                    Text(
                      'HESAPLA',
                      style: theme.textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.onPrimary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),

          const SliverToBoxAdapter(
            child: SizedBox(height: 40),
          ),
        ],
      ),
    );
  }
}

/// Ders Kartı Widget
class _SubjectCard extends StatelessWidget {
  final SubjectInfo subject;
  final ValueChanged<int> onCorrectChanged;
  final ValueChanged<int> onIncorrectChanged;

  const _SubjectCard({
    required this.subject,
    required this.onCorrectChanged,
    required this.onIncorrectChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ders Başlığı
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    Icons.menu_book,
                    color: theme.colorScheme.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        subject.name,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        '${subject.maxQuestions} Soru',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurface
                              .withValues(alpha: 0.6),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            // Giriş Alanları
            Row(
              children: [
                Expanded(
                  child: _NumberInputField(
                    label: 'Doğru',
                    icon: Icons.check_circle,
                    color: Colors.green,
                    maxValue: subject.maxQuestions,
                    onChanged: onCorrectChanged,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _NumberInputField(
                    label: 'Yanlış',
                    icon: Icons.cancel,
                    color: Colors.red,
                    maxValue: subject.maxQuestions,
                    onChanged: onIncorrectChanged,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Sayı Giriş Alanı Widget
class _NumberInputField extends StatefulWidget {
  final String label;
  final IconData icon;
  final Color color;
  final int maxValue;
  final ValueChanged<int> onChanged;

  const _NumberInputField({
    required this.label,
    required this.icon,
    required this.color,
    required this.maxValue,
    required this.onChanged,
  });

  @override
  State<_NumberInputField> createState() => _NumberInputFieldState();
}

class _NumberInputFieldState extends State<_NumberInputField> {
  final _controller = TextEditingController(text: '0');

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      decoration: BoxDecoration(
        color: widget.color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: widget.color.withValues(alpha: 0.3),
          width: 1.5,
        ),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(widget.icon, size: 16, color: widget.color),
                const SizedBox(width: 4),
                Text(
                  widget.label,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: widget.color,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          TextField(
            controller: _controller,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: widget.color,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
            ],
            decoration: const InputDecoration(
              border: InputBorder.none,
              contentPadding: EdgeInsets.symmetric(vertical: 8),
            ),
            onChanged: (value) {
              int number = int.tryParse(value) ?? 0;
              if (number > widget.maxValue) {
                number = widget.maxValue;
                _controller.text = number.toString();
                _controller.selection = TextSelection.fromPosition(
                  TextPosition(offset: _controller.text.length),
                );
              }
              widget.onChanged(number);
            },
          ),
        ],
      ),
    );
  }
}

/// Sonuç Modal Penceresi
/// Sonuç Modal Penceresi
class _ResultModal extends StatefulWidget {
  final ExamResult result;

  const _ResultModal({required this.result});

  @override
  State<_ResultModal> createState() => _ResultModalState();
}

class _ResultModalState extends State<_ResultModal> {
  bool _isSaving = false;

  Future<void> _saveResult() async {
    setState(() => _isSaving = true);

    try {
      final localStorageService = LocalStorageService();

      await localStorageService.saveExamResult(
        result: widget.result,
        userId: 'demo_user', // Will be replaced with actual auth later
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Sonuç başarıyla kaydedildi!'),
          backgroundColor: Colors.green,
          duration: Duration(seconds: 2),
        ),
      );

      Navigator.pop(context);
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ Hata: $e'),
          backgroundColor: Colors.red,
          duration: const Duration(seconds: 3),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(2),
            ),
          ),

          // Başlık ve Kaydet Butonu
          Padding(
            padding: const EdgeInsets.all(24),
            child: Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    Icons.assessment,
                    color: theme.colorScheme.primary,
                    size: 32,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Sonuçlarınız',
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        widget.result.examType,
                        style: theme.textTheme.bodyLarge?.copyWith(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
                // Kaydet Butonu
                ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveResult,
                  icon: _isSaving
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.save),
                  label: Text(_isSaving ? 'Kaydediliyor...' : 'Kaydet'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: theme.colorScheme.primary,
                    foregroundColor: theme.colorScheme.onPrimary,
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
          ),

          // Genel Sonuçlar - TYT ve AYT için ayrı kartlar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              children: [
                // TYT Sonuçları
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Colors.blue.withValues(alpha: 0.1),
                        Colors.blue.withValues(alpha: 0.05),
                      ],
                    ),
                    borderRadius: BorderRadius.circular(16),
                    border:
                        Border.all(color: Colors.blue.withValues(alpha: 0.3)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.school, color: Colors.blue, size: 24),
                          const SizedBox(width: 8),
                          Text(
                            'TYT Sonuçları',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue,
                            ),
                          ),
                        ],
                      ),
                      const Divider(height: 24),
                      _ScoreRow('Toplam Net',
                          '${result.totalNetTyt.toStringAsFixed(2)} / 120'),
                      _ScoreRow('TYT Ham Puanı',
                          '${(result.hamPuanTyt ?? 0).toStringAsFixed(2)} / 500'),
                      _ScoreRow('TYT Yerleştirme Puanı',
                          '${(result.yerlestirmePuanTyt ?? 0).toStringAsFixed(2)} / 560'),
                      _ScoreRow('Ham Sıralaması',
                          widget.result.hamSiralamasiTyt ?? 'Hesaplanamıyor'),
                      _ScoreRow('Yerleştirme Sıralaması',
                          widget.result.yerlestirmeSiralamasiTyt ?? 'Hesaplanamıyor'),
                      const SizedBox(height: 8),
                      Text(
                        '* OBP Katkısı: ${(result.obpGirisDegeri * 0.12).toStringAsFixed(2)} puan',
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: Colors.blue.shade700,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ],
                  ),
                ),

                // AYT Sonuçları (opsiyonel)
                if (result.hamPuanAyt != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: [
                          Colors.purple.withValues(alpha: 0.1),
                          Colors.purple.withValues(alpha: 0.05),
                        ],
                      ),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(
                          color: Colors.purple.withValues(alpha: 0.3)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.auto_awesome,
                                color: Colors.purple, size: 24),
                            const SizedBox(width: 8),
                            Text(
                              'Puan Türleri',
                              style: theme.textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.bold,
                                color: Colors.purple,
                              ),
                            ),
                          ],
                        ),
                        const Divider(height: 24),

                        // SAY Puanı
                        if (result.hamPuanSAY != null) ...[
                          Text(
                            'SAY (Sayısal)',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.blue.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _ScoreRow('Ham Puan',
                              '${result.hamPuanSAY!.toStringAsFixed(2)} / 500'),
                          _ScoreRow('Yerleştirme Puanı',
                              '${result.yerlestirmePuanSAY!.toStringAsFixed(2)} / 560'),
                          const SizedBox(height: 16),
                        ],

                        // EA Puanı
                        if (result.hamPuanEA != null) ...[
                          Text(
                            'EA (Eşit Ağırlık)',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.green.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _ScoreRow('Ham Puan',
                              '${result.hamPuanEA!.toStringAsFixed(2)} / 500'),
                          _ScoreRow('Yerleştirme Puanı',
                              '${result.yerlestirmePuanEA!.toStringAsFixed(2)} / 560'),
                          const SizedBox(height: 16),
                        ],

                        // SÖZ Puanı
                        if (result.hamPuanSOZ != null) ...[
                          Text(
                            'SÖZ (Sözel)',
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.bold,
                              color: Colors.orange.shade700,
                            ),
                          ),
                          const SizedBox(height: 8),
                          _ScoreRow('Ham Puan',
                              '${result.hamPuanSOZ!.toStringAsFixed(2)} / 500'),
                          _ScoreRow('Yerleştirme Puanı',
                              '${result.yerlestirmePuanSOZ!.toStringAsFixed(2)} / 560'),
                        ],

                        const SizedBox(height: 8),
                        Text(
                          '* Puan = TYT×0.4 + AYT(Alan)×0.6 + OBP',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: Colors.purple.shade700,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Ders Bazında Sonuçlar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(
              'Ders Bazında Netler',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          const SizedBox(height: 12),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: widget.result.subjectResults.length,
              itemBuilder: (context, index) {
                final subjectName = widget.result.subjectResults.keys.elementAt(index);
                final subjectResult = widget.result.subjectResults[subjectName]!;

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: theme.colorScheme.primaryContainer,
                      child: Text(
                        subjectResult.net.toStringAsFixed(1),
                        style: TextStyle(
                          color: theme.colorScheme.primary,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                    title: Text(
                      subjectName,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    subtitle: Text(
                      'D: ${subjectResult.correct} • Y: ${subjectResult.incorrect} • B: ${subjectResult.empty}',
                      style: theme.textTheme.bodySmall,
                    ),
                    trailing: Text(
                      '${subjectResult.score.toStringAsFixed(1)} puan',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: theme.colorScheme.primary,
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

/// Skor Satırı Widget
class _ScoreRow extends StatelessWidget {
  final String label;
  final String value;

  const _ScoreRow(this.label, this.value);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}

