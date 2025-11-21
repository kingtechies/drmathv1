import 'dart:math';

enum Difficulty { easy, medium, hard, extreme }

class MathQuestion {
  final String question;
  final List<dynamic> options;
  final dynamic answer;
  final int level;
  final int subLevel;
  final Difficulty difficulty;

  MathQuestion({
    required this.question,
    required this.options,
    required this.answer,
    required this.level,
    required this.subLevel,
    required this.difficulty,
  });

  Map<String, dynamic> toJson() => {
        "question": question,
        "options": options,
        "answer": answer,
        "level": level,
        "sub_level": subLevel,
        "difficulty": difficulty.name,
      };
}

class MathGenerator {
  final Random _rand = Random();

  MathQuestion generateQuestion(int level, int subLevel, {bool beastMode = false}) {
    Difficulty difficulty = _getDifficulty(level, subLevel, beastMode);

    if (beastMode) {
      return _generateBeastQuestion(level, subLevel, difficulty);
    }
    switch (level) {
      case 1:
        return _generateAdditionSubtraction(subLevel, level, difficulty);
      case 2:
        return _generateMultiplicationDivision(subLevel, level, difficulty);
      case 3:
        return _generateFractionDecimal(subLevel, level, difficulty);
      case 4:
        return _generateAlgebra(subLevel, level, difficulty);
      case 5:
        return _generateGeometry(subLevel, level, difficulty);
      case 6:
        return _generateExponentRoot(subLevel, level, difficulty);
      case 7:
        return _generateWordProblem(subLevel, level, difficulty);
      case 8:
        return _generateProbability(subLevel, level, difficulty);
      case 9:
        return _generateTrigonometry(subLevel, level, difficulty);
      case 10:
        return _generateAdvancedAlgebraCalculus(subLevel, level, difficulty);
      case 11:
        return _generateAdvancedGeometryTrig(subLevel, level, difficulty);
      case 12:
        return _generateMixed(subLevel, level, difficulty);
      default:
        throw Exception("Invalid level: $level");
    }
  }

  Difficulty _getDifficulty(int level, int subLevel, bool beastMode) {
    if (beastMode) return Difficulty.extreme;
    if (level <= 3) {
      if (subLevel < 333) return Difficulty.easy;
      if (subLevel < 666) return Difficulty.medium;
      return Difficulty.hard;
    } else if (level <= 8) {
      if (subLevel < 333) return Difficulty.medium;
      if (subLevel < 666) return Difficulty.hard;
      return Difficulty.hard;
    } else if (level <= 12) {
      if (subLevel < 333) return Difficulty.hard;
      if (subLevel < 666) return Difficulty.hard;
      return Difficulty.extreme;
    }
    return Difficulty.hard;
  }

  MathQuestion _generateAdditionSubtraction(int subLevel, int level, Difficulty difficulty) {
    int min = difficulty == Difficulty.easy ? 1 : (difficulty == Difficulty.medium ? 10 : 50);
    int max = difficulty == Difficulty.easy ? 9 : (difficulty == Difficulty.medium ? 99 : 999);

    bool add = _rand.nextBool();
    int a = _rand.nextInt(max - min + 1) + min;
    int b = _rand.nextInt(max - min + 1) + min;

    String question = add ? "What is $a + $b?" : "What is $a - $b?";
    int answer = add ? a + b : a - b;
    List<int> options = _generateOptions(answer, (answer - 10).clamp(min, answer + 10), (answer + 10).clamp(min, answer + 10));

    return MathQuestion(
      question: question,
      options: options,
      answer: answer,
      level: level,
      subLevel: subLevel,
      difficulty: difficulty,
    );
  }

  MathQuestion _generateMultiplicationDivision(int subLevel, int level, Difficulty difficulty) {
    int min = difficulty == Difficulty.easy ? 2 : (difficulty == Difficulty.medium ? 10 : 20);
    int max = difficulty == Difficulty.easy ? 9 : (difficulty == Difficulty.medium ? 99 : 999);

    bool mult = _rand.nextBool();
    int a = _rand.nextInt(max - min + 1) + min;
    int b = _rand.nextInt(max - min + 1) + min;
    if (mult) {
      String question = "What is $a × $b?";
      int answer = a * b;
      List<int> options = _generateOptions(answer, (answer * 0.8).round(), (answer * 1.2).round());
      return MathQuestion(
        question: question,
        options: options,
        answer: answer,
        level: level,
        subLevel: subLevel,
        difficulty: difficulty,
      );
    } else {
      int product = a * b;
      String question = "What is $product ÷ $a?";
      int answer = b;
      List<int> options = _generateOptions(answer, (answer - 5).clamp(1, answer + 5), (answer + 5).clamp(1, answer + 5));
      return MathQuestion(
        question: question,
        options: options,
        answer: answer,
        level: level,
        subLevel: subLevel,
        difficulty: difficulty,
      );
    }
  }

