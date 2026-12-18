import 'dart:convert';

import 'package:dio/dio.dart';
import '../dashboard/dashboard_fixtures.dart';
import '../load/load_fixtures.dart';
import '../notifications/notification_fixtures.dart';
import '../support/fake_http_adapter.dart';

Map<String, dynamic> personJson(String id, String name, String avatar) => {
  'user_id': id,
  'display_name': name,
  'avatar': avatar,
  'is_active': true,
};

final ivan = personJson('ivan', 'Iván Ríos', 'peach');
final lu = personJson('user-1', 'Lu Herrera', 'sky');

Map<String, dynamic> suggestionJson({
  String id = 'suggestion-1',
  String status = 'pending_agreement',
  String title = 'Limpiar el baño',
  Map<String, dynamic>? to,
  String decision = 'pending',
}) => {
  'id': id,
  'status': status,
  'justification': {
    'summary': 'Iván supera su capacidad en 14 puntos esta semana',
    'factors': [
      {
        'code': 'over_capacity',
        'description': 'Iván está 14 puntos sobre su capacidad esta semana.',
        'member': ivan,
        'value': 14,
      },
      {
        'code': 'preference_match',
        'description': 'Lu marcó esta tarea como preferida.',
        'member': lu,
        'value': null,
      },
    ],
  },
  'changes': [
    {
      'task_id': 'task-$id',
      'participation_id': 'participation-$id',
      'title': title,
      'due_date': '2026-03-21',
      'from': ivan,
      'to': to ?? lu,
    },
  ],
  'agreements': [
    {'member': ivan, 'decision': 'accepted', 'decided_at': null},
    {'member': to ?? lu, 'decision': decision, 'decided_at': null},
  ],
  'created_at': '2026-03-18T12:00:00Z',
  'resolved_at': null,
  'resolved_by': null,
};

Map<String, dynamic> suggestionPageJson(
  List<Map<String, dynamic>> items, {
  String generation = 'active',
}) => {'items': items, 'next_cursor': null, 'generation_status': generation};

HttpResponder suggestionResponder({
  required Map<String, dynamic> page,
  String role = 'admin',
  Map<String, dynamic>? load,
  Map<String, dynamic> Function(RequestOptions request)? onPost,
  List<RequestOptions>? posts,
}) {
  final resolved = <Object?>{};
  return (request) async {
    final path = request.uri.path;
    if (request.method == 'POST') {
      posts?.add(request);
      final answered = onPost!(request);
      if (!(answered['status'] as String).startsWith('pending')) {
        resolved.add(answered['id']);
      }
      return jsonResponse(answered);
    }
    if (path.endsWith('/suggestions')) {
      final items = page['items'] as List<Map<String, dynamic>>;
      return jsonResponse({
        ...page,
        'items': [
          for (final item in items)
            if (!resolved.contains(item['id'])) item,
        ],
      });
    }
    if (path.endsWith('/dashboard')) {
      return jsonResponse(dashboardJson(role: role));
    }
    if (path.endsWith('/load')) return jsonResponse(load ?? loadJson());
    return jsonResponse(notificationPageJson([]));
  };
}

Map<String, dynamic> bodyOf(RequestOptions request) => request.data is String
    ? jsonDecode(request.data as String) as Map<String, dynamic>
    : (request.data as Map<String, dynamic>? ?? {});
