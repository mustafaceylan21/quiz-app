import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'dart:convert';
import 'dart:math';
import 'dart:async'; 

import '../models/question.dart';
import 'package:quiz_app/screens/result_page.dart';

class QuizPage extends StatefulWidget {
  const QuizPage({super.key});

  @override
  State<QuizPage> createState() => _QuizPageState();
}

class _QuizPageState extends State<QuizPage> {
  List<Question> _questions = [];
  int _currentQuestionIndex = 0;
  int _correctAnswers = 0;
  bool _isLoading = true;
  bool _hasAnswered = false;
  
  final int _maxTimeInSecondsPerQuestion = 15;
  late int _currentTime;
  late Timer _questionTimer;

  final int _maxQuizTimeInSeconds = 70;
  late int _remainingQuizTime;
  late Timer _quizTimer;

  bool _timeHasRunOut = false;

  @override
  void initState() {
    super.initState();
    _currentQuestionIndex = 0;
    _correctAnswers = 0;
    _hasAnswered = false;
    _loadQuestions();
  }

  void _startQuestionTimer() {
    _currentTime = _maxTimeInSecondsPerQuestion;
    if (mounted) {
      _questionTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
        setState(() {
          if (_currentTime > 0) {
            _currentTime--;
          } else {
            _questionTimer.cancel();
            _nextQuestion();
          }
        });
      });
    }
  }

  void _stopQuestionTimer() {
    _questionTimer.cancel();
  }

  void _startQuizTimer() {
    _remainingQuizTime = _maxQuizTimeInSeconds;
    _quizTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        if (_remainingQuizTime > 0) {
          _remainingQuizTime--;
        } else {
          _endQuizEarly();
        }
      });
    });
  }

  void _endQuizEarly() {
    _stopQuestionTimer();
    _quizTimer.cancel();

    setState(() {
      _timeHasRunOut = true;
    });

    Future.delayed(const Duration(seconds: 2), () {
      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(
            builder: (context) => ResultPage(
              correctAnswers: _correctAnswers,
              totalQuestions: _questions.length,
            ),
          ),
        );
      }
    });
  }

  Future<void> _loadQuestions() async {
    final String jsonString = await rootBundle.loadString('assets/questions.json');
    final List<dynamic> jsonList = json.decode(jsonString);

    final List<Question> allQuestions = jsonList.map((json) => Question.fromJson(json)).toList();

    final random = Random();
    allQuestions.shuffle(random);
    
    _questions = allQuestions.take(5).toList();

    setState(() {
      _isLoading = false;
    });

    _startQuestionTimer();
    _startQuizTimer();
  }

  void _answerQuestion(int selectedIndex) {
    if (_hasAnswered) return;

    _stopQuestionTimer();

    setState(() {
      _hasAnswered = true;
      if (_questions[_currentQuestionIndex].correctAnswerIndex == selectedIndex) {
        _correctAnswers++;
      }
    });

    Future.delayed(const Duration(milliseconds: 500), () {
      _nextQuestion();
    });
  }

  void _nextQuestion() {
    if (_currentQuestionIndex < _questions.length - 1) {
      setState(() {
        _currentQuestionIndex++;
        _hasAnswered = false;
      });
      _startQuestionTimer();
    } else {
      _quizTimer.cancel();
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (context) => ResultPage(
            correctAnswers: _correctAnswers,
            totalQuestions: _questions.length,
          ),
        ),
      );
    }
  }

  @override
  void dispose() {
    _questionTimer.cancel();
    _quizTimer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (_timeHasRunOut) {
      return Scaffold(
        backgroundColor: Colors.blue[50],
        appBar: AppBar(
          title: const Text('Quiz'),
          backgroundColor: Colors.transparent,
          elevation: 0,
        ),
        body: const Center(
          child: Text(
            'Süreniz Doldu!',
            style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.red),
            textAlign: TextAlign.center,
          ),
        ),
      );
    }

    return Scaffold(
      backgroundColor: Colors.blue[50], 
      appBar: AppBar(
        title: const Text('Quiz', style: TextStyle(color: Colors.blue)),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          children: <Widget>[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildTimerCard(
                  'Sınav Süresi',
                  '$_remainingQuizTime s',
                  _remainingQuizTime <= 10 ? Colors.red : Colors.green,
                ),
                _buildTimerCard(
                  'Soru Süresi',
                  '$_currentTime s',
                  _currentTime <= 5 ? Colors.red : Colors.green,
                ),
              ],
            ),
            const SizedBox(height: 20),
            Card(
              elevation: 4,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    Text(
                      'Soru ${_currentQuestionIndex + 1} / ${_questions.length}',
                      style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.blue),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 10),
                    Text(
                      _questions[_currentQuestionIndex].questionText,
                      style: const TextStyle(fontSize: 18),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 30),
            Expanded(
              child: ListView.builder(
                itemCount: _questions[_currentQuestionIndex].options.length,
                itemBuilder: (context, index) {
                  final option = _questions[_currentQuestionIndex].options[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    child: ElevatedButton(
                      onPressed: _hasAnswered ? null : () => _answerQuestion(index),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
                        backgroundColor: Colors.white,
                        foregroundColor: Colors.black,
                        elevation: 3,
                      ),
                      child: Text(option, style: const TextStyle(fontSize: 16)),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTimerCard(String title, String time, Color color) {
    return Card(
      elevation: 4,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        width: MediaQuery.of(context).size.width / 2.5,
        child: Column(
          children: [
            Text(title, style: const TextStyle(fontSize: 16, color: Colors.blue)),
            const SizedBox(height: 5),
            Text(time, style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color)),
          ],
        ),
      ),
    );
  }
}