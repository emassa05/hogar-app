import '../../tasks/data/task_dtos.dart';
import '../../tasks/domain/task_entities.dart';

class TaskComment {
  const TaskComment({
    required this.id,
    required this.author,
    required this.text,
    required this.moderated,
    required this.createdAt,
    required this.editedAt,
  });

  factory TaskComment.fromJson(Map<String, dynamic> json) => TaskComment(
    id: json['id'] as String,
    author: TaskPersonDto.fromJson(
      json['author'] as Map<String, dynamic>,
    ).toDomain(),
    text: json['text'] as String?,
    moderated: json['status'] == 'moderated',
    createdAt: DateTime.parse(json['created_at'] as String),
    editedAt: switch (json['edited_at']) {
      final String value => DateTime.parse(value),
      _ => null,
    },
  );

  final String id;
  final TaskPerson author;
  final String? text;
  final bool moderated;
  final DateTime createdAt;
  final DateTime? editedAt;
}
