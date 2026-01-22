import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:get/get.dart';
import 'dart:async';
import 'dart:convert';
import '../../app/services/firestore_service.dart';

/// Page for student to take an exam (blind - no results shown)
class TakeExamPage extends StatefulWidget {
  const TakeExamPage({super.key});

  @override
  State<TakeExamPage> createState() => _TakeExamPageState();
}

class _TakeExamPageState extends State<TakeExamPage> {
  final FirestoreService _firestoreService = Get.find<FirestoreService>();

  late String examId;
  Map<String, dynamic>? examData;
  List<dynamic> questions = [];

  int currentIndex = 0;
  Map<int, String> selectedAnswers = {};
  bool isLoading = true;
  bool isSubmitting = false;
  bool isSubmitted = false;

  // Timer
  Timer? _timer;
  int _remainingSeconds = 0;
  int _timeLimitMinutes = 0;

  @override
  void initState() {
    super.initState();
    examId = Get.arguments['examId'];
    _loadExam();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  Future<void> _loadExam() async {
    // Check if already submitted
    final hasSubmitted = await _firestoreService.hasSubmitted(examId);
    if (hasSubmitted) {
      setState(() {
        isSubmitted = true;
        isLoading = false;
      });
      return;
    }

    final doc = await _firestoreService.getExam(examId);
    if (doc != null && doc.exists) {
      final data = doc.data() as Map<String, dynamic>;
      var loadedQuestions = List<dynamic>.from(data['questions'] ?? []);

      // Shuffle questions if enabled
      if (data['shuffleQuestions'] == true) {
        loadedQuestions.shuffle();
      }

      // Shuffle options for each question if enabled
      if (data['shuffleOptions'] == true) {
        for (var q in loadedQuestions) {
          if (q['options'] is List) {
            (q['options'] as List).shuffle();
          }
        }
      }

      // Start timer if time limit is set
      _timeLimitMinutes = data['timeLimitMinutes'] ?? 0;
      if (_timeLimitMinutes > 0) {
        _remainingSeconds = _timeLimitMinutes * 60;
        _startTimer();
      }

      setState(() {
        examData = data;
        questions = loadedQuestions;
        isLoading = false;
      });
    }
  }

  void _startTimer() {
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_remainingSeconds <= 0) {
        timer.cancel();
        _submitExam(auto: true);
      } else {
        setState(() => _remainingSeconds--);
      }
    });
  }

  String _formatTime(int seconds) {
    final mins = (seconds ~/ 60).toString().padLeft(2, '0');
    final secs = (seconds % 60).toString().padLeft(2, '0');
    return '$mins:$secs';
  }

  void _selectAnswer(String answer) {
    setState(() {
      selectedAnswers[currentIndex] = answer;
    });
  }

  void _nextQuestion() {
    if (currentIndex < questions.length - 1) {
      setState(() => currentIndex++);
    }
  }

  void _prevQuestion() {
    if (currentIndex > 0) {
      setState(() => currentIndex--);
    }
  }

  Future<void> _submitExam({bool auto = false}) async {
    _timer?.cancel();

    // Confirm submission (skip if auto-submit)
    if (!auto) {
      final confirm = await Get.dialog<bool>(
        AlertDialog(
          title: const Text('Nộp bài'),
          content: Text(
            'Bạn đã trả lời ${selectedAnswers.length}/${questions.length} câu.\n'
            'Bạn có chắc muốn nộp bài?',
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(result: false),
              child: const Text('Tiếp tục làm'),
            ),
            ElevatedButton(
              onPressed: () => Get.back(result: true),
              child: const Text('Nộp bài'),
            ),
          ],
        ),
      );

      if (confirm != true) {
        // Restart timer if not submitted
        if (_timeLimitMinutes > 0 && _remainingSeconds > 0) {
          _startTimer();
        }
        return;
      }
    }

    setState(() => isSubmitting = true);

    // Calculate score
    int correctCount = 0;
    final answers = <Map<String, dynamic>>[];

    for (int i = 0; i < questions.length; i++) {
      final q = questions[i];
      final userAnswer = selectedAnswers[i] ?? '';
      final isCorrect = userAnswer == q['back'];
      if (isCorrect) correctCount++;

      answers.add({
        'questionIndex': i,
        'question': q['front'],
        'userAnswer': userAnswer,
        'correctAnswer': q['back'],
        'isCorrect': isCorrect,
      });
    }

    final success = await _firestoreService.submitExam(
      examId: examId,
      answers: answers,
      correctCount: correctCount,
      totalCount: questions.length,
    );

    setState(() => isSubmitting = false);

    if (success) {
      // Show success without score (blind submission)
      Get.dialog(
        AlertDialog(
          title: const Row(
            children: [
              Icon(Icons.check_circle, color: Colors.green, size: 32),
              SizedBox(width: 12),
              Text('Đã nộp bài!'),
            ],
          ),
          content: const Text(
            'Bài làm của bạn đã được gửi cho giáo viên.\n'
            'Kết quả sẽ được thông báo sau.',
          ),
          actions: [
            ElevatedButton(
              onPressed: () {
                Get.back();
                Get.back();
              },
              child: const Text('Đóng'),
            ),
          ],
        ),
        barrierDismissible: false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return Scaffold(
        appBar: AppBar(title: const Text('Đang tải...')),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    if (isSubmitted) {
      return Scaffold(
        appBar: AppBar(title: const Text('Bài kiểm tra')),
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(Icons.check_circle, size: 80, color: Colors.green),
              const SizedBox(height: 16),
              const Text(
                'Bạn đã nộp bài này rồi',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 8),
              Text(
                'Đợi giáo viên thông báo kết quả',
                style: TextStyle(color: Colors.grey[600]),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: () => Get.back(),
                child: const Text('Quay lại'),
              ),
            ],
          ),
        ),
      );
    }

    final question = questions[currentIndex];
    final options = question['options'] as List? ?? [];

    return Scaffold(
      appBar: AppBar(
        title: Text(examData?['title'] ?? 'Bài kiểm tra'),
        actions: [
          // Timer (if has time limit)
          if (_timeLimitMinutes > 0)
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 12),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              decoration: BoxDecoration(
                color: _remainingSeconds < 60
                    ? Colors.red
                    : (_remainingSeconds < 300 ? Colors.orange : Colors.green),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.timer, size: 16, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(
                    _formatTime(_remainingSeconds),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ],
              ),
            ),
          Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                '${currentIndex + 1}/${questions.length}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          // Progress bar
          LinearProgressIndicator(
            value: (currentIndex + 1) / questions.length,
          ),

          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Question
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          if (question['imageBase64'] != null) ...[
                            ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: Image.memory(
                                base64Decode(question['imageBase64']),
                                height: 200,
                                width: double.infinity,
                                fit: BoxFit.contain,
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                          Text(
                            question['front'],
                            style: Theme.of(context).textTheme.headlineSmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  ).animate().fadeIn().scale(begin: const Offset(0.95, 0.95)),
                  const SizedBox(height: 24),

                  // Options
                  ...options.asMap().entries.map((entry) {
                    final idx = entry.key;
                    final option = entry.value;
                    final isSelected = selectedAnswers[currentIndex] == option;

                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Material(
                        color: isSelected
                            ? Theme.of(context)
                                .colorScheme
                                .primary
                                .withAlpha(30)
                            : Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                        child: InkWell(
                          onTap: () => _selectAnswer(option),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: isSelected
                                    ? Theme.of(context).colorScheme.primary
                                    : Colors.grey.withAlpha(76),
                                width: isSelected ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Container(
                                  width: 32,
                                  height: 32,
                                  decoration: BoxDecoration(
                                    color: isSelected
                                        ? Theme.of(context).colorScheme.primary
                                        : Colors.grey.withAlpha(50),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: Center(
                                    child: Text(
                                      String.fromCharCode(
                                          65 + idx), // A, B, C, D
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: isSelected
                                            ? Colors.white
                                            : Colors.grey[700],
                                      ),
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    option,
                                    style: TextStyle(
                                      fontWeight: isSelected
                                          ? FontWeight.bold
                                          : FontWeight.normal,
                                    ),
                                  ),
                                ),
                                if (isSelected)
                                  Icon(
                                    Icons.check_circle,
                                    color:
                                        Theme.of(context).colorScheme.primary,
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ).animate().fadeIn(delay: (idx * 50).ms).slideX(begin: 0.1);
                  }),
                ],
              ),
            ),
          ),

          // Navigation buttons
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  if (currentIndex > 0)
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _prevQuestion,
                        icon: const Icon(Icons.arrow_back),
                        label: const Text('Trước'),
                      ),
                    ),
                  if (currentIndex > 0) const SizedBox(width: 12),
                  Expanded(
                    flex: 2,
                    child: currentIndex < questions.length - 1
                        ? ElevatedButton.icon(
                            onPressed: _nextQuestion,
                            icon: const Icon(Icons.arrow_forward),
                            label: const Text('Tiếp'),
                          )
                        : ElevatedButton.icon(
                            onPressed: isSubmitting ? null : _submitExam,
                            icon: isSubmitting
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                        strokeWidth: 2),
                                  )
                                : const Icon(Icons.send),
                            label: const Text('Nộp bài'),
                            style: ElevatedButton.styleFrom(
                              backgroundColor: Colors.green,
                            ),
                          ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