  MathQuestion _generateFractionDecimal(int subLevel, int level, Difficulty difficulty) {
    int num = _rand.nextInt(9) + 1;
    int den = _rand.nextInt(9) + 1;
    bool showDecimal = _rand.nextBool();
    String question;
    dynamic answer;
    if (showDecimal) {
      question = "What is $num ÷ $den as a decimal?";
      answer = double.parse((num / den).toStringAsFixed(2));
      List<double> options = _generateOptions(answer, answer - 0.2, answer + 0.2)
          .map((e) => double.parse(e.toStringAsFixed(2)))
          .toList();
      return MathQuestion(
        question: question,
        options: options,
        answer: answer,
        level: level,
        subLevel: subLevel,
        difficulty: difficulty,
      );
    } else {
      question = "Simplify the fraction $num/$den.";
      int gcd = _gcd(num, den);
      String answerStr = "${num ~/ gcd}/${den ~/ gcd}";
      List<String> options = [
        answerStr,
        "${num}/${den}",
        "${(num + 1) ~/ gcd}/${(den + 1) ~/ gcd}",
        "${(num - 1).clamp(1, 9) ~/ gcd}/${(den - 1).clamp(1, 9) ~/ gcd}"
      ];
      options.shuffle(_rand);
      return MathQuestion(
        question: question,
        options: options,
        answer: answerStr,
        level: level,
        subLevel: subLevel,
        difficulty: difficulty,
      );
    }
  }

  MathQuestion _generateAlgebra(int subLevel, int level, Difficulty difficulty) {
    int x = _rand.nextInt(20) + 1;
    int a = _rand.nextInt(10) + 1;
    int b = _rand.nextInt(50) + 1;
    String question = "Solve for x: $a x + ${b} = ${a * x + b}";
    int answer = x;
    List<int> options = _generateOptions(answer, answer - 3, answer + 3);
    return MathQuestion(
      question: question,
      options: options,
      answer: answer,
      level: level,
      subLevel: subLevel,
      difficulty: difficulty,
    );
  }

  MathQuestion _generateGeometry(int subLevel, int level, Difficulty difficulty) {
    int shape = _rand.nextInt(3); // 0: triangle, 1: rectangle, 2: circle
    switch (shape) {
      case 0:
        int base = _rand.nextInt(20) + 1;
        int height = _rand.nextInt(20) + 1;
        String question = "What is the area of a triangle with base $base and height $height?";
        double answer = (base * height) / 2;
        List<double> options = _generateOptions(answer, answer - 5, answer + 5)
            .map((e) => double.parse(e.toStringAsFixed(2)))
            .toList();
        return MathQuestion(
          question: question,
          options: options,
          answer: double.parse(answer.toStringAsFixed(2)),
          level: level,
          subLevel: subLevel,
          difficulty: difficulty,
        );
      case 1:
        int length = _rand.nextInt(20) + 1;
        int width = _rand.nextInt(20) + 1;
        String question =
            "What is the perimeter of a rectangle with length $length and width $width?";
        int answer = 2 * (length + width);
        List<int> options = _generateOptions(answer, answer - 10, answer + 10);
        return MathQuestion(
          question: question,
          options: options,
          answer: answer,
          level: level,
          subLevel: subLevel,
          difficulty: difficulty,
        );
      case 2:
      default:
        int radius = _rand.nextInt(10) + 1;
        String question =
            "What is the area of a circle with radius $radius? (Use π ≈ 3.14)";
        double answer = double.parse((3.14 * radius * radius).toStringAsFixed(2));
        List<double> options = _generateOptions(answer, answer - 10, answer + 10)
            .map((e) => double.parse(e.toStringAsFixed(2)))
            .toList();
        return MathQuestion(
          question: question,
          options: options,
          answer: answer,
          level: level,
          subLevel: subLevel,
          difficulty: difficulty,
        );
    }
  }

