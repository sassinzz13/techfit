/// IT / Programming quiz questions shown during workouts.
///
/// When a user reaches their rep target, a random question is picked and
/// displayed with a countdown timer. A correct answer completes the workout;
/// a wrong answer (or timeout) adds penalty reps.
library;

import 'dart:math';

// ---------------------------------------------------------------------------
// Question Model
// ---------------------------------------------------------------------------

class WorkoutQuizQuestion {
  /// Unique id so we can track which questions have been used in a session.
  final int id;

  /// The question text.
  final String question;

  /// Four answer choices.
  final List<String> options;

  /// Index (0-3) of the correct option.
  final int correctIndex;

  const WorkoutQuizQuestion({
    required this.id,
    required this.question,
    required this.options,
    required this.correctIndex,
  });
}

// ---------------------------------------------------------------------------
// Question Bank – IT / Programming / CS fundamentals
// ---------------------------------------------------------------------------

class WorkoutQuizBank {
  WorkoutQuizBank._();

  static const List<WorkoutQuizQuestion> _questions = [
    // ---- Programming Basics ------------------------------------------------
    WorkoutQuizQuestion(
      id: 1,
      question: 'What does the "void" keyword mean in most languages?',
      options: [
        'The function returns nothing',
        'The function is private',
        'The function takes no parameters',
        'The function runs asynchronously',
      ],
      correctIndex: 0,
    ),
    WorkoutQuizQuestion(
      id: 2,
      question: 'What is a "for loop" used for?',
      options: [
        'Defining a class',
        'Repeating code a set number of times',
        'Handling errors',
        'Declaring variables',
      ],
      correctIndex: 1,
    ),
    WorkoutQuizQuestion(
      id: 3,
      question: 'Which data structure uses FIFO (First In, First Out)?',
      options: ['Stack', 'Queue', 'Tree', 'Hash Map'],
      correctIndex: 1,
    ),
    WorkoutQuizQuestion(
      id: 4,
      question: 'What does API stand for?',
      options: [
        'Application Programming Interface',
        'Advanced Program Interaction',
        'Automated Process Integration',
        'Application Protocol Index',
      ],
      correctIndex: 0,
    ),
    WorkoutQuizQuestion(
      id: 5,
      question: 'What is the time complexity of binary search?',
      options: ['O(n)', 'O(n²)', 'O(log n)', 'O(1)'],
      correctIndex: 2,
    ),

    // ---- Functions & OOP ---------------------------------------------------
    WorkoutQuizQuestion(
      id: 6,
      question: 'What does a "constructor" do in OOP?',
      options: [
        'Destroys an object',
        'Initialises a new object instance',
        'Defines a loop',
        'Imports a library',
      ],
      correctIndex: 1,
    ),
    WorkoutQuizQuestion(
      id: 7,
      question: 'What is "inheritance" in OOP?',
      options: [
        'Hiding data inside a class',
        'A class inheriting properties from another class',
        'Converting types automatically',
        'Running code in parallel',
      ],
      correctIndex: 1,
    ),
    WorkoutQuizQuestion(
      id: 8,
      question: 'What does the "return" keyword do?',
      options: [
        'Prints output to the console',
        'Exits the function and gives back a value',
        'Starts a new thread',
        'Imports a module',
      ],
      correctIndex: 1,
    ),
    WorkoutQuizQuestion(
      id: 9,
      question: 'Which keyword is used to handle exceptions in Dart?',
      options: ['catch', 'handle', 'rescue', 'grab'],
      correctIndex: 0,
    ),
    WorkoutQuizQuestion(
      id: 10,
      question: 'What is a "boolean" variable?',
      options: [
        'A variable that holds text',
        'A variable that is true or false',
        'A variable that holds decimals',
        'A variable that holds a list',
      ],
      correctIndex: 1,
    ),

    // ---- Web / Networking ---------------------------------------------------
    WorkoutQuizQuestion(
      id: 11,
      question: 'What does HTTP stand for?',
      options: [
        'HyperText Transfer Protocol',
        'High Tech Transfer Program',
        'Huge Text Transfer Package',
        'Home Terminal Transfer Protocol',
      ],
      correctIndex: 0,
    ),
    WorkoutQuizQuestion(
      id: 12,
      question: 'What HTTP status code means "Not Found"?',
      options: ['200', '301', '404', '500'],
      correctIndex: 2,
    ),
    WorkoutQuizQuestion(
      id: 13,
      question: 'What does SQL stand for?',
      options: [
        'Structured Query Language',
        'Simple Question Logic',
        'System Quality Level',
        'Sorted Query List',
      ],
      correctIndex: 0,
    ),
    WorkoutQuizQuestion(
      id: 14,
      question: 'What does CSS stand for?',
      options: [
        'Computer Style Sheets',
        'Cascading Style Sheets',
        'Creative Style System',
        'Coded Style Syntax',
      ],
      correctIndex: 1,
    ),
    WorkoutQuizQuestion(
      id: 15,
      question: 'What is the purpose of a "firewall"?',
      options: [
        'To speed up the internet',
        'To filter and block unauthorised network traffic',
        'To compress files',
        'To manage databases',
      ],
      correctIndex: 1,
    ),

    // ---- Data Structures & Algorithms ---------------------------------------
    WorkoutQuizQuestion(
      id: 16,
      question: 'Which data structure uses LIFO (Last In, First Out)?',
      options: ['Queue', 'Array', 'Stack', 'Linked List'],
      correctIndex: 2,
    ),
    WorkoutQuizQuestion(
      id: 17,
      question: 'What does "recursion" mean in programming?',
      options: [
        'A loop that counts backwards',
        'A function that calls itself',
        'A variable that updates itself',
        'An error that repeats',
      ],
      correctIndex: 1,
    ),
    WorkoutQuizQuestion(
      id: 18,
      question: 'What is "Big O notation" used for?',
      options: [
        'Measuring screen resolution',
        'Describing algorithm efficiency',
        'Naming variables',
        'Formatting strings',
      ],
      correctIndex: 1,
    ),
    WorkoutQuizQuestion(
      id: 19,
      question: 'What is a "null" value?',
      options: [
        'A very large number',
        'An empty string',
        'The absence of any value',
        'A negative number',
      ],
      correctIndex: 2,
    ),
    WorkoutQuizQuestion(
      id: 20,
      question: 'What does "IDE" stand for?',
      options: [
        'Integrated Development Environment',
        'Internal Data Engine',
        'Internet Development Extension',
        'Indexed Database Entry',
      ],
      correctIndex: 0,
    ),

    // ---- Flutter / Dart Specific --------------------------------------------
    WorkoutQuizQuestion(
      id: 21,
      question: 'In Flutter, what is a "Widget"?',
      options: [
        'A database table',
        'A UI building block',
        'A network request',
        'A file format',
      ],
      correctIndex: 1,
    ),
    WorkoutQuizQuestion(
      id: 22,
      question: 'What is the difference between "final" and "const" in Dart?',
      options: [
        'There is no difference',
        'final is set at runtime, const at compile time',
        'const is mutable, final is not',
        'final is only for strings',
      ],
      correctIndex: 1,
    ),
    WorkoutQuizQuestion(
      id: 23,
      question: 'What does "setState()" do in Flutter?',
      options: [
        'Saves data to a file',
        'Tells Flutter to rebuild the UI',
        'Creates a new screen',
        'Starts a timer',
      ],
      correctIndex: 1,
    ),
    WorkoutQuizQuestion(
      id: 24,
      question: 'What is "async/await" used for?',
      options: [
        'Styling widgets',
        'Handling asynchronous operations',
        'Defining classes',
        'Creating animations',
      ],
      correctIndex: 1,
    ),
    WorkoutQuizQuestion(
      id: 25,
      question: 'What does "git push" do?',
      options: [
        'Downloads changes from remote',
        'Uploads local commits to remote repository',
        'Deletes a branch',
        'Creates a new file',
      ],
      correctIndex: 1,
    ),
  ];

  static final _rng = Random();

  /// Get a random question that hasn't been used yet in this session.
  /// [usedIds] is the set of question IDs already shown.
  /// Returns `null` if all questions have been exhausted.
  static WorkoutQuizQuestion? getRandomQuestion({Set<int>? usedIds}) {
    final available = usedIds == null || usedIds.isEmpty
        ? _questions
        : _questions.where((q) => !usedIds.contains(q.id)).toList();

    if (available.isEmpty) {
      // All exhausted – recycle. Reset the used set externally.
      return _questions[_rng.nextInt(_questions.length)];
    }

    return available[_rng.nextInt(available.length)];
  }

  /// Total number of questions in the bank.
  static int get totalQuestions => _questions.length;
}
