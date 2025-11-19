import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../core/constants/app_constants.dart';

class ExamEntryScreen extends StatefulWidget {
  const ExamEntryScreen({super.key});

  @override
  State<ExamEntryScreen> createState() => _ExamEntryScreenState();
}

class _ExamEntryScreenState extends State<ExamEntryScreen> {
  final _formKey = GlobalKey<FormState>();
  final _examNameController = TextEditingController();

  // Her ders için doğru, yanlış, boş sayılarını tutan map
  final Map<String, Map<String, int>> _subjectScores = {};

  @override
  void initState() {
    super.initState();
    // Tüm dersler için başlangıç değerleri
    for (var subject in AppConstants.yksSubjects) {
      _subjectScores[subject] = {
        'correct': 0,
        'incorrect': 0,
        'empty': 0,
      };
    }
  }

  @override
  void dispose() {
    _examNameController.dispose();
    super.dispose();
  }

  void _saveExam() {
    if (_formKey.currentState!.validate()) {
      // TODO: Firebase'e kaydet

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Deneme kaydedildi!')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Deneme Girişi'),
        actions: [
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _saveExam,
            tooltip: 'Kaydet',
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Deneme adı
            TextFormField(
              controller: _examNameController,
              decoration: const InputDecoration(
                labelText: 'Deneme Adı',
                hintText: 'Örn: TYT Deneme 1',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.edit),
              ),
              validator: (value) {
                if (value == null || value.isEmpty) {
                  return 'Lütfen deneme adı girin';
                }
                return null;
              },
            ),
            const SizedBox(height: 24),

            // Dersler için net girişi
            Text(
              'Net Girişi',
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            const SizedBox(height: 16),

            ...AppConstants.yksSubjects.map((subject) {
              return _SubjectScoreCard(
                subject: subject,
                maxQuestions: AppConstants.subjectMaxQuestions[subject] ?? 40,
                scores: _subjectScores[subject]!,
                onScoresChanged: (correct, incorrect, empty) {
                  setState(() {
                    _subjectScores[subject] = {
                      'correct': correct,
                      'incorrect': incorrect,
                      'empty': empty,
                    };
                  });
                },
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _SubjectScoreCard extends StatefulWidget {
  final String subject;
  final int maxQuestions;
  final Map<String, int> scores;
  final Function(int correct, int incorrect, int empty) onScoresChanged;

  const _SubjectScoreCard({
    required this.subject,
    required this.maxQuestions,
    required this.scores,
    required this.onScoresChanged,
  });

  @override
  State<_SubjectScoreCard> createState() => _SubjectScoreCardState();
}

class _SubjectScoreCardState extends State<_SubjectScoreCard> {
  late TextEditingController _correctController;
  late TextEditingController _incorrectController;
  late TextEditingController _emptyController;

  @override
  void initState() {
    super.initState();
    _correctController =
        TextEditingController(text: widget.scores['correct'].toString());
    _incorrectController =
        TextEditingController(text: widget.scores['incorrect'].toString());
    _emptyController =
        TextEditingController(text: widget.scores['empty'].toString());
  }

  @override
  void dispose() {
    _correctController.dispose();
    _incorrectController.dispose();
    _emptyController.dispose();
    super.dispose();
  }

  void _updateScores() {
    final correct = int.tryParse(_correctController.text) ?? 0;
    final incorrect = int.tryParse(_incorrectController.text) ?? 0;
    final empty = int.tryParse(_emptyController.text) ?? 0;
    widget.onScoresChanged(correct, incorrect, empty);
  }

  double get _net {
    final correct = int.tryParse(_correctController.text) ?? 0;
    final incorrect = int.tryParse(_incorrectController.text) ?? 0;
    return correct - (incorrect * 0.25);
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Ders adı ve net
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  widget.subject,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    'Net: ${_net.toStringAsFixed(2)}',
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),

            // Doğru, Yanlış, Boş girişleri
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _correctController,
                    decoration: const InputDecoration(
                      labelText: 'Doğru',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => _updateScores(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _incorrectController,
                    decoration: const InputDecoration(
                      labelText: 'Yanlış',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => _updateScores(),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: TextField(
                    controller: _emptyController,
                    decoration: const InputDecoration(
                      labelText: 'Boş',
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    onChanged: (_) => _updateScores(),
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