  MathQuestion _generateExponentRoot(int subLevel, int level, Difficulty difficulty) {
    bool exp = _rand.nextBool();
    if (exp) {
      int base = _rand.nextInt(9) + 2;
      int power = _rand.nextInt(3) + 2;
      String question = "What is $base^$power?";
      int answer = pow(base, power).toInt();
      List<int> options = _generateOptions(answer, answer - 5, answer + 5);
      return MathQuestion(
        question: question,
        options: options,
        answer: answer,
        level: level,
        subLevel: subLevel,
        difficulty: difficulty,
      );
    } else {
      int num = _rand.nextInt(100) + 1;
      String question = "What is the square root of $num? (Round to nearest integer)";
      int answer = sqrt(num).round();
      List<int> options = _generateOptions(answer, answer - 3, answer + 3);
      return MathQuestion(
        question: question,
        options: options,
        answer: answer,
        level: level,
        subLevel: subLevel,
        difficulty: difficulty,
      );
    }
  }

  MathQuestion _generateWordProblem(int subLevel, int level, Difficulty difficulty) {
    List<String> names = ["Alex", "Sam", "Jamie", "Taylor", "Jordan"];
    String name = names[_rand.nextInt(names.length)];
    int apples = _rand.nextInt(20) + 5;
    int eat = _rand.nextInt(apples - 2) + 1;
    String question =
        "$name has $apples apples and eats $eat apples. How many apples are left?";
    int answer = apples - eat;
    List<int> options = _generateOptions(answer, answer - 3, answer + 3);
    return MathQuestion(
      question: question,
      options: options,
      answer: answer,
      level: level,
      subLevel: subLevel,
      difficulty: difficulty,
    );
  }

  MathQuestion _generateProbability(int subLevel, int level, Difficulty difficulty) {
    int total = _rand.nextInt(20) + 5;
    int red = _rand.nextInt(total - 1) + 1;
    String question = "A box contains $total balls, $red of which are red. What is the probability of picking a red ball?";
    double answer = double.parse((red / total).toStringAsFixed(2));
    List<double> options = _generateOptions(answer, answer - 0.15, answer + 0.15)
        .map((e) => double.parse(e.toStringAsFixed(2)))
        .toList();
    return MathQuestion(
      question: question,
      options: options,
      answer: answer,
      level: level,
      subLevel: subLevel,
      difficulty: difficulty,
    );
  }

  MathQuestion _generateTrigonometry(int subLevel, int level, Difficulty difficulty) {
    int angle = [0, 30, 45, 60, 90][_rand.nextInt(5)];
    String func = ["sin", "cos", "tan"][_rand.nextInt(3)];
    Map<String, Map<int, double>> table = {
      "sin": {0: 0, 30: 0.5, 45: 0.71, 60: 0.87, 90: 1.0},
      "cos": {0: 1.0, 30: 0.87, 45: 0.71, 60: 0.5, 90: 0.0},
      "tan": {0: 0, 30: 0.58, 45: 1.0, 60: 1.73, 90: double.infinity},
    };
    String question = "What is $func($angle°) ?";
    double answer = table[func]![angle] ?? 0.0;
    if (answer == double.infinity) {
      answer = 999999;
    }
    List<double> options = _generateOptions(answer, answer - 0.2, answer + 0.2)
        .map((e) => double.parse(e.toStringAsFixed(2)))
        .toList();
    return MathQuestion(
      question: question,
      options: options,
      answer: double.parse(answer.toStringAsFixed(2)),
      level: level,
      subLevel: subLevel,
      difficulty: difficulty,
    );
  }

  MathQuestion _generateAdvancedAlgebraCalculus(int subLevel, int level, Difficulty difficulty) {
    int coef = _rand.nextInt(5) + 1;
    int x = _rand.nextInt(10) + 1;
    int c = _rand.nextInt(20) + 1;
    String question = "What is the derivative of ${coef}x^2 + $c with respect to x?";
    String answer = "${2 * coef}x";
    List<String> options = [
      answer,
      "${coef}x",
      "${2 * coef}x + $c",
      "${coef}x^2"
    ];
    options.shuffle(_rand);
    return MathQuestion(
      question: question,
      options: options,
      answer: answer,
      level: level,
      subLevel: subLevel,
      difficulty: difficulty,
    );
  }

