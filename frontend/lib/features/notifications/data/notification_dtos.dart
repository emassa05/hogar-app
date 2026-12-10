import 'package:freezed_annotation/freezed_annotation.dart';
import '../domain/notification_entities.dart';
part 'notification_dtos.freezed.dart';
part 'notification_dtos.g.dart';

@freezed
class NotificationDto with _$NotificationDto {
  const NotificationDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory NotificationDto({
    required String id,
    @JsonKey(unknownEnumValue: NotificationType.unknown)
    required NotificationType type,
    required String householdId,
    required String title,
    required String body,
    required Map<String, Object?> data,
    required DateTime? readAt,
    required DateTime createdAt,
  }) = _NotificationDto;
  factory NotificationDto.fromJson(Map<String, dynamic> json) =>
      _$NotificationDtoFromJson(json);
  AppNotification toDomain() => AppNotification(
    id: id,
    type: type,
    householdId: householdId,
    title: title,
    body: body,
    data: Map.unmodifiable(data),
    readAt: readAt,
    createdAt: createdAt,
  );
}

@freezed
class NotificationPageDto with _$NotificationPageDto {
  const NotificationPageDto._();
  @JsonSerializable(fieldRename: FieldRename.snake)
  const factory NotificationPageDto({
    required List<NotificationDto> items,
    required String? nextCursor,
    required int unreadCount,
  }) = _NotificationPageDto;
  factory NotificationPageDto.fromJson(Map<String, dynamic> json) =>
      _$NotificationPageDtoFromJson(json);
  NotificationPage toDomain() => NotificationPage(
    items: List.unmodifiable(items.map((value) => value.toDomain())),
    nextCursor: nextCursor,
    unreadCount: unreadCount,
  );
}
