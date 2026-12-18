import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/core/result/result_value.dart';
import 'package:hogar_app/features/suggestions/data/suggestion_remote_data_source.dart';
import 'package:hogar_app/features/suggestions/data/suggestion_repository_impl.dart';
import 'package:hogar_app/features/suggestions/domain/suggestion_entities.dart';
import '../support/fake_http_adapter.dart';
import 'suggestion_fixtures.dart';

void main() {
  late Dio dio;
  late FakeHttpAdapter adapter;
  late SuggestionRepositoryImpl repository;
  setUp(() {
    dio = Dio(BaseOptions(baseUrl: 'http://localhost/api/v1'));
    repository = SuggestionRepositoryImpl(SuggestionRemoteDataSource(dio));
  });
  tearDown(() => dio.close());

  void respond(Map<String, dynamic> body) => dio.httpClientAdapter = adapter =
      FakeHttpAdapter((request) async => jsonResponse(body));

  test('lists the open suggestions of the household', () async {
    respond(suggestionPageJson([suggestionJson()]));
    final page = (await repository.list(
      'household-1',
      statuses: const [
        SuggestionStatus.pendingAgreement,
        SuggestionStatus.pendingApproval,
      ],
    )).valueOrThrow;
    final request = adapter.requests.single;
    expect(request.uri.path, '/api/v1/households/household-1/suggestions');
    expect(
      request.uri.queryParameters['status'],
      'pending_agreement,pending_approval',
    );
    final suggestion = page.items.single;
    expect(page.generationStatus, GenerationStatus.active);
    expect(suggestion.status, SuggestionStatus.pendingAgreement);
    expect(suggestion.factors.first.code, 'over_capacity');
    expect(suggestion.changes.single.to.userId, 'user-1');
    expect(suggestion.decisionOf('user-1'), AgreementDecision.pending);
    expect(suggestion.awaiting.single.displayName, 'Lu Herrera');
  });

  test('reads a household without capacity distribution', () async {
    respond(suggestionPageJson([], generation: 'capacity_not_configured'));
    final page = (await repository.list('household-1')).valueOrThrow;
    expect(page.generationStatus, GenerationStatus.capacityNotConfigured);
    expect(
      adapter.requests.single.uri.queryParameters.containsKey('status'),
      isFalse,
    );
  });

  test('answers, approves and dismisses a suggestion', () async {
    respond(suggestionJson(status: 'approved'));
    await repository.respond('household-1', 'suggestion-1', accept: false);
    await repository.approve('household-1', 'suggestion-1', 'key-1');
    final dismissed = (await repository.dismiss(
      'household-1',
      'suggestion-1',
    )).valueOrThrow;
    final [agreement, approval, dismissal] = adapter.requests;
    const base = '/api/v1/households/household-1/suggestions/suggestion-1';
    expect(agreement.uri.path, '$base/agreement');
    expect(bodyOf(agreement), {'decision': 'decline'});
    expect(approval.uri.path, '$base/approval');
    expect(approval.headers['Idempotency-Key'], 'key-1');
    expect(dismissal.uri.path, '$base/dismissal');
    expect(dismissed.isOpen, isFalse);
  });
}