  MathQuestion _generateAdvancedGeometryTrig(int subLevel, int level, Difficulty difficulty) {
    int a = _rand.nextInt(100) + 1;
    int b = _rand.nextInt(100) + 1;
    String question = "Given a right triangle with sides $a and $b, what is the length of the hypotenuse?";
    double answer = double.parse(sqrt(a * a + b * b).toStringAsFixed(2));
    List<double> options = _generateOptions(answer, answer - 10, answer + 10)
        .map((e) => double.parse(e.toStringAsFixed(2)))
        .toList();
    return MathQuestion(
      question: question,
      options: options,
      answer: answer,
      level: level,
      subLevel: subLevel,
      difficulty: difficulty,
    );
  }

  MathQuestion _generateMixed(int subLevel, int level, Difficulty difficulty) {
    int type = _rand.nextInt(11) + 1;
    switch (type) {
      case 1:
        return _generateAdditionSubtraction(subLevel, level, difficulty);
      case 2:
        return _generateMultiplicationDivision(subLevel, level, difficulty);
      case 3:
        return _generateFractionDecimal(subLevel, level, difficulty);
      case 4:
        return _generateAlgebra(subLevel, level, difficulty);
      case 5:
        return _generateGeometry(subLevel, level, difficulty);
      case 6:
        return _generateExponentRoot(subLevel, level, difficulty);
      case 7:
        return _generateWordProblem(subLevel, level, difficulty);
      case 8:
        return _generateProbability(subLevel, level, difficulty);
      case 9:
        return _generateTrigonometry(subLevel, level, difficulty);
      case 10:
        return _generateAdvancedAlgebraCalculus(subLevel, level, difficulty);
      case 11:
      default:
        return _generateAdvancedGeometryTrig(subLevel, level, difficulty);
    }
  }

  MathQuestion _generateBeastQuestion(int beastLevel, int beastSubLevel, Difficulty difficulty) {
    // Beast mode: randomly mixes and increases difficulty for all topics.
    int type = _rand.nextInt(12) + 1;
    switch (type) {
      case 1:
        return _generateAdditionSubtraction(beastSubLevel, beastLevel, Difficulty.extreme);
      case 2:
        return _generateMultiplicationDivision(beastSubLevel, beastLevel, Difficulty.extreme);
      case 3:
        return _generateFractionDecimal(beastSubLevel, beastLevel, Difficulty.extreme);
      case 4:
        return _generateAlgebra(beastSubLevel, beastLevel, Difficulty.extreme);
      case 5:
        return _generateGeometry(beastSubLevel, beastLevel, Difficulty.extreme);
      case 6:
        return _generateExponentRoot(beastSubLevel, beastLevel, Difficulty.extreme);
      case 7:
        return _generateWordProblem(beastSubLevel, beastLevel, Difficulty.extreme);
      case 8:
        return _generateProbability(beastSubLevel, beastLevel, Difficulty.extreme);
      case 9:
        return _generateTrigonometry(beastSubLevel, beastLevel, Difficulty.extreme);
      case 10:
        return _generateAdvancedAlgebraCalculus(beastSubLevel, beastLevel, Difficulty.extreme);
      case 11:
        return _generateAdvancedGeometryTrig(beastSubLevel, beastLevel, Difficulty.extreme);
      case 12:
      default:
        return _generateMixed(beastSubLevel, beastLevel, Difficulty.extreme);
    }
  }

  List<T> _generateOptions<T extends num>(T answer, num min, num max) {
    Set<T> opts = {answer};
    while (opts.length < 4) {
      num delta = (_rand.nextDouble() * (max - min)) + min;
      T opt;
      if (answer is int) {
        opt = delta.round() as T;
      } else {
        opt = double.parse(delta.toStringAsFixed(2)) as T;
      }
      if (opt != answer) opts.add(opt);
    }
    List<T> optList = opts.toList();
    optList.shuffle(_rand);
    return optList;
  }

  int _gcd(int a, int b) {
    if (b == 0) return a;
    return _gcd(b, a % b);
  }

  /// Generate a batch of questions (e.g., 9 for standard, 1,000,000 for beast mode)
  List<MathQuestion> generateQuestionsBatch(int level, int subLevel,
      {bool beastMode = false, int count = 9}) {
    return List.generate(count, (i) => generateQuestion(level, subLevel, beastMode: beastMode));
  }
}