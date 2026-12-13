import 'package:checks/checks.dart';
import 'package:dartz/dartz.dart';
import 'package:flutter_dic/core/analytics/analytics_service.dart';
import 'package:flutter_dic/core/data/repositories/quiz_result_repository.dart';
import 'package:flutter_dic/core/error/failures.dart';
import 'package:flutter_dic/features/quiz/domain/entities/quiz_word.dart';
import 'package:flutter_dic/features/quiz/domain/models/quiz_result.dart';
import 'package:flutter_dic/features/quiz/domain/repositories/quiz_repository.dart';
import 'package:flutter_dic/features/quiz/quiz.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../helpers/fake_analytics_service.dart';

class _FakeQuizRepository implements QuizRepository {
  bool fail = false;

  @override
  Future<Either<Failure, List<QuizWord>>> getQuizWords(String dicType) async {
    if (fail) return Left<Failure, List<QuizWord>>(CacheFailure());
    return Right<Failure, List<QuizWord>>(<QuizWord>[
      for (int i = 0; i < 4; i++)
        QuizWord(
          question: 'q$i',
          correctAnswer: 'a$i',
          options: <String>['a$i', 'x', 'y', 'z'],
          dicType: dicType,
        ),
    ]);
  }
}

class _FakeQuizResults implements QuizResultRepository {
  @override
  Future<void> insertQuizResult(QuizResult result) async {}

  @override
  Future<List<QuizResult>> getQuizResults() async => <QuizResult>[];

  @override
  Future<Map<String, dynamic>> getQuizStatistics() async => <String, dynamic>{};
}

void main() {
  late _FakeQuizRepository repository;
  late FakeAnalyticsService analytics;
  late QuizBloc bloc;

  setUp(() {
    repository = _FakeQuizRepository();
    analytics = FakeAnalyticsService();
    bloc = QuizBloc(
      repository: repository,
      quizResultRepository: _FakeQuizResults(),
      analytics: analytics,
    );
  });

  tearDown(() => bloc.close());

  test('starting a quiz logs quiz_started with the dictionary', () async {
    await bloc.startQuiz('DeAz');

    check(analytics.eventNames).deepEquals(<String>['quiz_started']);
    check(
      analytics.events.single.parameters,
    ).isNotNull().deepEquals(<String, Object>{AnalyticsParams.dicType: 'DeAz'});
  });

  test('a quiz that fails to load logs nothing', () async {
    repository.fail = true;

    await bloc.startQuiz('DeAz');

    check(analytics.events).isEmpty();
  });

  test('finishing logs quiz_completed with score and percentage', () async {
    await bloc.startQuiz('DeAz');

    await bloc.answerQuestion('a0');
    await bloc.answerQuestion('a1');
    await bloc.answerQuestion('wrong');
    await bloc.answerQuestion('a3');

    check(
      analytics.eventNames,
    ).deepEquals(<String>['quiz_started', 'quiz_completed']);
    check(
      analytics.events.last.parameters,
    ).isNotNull().deepEquals(<String, Object>{
      AnalyticsParams.dicType: 'DeAz',
      AnalyticsParams.score: 3,
      AnalyticsParams.totalQuestions: 4,
      AnalyticsParams.percentage: 75,
    });
  });

  test('trying again counts as a new quiz_started', () async {
    await bloc.startQuiz('AzDe');

    await bloc.resetQuiz();

    check(
      analytics.eventNames,
    ).deepEquals(<String>['quiz_started', 'quiz_started']);
  });

  test('answering mid-quiz does not log completion', () async {
    await bloc.startQuiz('DeAz');

    await bloc.answerQuestion('a0');

    check(analytics.eventNames).deepEquals(<String>['quiz_started']);
  });
}
