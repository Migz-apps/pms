import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:pms/data/services/api_client.dart';
import 'package:pms/data/services/sync_api.dart';

/// A message an organisation sent to the tenants of a building, or of all its
/// buildings.
@immutable
class Announcement {
  const new({
    required this.id,
    required this.buildingName,
    required this.title,
    required this.body,
    required this.recipientCount,
    required this.sentAt,
  });

  factory fromJson(Json json) => Announcement(
    id: json['id'] as String,
    buildingName: json['building_name'] as String,
    title: json['title'] as String,
    body: json['body'] as String,
    recipientCount: json['recipient_count'] as int,
    sentAt: DateTime.parse(json['created_at'] as String),
  );

  final String id;

  /// Empty when it went to every building.
  final String buildingName;
  final String title;
  final String body;
  final int recipientCount;
  final DateTime sentAt;
}

/// The backend's online-only notification endpoints (backend/notifications):
/// building announcements. The inbox itself comes through sync.
class NotificationApi {
  const new(this._dio);

  final Dio _dio;

  /// How many tenants an announcement to [buildingId] (null: every building)
  /// would reach.
  Future<int> recipientCount(String organisationId, String? buildingId) async {
    final response = await _dio.get<Json>(
      '/api/v1/announcements/recipients',
      queryParameters: {'building': ?buildingId},
      options: _inOrganisation(organisationId),
    );
    return response.data!['count'] as int;
  }

  /// Sends it. The same [idempotencyKey] on a retry sends it once.
  Future<Announcement> announce(
    String organisationId, {
    required String? buildingId,
    required String title,
    required String body,
    required String idempotencyKey,
  }) async {
    final response = await _dio.post<Json>(
      '/api/v1/announcements',
      data: {'building': buildingId, 'title': title, 'body': body},
      options: Options(
        headers: {
          'X-Organisation-ID': organisationId,
          'Idempotency-Key': idempotencyKey,
        },
      ),
    );
    return Announcement.fromJson(response.data!);
  }

  /// The latest announcements sent, newest first.
  Future<List<Announcement>> sent(String organisationId) async {
    final response = await _dio.get<Json>(
      '/api/v1/announcements',
      options: _inOrganisation(organisationId),
    );
    return [
      for (final row in response.data!['results'] as List<dynamic>)
        Announcement.fromJson(row as Json),
    ];
  }

  Options _inOrganisation(String organisationId) =>
      Options(headers: {'X-Organisation-ID': organisationId});
}

final Provider<NotificationApi> notificationApiProvider =
    Provider<NotificationApi>((ref) => NotificationApi(ref.watch(dioProvider)));
