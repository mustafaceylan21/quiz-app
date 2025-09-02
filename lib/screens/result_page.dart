import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ResultPage extends StatefulWidget {
  final int correctAnswers;
  final int totalQuestions;

  const ResultPage({
    super.key,
    required this.correctAnswers,
    required this.totalQuestions,
  });

  @override
  State<ResultPage> createState() => _ResultPageState();
}

class _ResultPageState extends State<ResultPage> {
  Future<void> _saveAndNavigate() async {
    final prefs = await SharedPreferences.getInstance();
    final scores = prefs.getStringList('quiz_scores') ?? [];
    
    final DateTime now = DateTime.now();
    final String formattedDate = 
      "${now.day.toString().padLeft(2, '0')}/${now.month.toString().padLeft(2, '0')}/${now.year.toString().substring(2)} - " +
      "${now.hour.toString().padLeft(2, '0')}:${now.minute.toString().padLeft(2, '0')}:${now.second.toString().padLeft(2, '0')}";
    final newScore = '${widget.correctAnswers}/${widget.totalQuestions} - $formattedDate';
    
    scores.add(newScore);

    if (scores.length > 5) {
      scores.removeAt(0);
    }

    await prefs.setStringList('quiz_scores', scores);

    if (mounted) {
      Navigator.popUntil(context, (route) => route.isFirst);
    }
  }

  @override
  Widget build(BuildContext context) {
    final double scorePercentage = (widget.correctAnswers / widget.totalQuestions) * 100;

    return Scaffold(
      backgroundColor: Colors.blue[50],
      appBar: AppBar(
        title: const Text('Sonuçlar', style: TextStyle(color: Colors.blue)),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
        automaticallyImplyLeading: false,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text(
                'Sınav Bitti!',
                style: TextStyle(fontSize: 36, fontWeight: FontWeight.bold, color: Colors.blue),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 30),
              Card(
                elevation: 5,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 30),
                  child: Column(
                    children: [
                      _buildScoreIcon(scorePercentage),
                      const SizedBox(height: 20),
                      Text(
                        'Skorunuz: ${widget.correctAnswers} / ${widget.totalQuestions}',
                        style: const TextStyle(fontSize: 28, fontWeight: FontWeight.bold, color: Colors.black87),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        'Yüzde: %${scorePercentage.toStringAsFixed(0)}',
                        style: TextStyle(
                          fontSize: 22,
                          color: _getScoreColor(scorePercentage),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 40),
              ElevatedButton(
                onPressed: _saveAndNavigate,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 40, vertical: 15),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
                  backgroundColor: Colors.blue,
                  foregroundColor: Colors.white,
                  elevation: 5,
                ),
                child: const Text('Ana Sayfaya Dön', style: TextStyle(fontSize: 18)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildScoreIcon(double percentage) {
    IconData iconData;
    Color color;
    if (percentage >= 80) {
      iconData = Icons.emoji_events;
      color = Colors.amber;
    } else if (percentage >= 50) {
      iconData = Icons.sentiment_satisfied;
      color = Colors.green;
    } else {
      iconData = Icons.sentiment_dissatisfied;
      color = Colors.red;
    }

    return Icon(
      iconData,
      size: 80,
      color: color,
    );
  }

  Color _getScoreColor(double percentage) {
    if (percentage >= 80) {
      return Colors.amber;
    } else if (percentage >= 50) {
      return Colors.green;
    } else {
      return Colors.red;
    }
  }
}