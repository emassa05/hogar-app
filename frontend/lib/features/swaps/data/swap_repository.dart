import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../../core/network/api_response.dart';
import '../../../core/network/dio_client.dart';
import '../../../core/result/result.dart';
import '../domain/swap_request.dart';
part 'swap_repository.g.dart';

class SwapRepository {
  const SwapRepository(this.dio);
  final Dio dio;

  String _swaps(String householdId) => '/households/$householdId/swap-requests';

  SwapRequest _request(Response<Object?> response) =>
      SwapRequest.fromJson(ApiResponse.object(response.data));

  Future<Result<List<SwapRequest>>> incoming(String householdId) =>
      capture(() async {
        final response = await dio.get<Object?>(
          _swaps(householdId),
          queryParameters: {'direction': 'incoming', 'status': 'pending'},
        );
        return ApiResponse.objects(
          ApiResponse.object(response.data)['items'],
        ).map(SwapRequest.fromJson).toList();
      });

  Future<Result<SwapRequest>> detail(String householdId, String swapId) =>
      capture(
        () async =>
            _request(await dio.get<Object?>('${_swaps(householdId)}/$swapId')),
      );

  Future<Result<SwapRequest>> propose(
    String householdId, {
    required String offeredParticipationId,
    required String requestedParticipationId,
    required String? message,
    required String actionKey,
  }) => capture(
    () async => _request(
      await dio.post<Object?>(
        _swaps(householdId),
        data: {
          'type': 'swap',
          'offered_participation_id': offeredParticipationId,
          'requested_participation_id': requestedParticipationId,
          if (message != null) 'message': message,
        },
        options: Options(headers: {'Idempotency-Key': actionKey}),
      ),
    ),
  );

  Future<Result<SwapRequest>> accept(
    String householdId,
    String swapId,
    String actionKey,
  ) => capture(
    () async => _request(
      await dio.post<Object?>(
        '${_swaps(householdId)}/$swapId/accept',
        options: Options(headers: {'Idempotency-Key': actionKey}),
      ),
    ),
  );

  Future<Result<SwapRequest>> decline(String householdId, String swapId) =>
      capture(
        () async => _request(
          await dio.post<Object?>('${_swaps(householdId)}/$swapId/decline'),
        ),
      );

  Future<Result<SwapRequest>> cancel(String householdId, String swapId) =>
      capture(
        () async => _request(
          await dio.post<Object?>('${_swaps(householdId)}/$swapId/cancel'),
        ),
      );
}

@Riverpod(keepAlive: true)
SwapRepository swapRepository(Ref ref) =>
    SwapRepository(ref.watch(dioClientProvider));
