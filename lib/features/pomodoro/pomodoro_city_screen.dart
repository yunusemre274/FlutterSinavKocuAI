import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/models/building_model.dart';
import '../../core/constants/app_constants.dart';

class PomodoroCityScreen extends StatefulWidget {
  const PomodoroCityScreen({super.key});

  @override
  State<PomodoroCityScreen> createState() => _PomodoroCityScreenState();
}

class _PomodoroCityScreenState extends State<PomodoroCityScreen>
    with SingleTickerProviderStateMixin {
  // Pomodoro durumu
  bool _isRunning = false;
  bool _isWorkSession = true; // true: Çalışma, false: Mola
  int _workMinutes = 25;
  int _breakMinutes = 5;
  int _remainingSeconds = 25 * 60;
  Timer? _timer;

  // Çalışma bilgileri
  String? _selectedSubject;
  final _topicController = TextEditingController();

  // Şehir binaları
  final List<BuildingModel> _buildings = [];

  // Animasyon
  late AnimationController _animationController;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _animationController.dispose();
    _topicController.dispose();
    super.dispose();
  }

  void _startTimer() {
    if (_selectedSubject == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Lütfen önce bir ders seçin')),
      );
      return;
    }

    setState(() {
      _isRunning = true;
      _remainingSeconds =
          _isWorkSession ? _workMinutes * 60 : _breakMinutes * 60;
    });

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingSeconds > 0) {
          _remainingSeconds--;
        } else {
          _timer?.cancel();
          _isRunning = false;
          if (_isWorkSession) {
            _onWorkSessionComplete();
          } else {
            _isWorkSession = true;
            _remainingSeconds = _workMinutes * 60;
          }
        }
      });
    });
  }

  void _pauseTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
    });
  }

  void _resetTimer() {
    _timer?.cancel();
    setState(() {
      _isRunning = false;
      _remainingSeconds =
          _isWorkSession ? _workMinutes * 60 : _breakMinutes * 60;
    });
  }

  void _onWorkSessionComplete() {
    // TODO: Firebase'e PomodoroSession kaydet

    // Motivasyon mesajı göster ve bina seç
    _showCompletionDialog();
  }

  void _showCompletionDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.celebration, color: Colors.orange),
            SizedBox(width: 8),
            Text('Tebrikler! 🎉'),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '$_workMinutes dakikalık çalışma seansını başarıyla tamamladınız!',
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 16),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    '💡 AI Motivasyon',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _getMotivationalMessage(),
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onPrimaryContainer,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'Şehrinize hangi binayı eklemek istersiniz?',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        actions: [
          TextButton.icon(
            onPressed: () {
              _addBuilding('Ev');
              Navigator.pop(context);
            },
            icon: const Text('🏠'),
            label: const Text('Ev'),
          ),
          TextButton.icon(
            onPressed: () {
              _addBuilding('Market');
              Navigator.pop(context);
            },
            icon: const Text('🏪'),
            label: const Text('Market'),
          ),
          TextButton.icon(
            onPressed: () {
              _addBuilding('Kasap');
              Navigator.pop(context);
            },
            icon: const Text('🥩'),
            label: const Text('Kasap'),
          ),
          TextButton.icon(
            onPressed: () {
              _addBuilding('Otel');
              Navigator.pop(context);
            },
            icon: const Text('🏨'),
            label: const Text('Otel'),
          ),
        ],
      ),
    );
  }

  void _addBuilding(String type) {
    final random = Random();
    final newBuilding = BuildingModel(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      userId: 'demo_user', // TODO: Gerçek userId kullan
      type: type,
      posX: random.nextDouble() * 250, // 0-250 arası rastgele X
      posY: random.nextDouble() * 250, // 0-250 arası rastgele Y
      dateCreated: DateTime.now(),
    );

    setState(() {
      _buildings.add(newBuilding);
      _isWorkSession = false;
      _remainingSeconds = _breakMinutes * 60;
    });

    _animationController.forward(from: 0);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${newBuilding.emoji} $type şehrinize eklendi!'),
        backgroundColor: Colors.green,
      ),
    );
  }

  String _getMotivationalMessage() {
    final messages = [
      'Harika bir performans! Böyle devam et! 💪',
      'Her çalışma senin hedefine bir adım daha yaklaştırıyor! 🎯',
      'Başarı, disiplinin ödülüdür. Sen harikasın! ⭐',
      'Bu konuya hakim olmak için doğru yoldasın! 📚',
      'Konsantre çalışman mükemmeldi! 🧠',
      'Başarıya giden yolda bir adım daha attın! 🚀',
    ];
    return messages[Random().nextInt(messages.length)];
  }

  String _formatTime(int seconds) {
    final minutes = seconds ~/ 60;
    final secs = seconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pomodoro & Şehir'),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Pomodoro Zamanlayıcı
            _buildPomodoroTimer(),

            const Divider(height: 32),

            // Şehir Grid
            _buildCityGrid(),
          ],
        ),
      ),
    );
  }

  Widget _buildPomodoroTimer() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // Durum göstergesi
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _isWorkSession
                  ? Colors.red.withValues(alpha: 0.1)
                  : Colors.green.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              _isWorkSession ? '📚 Çalışma Zamanı' : '☕ Mola Zamanı',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: _isWorkSession ? Colors.red : Colors.green,
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Zamanlayıcı göstergesi
          Container(
            width: 200,
            height: 200,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Theme.of(context).colorScheme.primaryContainer,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context)
                      .colorScheme
                      .primary
                      .withValues(alpha: 0.3),
                  blurRadius: 20,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Center(
              child: Text(
                _formatTime(_remainingSeconds),
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).colorScheme.onPrimaryContainer,
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),

          // Ders seçimi
          if (_isWorkSession && !_isRunning) ...[
            DropdownButtonFormField<String>(
              initialValue: _selectedSubject,
              decoration: const InputDecoration(
                labelText: 'Ders Seçin',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.book),
              ),
              items: AppConstants.yksSubjects.map((subject) {
                return DropdownMenuItem(
                  value: subject,
                  child: Text(subject),
                );
              }).toList(),
              onChanged: (value) {
                setState(() {
                  _selectedSubject = value;
                });
              },
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _topicController,
              decoration: const InputDecoration(
                labelText: 'Konu (Opsiyonel)',
                hintText: 'Örn: Fonksiyonlar',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.topic),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Çalışma (dk)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final minutes = int.tryParse(value);
                      if (minutes != null && minutes > 0) {
                        setState(() {
                          _workMinutes = minutes;
                          _remainingSeconds = minutes * 60;
                        });
                      }
                    },
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    decoration: const InputDecoration(
                      labelText: 'Mola (dk)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    onChanged: (value) {
                      final minutes = int.tryParse(value);
                      if (minutes != null && minutes > 0) {
                        setState(() {
                          _breakMinutes = minutes;
                        });
                      }
                    },
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
          ],

          // Kontrol butonları
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (!_isRunning)
                FilledButton.icon(
                  onPressed: _startTimer,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('Başlat'),
                )
              else
                FilledButton.icon(
                  onPressed: _pauseTimer,
                  icon: const Icon(Icons.pause),
                  label: const Text('Duraklat'),
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.orange,
                  ),
                ),
              const SizedBox(width: 12),
              OutlinedButton.icon(
                onPressed: _resetTimer,
                icon: const Icon(Icons.refresh),
                label: const Text('Sıfırla'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCityGrid() {
    return Container(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Şehriniz (${_buildings.length} Bina)',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
          ),
          const SizedBox(height: 16),
          if (_buildings.isEmpty)
            Container(
              height: 200,
              decoration: BoxDecoration(
                color: Colors.grey.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.grey.withValues(alpha: 0.3)),
              ),
              child: const Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.location_city, size: 64, color: Colors.grey),
                    SizedBox(height: 8),
                    Text(
                      'Henüz bina yok',
                      style: TextStyle(color: Colors.grey),
                    ),
                    Text(
                      'Pomodoro tamamlayarak şehir kur!',
                      style: TextStyle(color: Colors.grey, fontSize: 12),
                    ),
                  ],
                ),
              ),
            )
          else
            Container(
              height: 300,
              decoration: BoxDecoration(
                color: Colors.green.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: Colors.green.withValues(alpha: 0.3)),
              ),
              child: Stack(
                children: _buildings.map((building) {
                  return Positioned(
                    left: building.posX,
                    top: building.posY,
                    child: GestureDetector(
                      onTap: () {
                        showDialog(
                          context: context,
                          builder: (context) => AlertDialog(
                            title: Text('${building.emoji} ${building.type}'),
                            content: Text(
                              'Oluşturulma: ${building.dateCreated.day}/${building.dateCreated.month}/${building.dateCreated.year}',
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Kapat'),
                              ),
                            ],
                          ),
                        );
                      },
                      child: Column(
                        children: [
                          Text(
                            building.emoji,
                            style: const TextStyle(fontSize: 32),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 6,
                              vertical: 2,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.1),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: Text(
                              building.type,
                              style: const TextStyle(fontSize: 10),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
        ],
      ),
    );
  }
}
