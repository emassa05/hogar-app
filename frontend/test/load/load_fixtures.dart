import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hogar_app/core/theme/app_colors.dart';
import '../dashboard/dashboard_fixtures.dart';

Map<String, dynamic> memberLoadJson({
  required String id,
  required String name,
  String avatar = 'indigo',
  int? capacity = 30,
  int tasks = 9,
  int minutes = 210,
  double? share,
  double? deviation,
  bool? imbalanced,
}) => {
  'member': {
    'user_id': id,
    'display_name': name,
    'avatar': avatar,
    'is_active': true,
  },
  'capacity_percent': capacity,
  'planned': figuresJson(tasks: tasks, occurrences: tasks, minutes: minutes),
  'completed': figuresJson(tasks: 0, occurrences: 0, minutes: 0),
  'previous_planned': figuresJson(),
  'previous_completed': figuresJson(),
  'planned_share_percent': share,
  'completed_share_percent': null,
  'deviation_points': deviation,
  'is_imbalanced': imbalanced,
};

Map<String, dynamic> loadJson({
  List<Map<String, dynamic>>? members,
  String granularity = 'week',
  String start = '2026-03-16',
  String end = '2026-03-22',
  String capacityStatus = 'configured',
  int? threshold = 5,
}) {
  final list =
      members ??
      [
        memberLoadJson(
          id: 'ivan',
          name: 'Iván Ríos',
          avatar: 'peach',
          capacity: 24,
          tasks: 14,
          minutes: 310,
          share: 38,
          deviation: 14,
          imbalanced: true,
        ),
        memberLoadJson(
          id: 'marta',
          name: 'Marta Núñez',
          tasks: 9,
          minutes: 210,
          share: 26,
          deviation: -4,
          imbalanced: false,
        ),
        memberLoadJson(
          id: 'lu',
          name: 'Lu Herrera',
          avatar: 'sky',
          capacity: 16,
          tasks: 2,
          minutes: 100,
          share: 8,
          deviation: -8,
          imbalanced: true,
        ),
      ];
  final total = list.fold<int>(
    0,
    (sum, member) =>
        sum + ((member['planned'] as Map)['duration_minutes'] as int),
  );
  return {
    'period': {
      'granularity': granularity,
      'range': {'start': start, 'end': end},
    },
    'previous_period': {
      'granularity': granularity,
      'range': {'start': '2026-03-09', 'end': '2026-03-15'},
    },
    'formula_version': null,
    'capacity_status': capacityStatus,
    'imbalance_threshold_percent': threshold,
    'members': list,
    'totals': {
      'planned': figuresJson(minutes: total),
      'completed': figuresJson(minutes: 0),
    },
  };
}

Finder loadAlertDot() => find.byWidgetPredicate(
  (widget) =>
      widget is Container &&
      widget.decoration is BoxDecoration &&
      (widget.decoration! as BoxDecoration).color == AppColors.iconDanger,
);

Map<String, dynamic> memberStatisticsJson({
  required String id,
  required String name,
  String avatar = 'indigo',
  int minutes = 200,
  int? capacity = 50,
  int completed = 5,
  int overdue = 1,
  int reassigned = 1,
  int unplanned = 0,
}) => {
  'member': {
    'user_id': id,
    'display_name': name,
    'avatar': avatar,
    'is_active': true,
  },
  'completed_count': completed,
  'overdue_count': overdue,
  'reassigned_count': reassigned,
  'unplanned_count': unplanned,
  'planned': figuresJson(minutes: minutes),
  'completed': figuresJson(minutes: minutes ~/ 2),
  'capacity_percent': capacity,
};

Map<String, dynamic> statisticsJson({List<int> ivanMinutes = const []}) {
  final weeks = ivanMinutes.isEmpty ? [100, 120, 160] : ivanMinutes;
  final series = [
    for (final (index, minutes) in weeks.indexed)
      {
        'range': {
          'start': '2026-03-${(2 + index * 7).toString().padLeft(2, '0')}',
          'end': '2026-03-${(8 + index * 7).toString().padLeft(2, '0')}',
        },
        'members': [
          memberStatisticsJson(id: 'marta', name: 'Marta Núñez', minutes: 100),
          memberStatisticsJson(
            id: 'ivan',
            name: 'Iván Ríos',
            avatar: 'peach',
            minutes: minutes,
            unplanned: 2,
          ),
        ],
      },
  ];
  return {
    'range': {'start': '2026-03-02', 'end': '2026-03-22'},
    'members': (series.last['members']! as List),
    'totals': {
      'completed_count': 30,
      'overdue_count': 6,
      'reassigned_count': 6,
      'unplanned_count': 6,
      'planned': figuresJson(),
      'completed': figuresJson(),
    },
    'series': series,
  };
}
