part of quiz;

/// BLoC for managing quiz state and logic
@injectable
class QuizBloc extends Cubit<QuizState> {
  /// Repository for fetching quiz words
  final QuizRepository repository;

  /// Repository for persisting and syncing quiz results
  final QuizResultRepository quizResultRepository;

  final AnalyticsService _analytics;

  String? _currentDicType;

  /// Creates a new [QuizBloc] instance
  QuizBloc({
    required this.repository,
    required this.quizResultRepository,
    required AnalyticsService analytics,
  })  : _analytics = analytics,
        super(QuizInitial());

  /// Starts a new quiz session with the given dictionary type
  ///
  /// [dicType] specifies which dictionary to use (e.g., 'AzDe' or 'DeAz')
  Future<void> startQuiz(String dicType) async {
    _currentDicType = dicType;
    emit(QuizLoading());
    final dartz.Either<Failure, List<QuizWord>> result =
        await repository.getQuizWords(dicType);

    result.fold(
      (Failure failure) => emit(QuizError('Failed to load quiz words')),
      (List<QuizWord> words) {
        _logStarted(dicType);
        emit(QuizInProgress(words: words, currentIndex: 0, score: 0));
      },
    );
  }

  /// Processes a user's answer to the current question
  ///
  /// [answer] is the selected option
  ///
  /// Updates the score and moves to the next question or completes the quiz
  Future<void> answerQuestion(String answer) async {
    if (state is! QuizInProgress) return;

    final QuizInProgress currentState = state as QuizInProgress;
    final QuizWord currentWord = currentState.words[currentState.currentIndex];
    final bool isCorrect = currentWord.correctAnswer == answer;

    final AnswerRecord answerRecord = AnswerRecord(
      question: currentWord.question,
      correctAnswer: currentWord.correctAnswer,
      givenAnswer: answer,
      isCorrect: isCorrect,
    );
    final List<AnswerRecord> newAnswers = <AnswerRecord>[
      ...currentState.answers,
      answerRecord,
    ];

    final int newScore =
        isCorrect ? currentState.score + 1 : currentState.score;
    final int newIndex = currentState.currentIndex + 1;

    if (newIndex >= currentState.words.length) {
      final QuizResult result = QuizResult(
        score: newScore,
        totalQuestions: currentState.words.length,
        dateTime: DateTime.now(),
        answers: newAnswers,
      );
      await quizResultRepository.insertQuizResult(result);
      _logCompleted(newScore, currentState.words.length);

      emit(QuizComplete(
        totalQuestions: currentState.words.length,
        score: newScore,
      ));
    } else {
      emit(currentState.copyWith(
        currentIndex: newIndex,
        score: newScore,
        lastAnswerCorrect: isCorrect,
        answers: newAnswers,
      ));
    }
  }

  /// Resets the quiz and starts a new one with fresh questions
  Future<void> resetQuiz() async {
    if (_currentDicType == null) {
      emit(QuizInitial());
      return;
    }

    emit(QuizLoading());
    final dartz.Either<Failure, List<QuizWord>> result =
        await repository.getQuizWords(_currentDicType!);

    result.fold(
      (Failure failure) => emit(QuizError('Failed to load quiz words')),
      (List<QuizWord> words) {
        _logStarted(_currentDicType!);
        emit(QuizInProgress(words: words, currentIndex: 0, score: 0));
      },
    );
  }

  void _logStarted(String dicType) => unawaited(
        _analytics.logEvent(
          AnalyticsEvents.quizStarted,
          parameters: <String, Object>{AnalyticsParams.dicType: dicType},
        ),
      );

  void _logCompleted(int score, int total) => unawaited(
        _analytics.logEvent(
          AnalyticsEvents.quizCompleted,
          parameters: <String, Object>{
            AnalyticsParams.dicType: _currentDicType ?? '',
            AnalyticsParams.score: score,
            AnalyticsParams.totalQuestions: total,
            AnalyticsParams.percentage: (score * 100 / total).round(),
          },
        ),
      );

  /// Cancels the current quiz and returns to the initial state
  void cancelQuiz() {
    _currentDicType = null;
    emit(QuizInitial());
  }
}
