import '../models/quiz_question.dart';

class QuizRepository {
  QuizRepository._();

  static String getLevelName(int level) {
    switch (level) {
      case 1:
        return 'Easy';
      case 2:
        return 'Medium';
      case 3:
        return 'Hard';
      default:
        return 'Easy';
    }
  }

  /// Easy (1) = 15s, Medium (2) = 13s, Hard (3) = 10s
  static int getLevelDuration(int level) {
    switch (level) {
      case 1:
        return 15;
      case 2:
        return 13;
      case 3:
        return 10;
      default:
        return 15;
    }
  }

  static List<QuizQuestion> getQuestionsByLevel(int level) {
    switch (level) {
      case 1:
        return _level1Questions;
      case 2:
        return _level2Questions;
      case 3:
        return _level3Questions;
      default:
        return _level1Questions;
    }
  }

  static const List<QuizQuestion> _level1Questions = [
    QuizQuestion(id: 1, level: 1, questionText: '5 + 3 = ?', options: ['7', '8', '9', '10'], correctAnswer: '8'),
    QuizQuestion(id: 2, level: 1, questionText: '10 + 5 = ?', options: ['10', '15', '20', '25'], correctAnswer: '15'),
    QuizQuestion(id: 3, level: 1, questionText: '12 - 4 = ?', options: ['6', '8', '10', '16'], correctAnswer: '8'),
    QuizQuestion(id: 4, level: 1, questionText: '7 + 6 = ?', options: ['11', '12', '13', '14'], correctAnswer: '13'),
    QuizQuestion(id: 5, level: 1, questionText: '15 - 7 = ?', options: ['7', '8', '9', '10'], correctAnswer: '8'),
    QuizQuestion(id: 6, level: 1, questionText: '9 + 9 = ?', options: ['16', '17', '18', '19'], correctAnswer: '18'),
    QuizQuestion(id: 7, level: 1, questionText: '20 - 8 = ?', options: ['11', '12', '13', '14'], correctAnswer: '12'),
    QuizQuestion(id: 8, level: 1, questionText: '14 + 6 = ?', options: ['18', '19', '20', '22'], correctAnswer: '20'),
    QuizQuestion(id: 9, level: 1, questionText: '18 - 9 = ?', options: ['9', '10', '11', '12'], correctAnswer: '9'),
    QuizQuestion(id: 10, level: 1, questionText: '11 + 7 = ?', options: ['16', '17', '18', '19'], correctAnswer: '18'),
    QuizQuestion(id: 11, level: 1, questionText: '13 - 5 = ?', options: ['7', '8', '9', '10'], correctAnswer: '8'),
    QuizQuestion(id: 12, level: 1, questionText: '16 + 4 = ?', options: ['18', '19', '20', '22'], correctAnswer: '20'),
    QuizQuestion(id: 13, level: 1, questionText: '25 - 10 = ?', options: ['5', '10', '15', '20'], correctAnswer: '15'),
    QuizQuestion(id: 14, level: 1, questionText: '8 + 7 = ?', options: ['13', '14', '15', '16'], correctAnswer: '15'),
    QuizQuestion(id: 15, level: 1, questionText: '30 - 12 = ?', options: ['16', '18', '20', '22'], correctAnswer: '18'),
  ];

