class QuizQuestion {
  const QuizQuestion({
    required this.id,
    required this.questionText,
    required this.options,
    required this.correctAnswer,
    this.level = 1,
  });

  final int id;
  final int level;
  final String questionText;
  final List<String> options;
  final String correctAnswer;

  factory QuizQuestion.fromJson(Map<String, dynamic> json) {
    final rawOptions = json['options'];
    final parsedOptions = rawOptions is List
        ? rawOptions.map((e) => e.toString()).toList()
        : <String>[];

    return QuizQuestion(
      id: (json['id'] as num?)?.toInt() ?? 0,
      level: (json['level'] as num?)?.toInt() ?? 1,
      questionText: (json['question_text'] ?? json['questionText'] ?? '').toString(),
      options: parsedOptions,
      correctAnswer: (json['correct_answer'] ?? json['correctAnswer'] ?? '').toString(),
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'level': level,
        'question_text': questionText,
        'options': options,
        'correct_answer': correctAnswer,
      };
}
