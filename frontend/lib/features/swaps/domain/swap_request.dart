import '../../tasks/data/task_dtos.dart';
import '../../tasks/domain/task_entities.dart';

enum SwapStatus { pending, accepted, declined, cancelled }

enum SwapType { swap, handover }

TaskPerson? _person(Object? json) => json is Map<String, dynamic>
    ? TaskPersonDto.fromJson(json).toDomain()
    : null;

DateTime? _time(Object? value) =>
    value is String ? DateTime.parse(value) : null;

class SwapSide {
  const SwapSide({
    required this.taskId,
    required this.participationId,
    required this.title,
    required this.dueDate,
    required this.assignee,
  });

  factory SwapSide.fromJson(Map<String, dynamic> json) => SwapSide(
    taskId: json['task_id'] as String,
    participationId: json['participation_id'] as String,
    title: json['title'] as String,
    dueDate: DateTime.parse(json['due_date'] as String),
    assignee: _person(json['assignee']),
  );

  final String taskId;
  final String participationId;
  final String title;
  final DateTime dueDate;
  final TaskPerson? assignee;
}

class SwapRequest {
  const SwapRequest({
    required this.id,
    required this.type,
    required this.status,
    required this.requester,
    required this.recipient,
    required this.offered,
    required this.requested,
    required this.message,
    required this.createdAt,
    required this.resolvedAt,
  });

  factory SwapRequest.fromJson(Map<String, dynamic> json) => SwapRequest(
    id: json['id'] as String,
    type: SwapType.values.byName(json['type'] as String),
    status: SwapStatus.values.byName(json['status'] as String),
    requester: _person(json['requester'])!,
    recipient: _person(json['recipient']),
    offered: SwapSide.fromJson(json['offered'] as Map<String, dynamic>),
    requested: switch (json['requested']) {
      final Map<String, dynamic> side => SwapSide.fromJson(side),
      _ => null,
    },
    message: json['message'] as String?,
    createdAt: DateTime.parse(json['created_at'] as String),
    resolvedAt: _time(json['resolved_at']),
  );

  final String id;
  final SwapType type;
  final SwapStatus status;
  final TaskPerson requester;
  final TaskPerson? recipient;
  final SwapSide offered;
  final SwapSide? requested;
  final String? message;
  final DateTime createdAt;
  final DateTime? resolvedAt;

  bool get isPending => status == SwapStatus.pending;
  bool isFrom(String? userId) => requester.userId == userId;
  bool canAnswer(String? userId) =>
      isPending &&
      !isFrom(userId) &&
      (recipient == null || recipient!.userId == userId);
}