  static const List<QuizQuestion> _level2Questions = [
    QuizQuestion(id: 1, level: 2, questionText: '4 × 3 = ?', options: ['10', '12', '14', '16'], correctAnswer: '12'),
    QuizQuestion(id: 2, level: 2, questionText: '15 ÷ 3 = ?', options: ['3', '4', '5', '6'], correctAnswer: '5'),
    QuizQuestion(id: 3, level: 2, questionText: '6 × 5 = ?', options: ['25', '30', '35', '40'], correctAnswer: '30'),
    QuizQuestion(id: 4, level: 2, questionText: '24 ÷ 4 = ?', options: ['4', '5', '6', '8'], correctAnswer: '6'),
    QuizQuestion(id: 5, level: 2, questionText: '7 × 4 = ?', options: ['24', '26', '28', '30'], correctAnswer: '28'),
    QuizQuestion(id: 6, level: 2, questionText: '36 ÷ 6 = ?', options: ['4', '5', '6', '7'], correctAnswer: '6'),
    QuizQuestion(id: 7, level: 2, questionText: '8 × 3 = ?', options: ['21', '24', '27', '30'], correctAnswer: '24'),
    QuizQuestion(id: 8, level: 2, questionText: '40 ÷ 5 = ?', options: ['6', '7', '8', '9'], correctAnswer: '8'),
    QuizQuestion(id: 9, level: 2, questionText: '9 × 4 = ?', options: ['32', '34', '36', '38'], correctAnswer: '36'),
    QuizQuestion(id: 10, level: 2, questionText: '48 ÷ 8 = ?', options: ['5', '6', '7', '8'], correctAnswer: '6'),
    QuizQuestion(id: 11, level: 2, questionText: '7 × 7 = ?', options: ['42', '47', '49', '56'], correctAnswer: '49'),
    QuizQuestion(id: 12, level: 2, questionText: '63 ÷ 9 = ?', options: ['7', '8', '9', '10'], correctAnswer: '7'),
    QuizQuestion(id: 13, level: 2, questionText: '8 × 6 = ?', options: ['42', '46', '48', '54'], correctAnswer: '48'),
    QuizQuestion(id: 14, level: 2, questionText: '56 ÷ 7 = ?', options: ['6', '7', '8', '9'], correctAnswer: '8'),
    QuizQuestion(id: 15, level: 2, questionText: '9 × 6 = ?', options: ['45', '54', '63', '72'], correctAnswer: '54'),
  ];

  static const List<QuizQuestion> _level3Questions = [
    QuizQuestion(id: 1, level: 3, questionText: '12 × 4 = ?', options: ['44', '46', '48', '52'], correctAnswer: '48'),
    QuizQuestion(id: 2, level: 3, questionText: '75 ÷ 5 = ?', options: ['12', '15', '18', '20'], correctAnswer: '15'),
    QuizQuestion(id: 3, level: 3, questionText: '15 × 6 = ?', options: ['75', '80', '90', '100'], correctAnswer: '90'),
    QuizQuestion(id: 4, level: 3, questionText: '96 ÷ 8 = ?', options: ['11', '12', '13', '14'], correctAnswer: '12'),
    QuizQuestion(id: 5, level: 3, questionText: '14 × 5 = ?', options: ['60', '65', '70', '75'], correctAnswer: '70'),
    QuizQuestion(id: 6, level: 3, questionText: '108 ÷ 9 = ?', options: ['11', '12', '13', '14'], correctAnswer: '12'),
    QuizQuestion(id: 7, level: 3, questionText: '18 × 3 = ?', options: ['48', '52', '54', '56'], correctAnswer: '54'),
    QuizQuestion(id: 8, level: 3, questionText: '120 ÷ 6 = ?', options: ['15', '20', '25', '30'], correctAnswer: '20'),
    QuizQuestion(id: 9, level: 3, questionText: '25 × 4 = ?', options: ['75', '100', '125', '150'], correctAnswer: '100'),
    QuizQuestion(id: 10, level: 3, questionText: '144 ÷ 12 = ?', options: ['10', '11', '12', '14'], correctAnswer: '12'),
    QuizQuestion(id: 11, level: 3, questionText: '16 × 5 = ?', options: ['70', '75', '80', '85'], correctAnswer: '80'),
    QuizQuestion(id: 12, level: 3, questionText: '135 ÷ 9 = ?', options: ['13', '15', '17', '19'], correctAnswer: '15'),
    QuizQuestion(id: 13, level: 3, questionText: '22 × 3 = ?', options: ['62', '64', '66', '68'], correctAnswer: '66'),
    QuizQuestion(id: 14, level: 3, questionText: '150 ÷ 25 = ?', options: ['4', '5', '6', '7'], correctAnswer: '6'),
    QuizQuestion(id: 15, level: 3, questionText: '30 × 4 = ?', options: ['100', '110', '120', '130'], correctAnswer: '120'),
  ];
}
