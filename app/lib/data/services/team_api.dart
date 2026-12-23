import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:pms/config/app_config.dart';
import 'package:pms/data/models/team.dart';
import 'package:pms/data/services/api_client.dart';
import 'package:pms/data/services/sync_api.dart';

/// The backend's online-only team endpoints (backend/organisations):
/// invitations, members' buildings and roles; and task photos
/// (backend/tasks). Members, assignments and tasks reach phones through sync.
class TeamApi {
  const new(this._dio);

  final Dio _dio;

  /// An organisation has few open invitations: one page holds them all.
  static const _pageSize = 200;

  Options _in(String organisationId, {String? idempotencyKey}) => Options(
    headers: {
      'X-Organisation-ID': organisationId,
      'Idempotency-Key': ?idempotencyKey,
    },
  );

  /// Invitations not yet accepted or cancelled, newest first.
  Future<List<MemberInvitation>> invitations(String organisationId) async {
    final response = await _dio.get<Json>(
      '/api/v1/member-invitations',
      queryParameters: {'page_size': _pageSize},
      options: _in(organisationId),
    );
    return [
      for (final row in response.data!['results'] as List<dynamic>)
        MemberInvitation.fromJson(row as Json),
    ];
  }

  /// [contact] is a phone number as people type it, or an email. The same
  /// [idempotencyKey] on a retry invites once.
  Future<MemberInvitation> invite(
    String organisationId, {
    required String contact,
    required String role,
    required JobTitle? jobTitle,
    required List<String> buildingIds,
    required String idempotencyKey,
  }) async {
    final response = await _dio.post<Json>(
      '/api/v1/member-invitations',
      data: {
        'contact': contact,
        'role': role,
        'job_title': jobTitle?.value ?? '',
        'buildings': buildingIds,
      },
      options: _in(organisationId, idempotencyKey: idempotencyKey),
    );
    return MemberInvitation.fromJson(response.data!);
  }

  Future<void> cancelInvitation(String organisationId, String id) =>
      _dio.delete<void>(
        '/api/v1/member-invitations/$id',
        options: _in(organisationId),
      );

  /// Changes a member's role or job title; returns the member's record.
  Future<Json> changeMember(
    String organisationId,
    String membershipId, {
    String? role,
    JobTitle? jobTitle,
  }) async {
    final response = await _dio.patch<Json>(
      '/api/v1/memberships/$membershipId',
      data: {'role': ?role, 'job_title': ?jobTitle?.value},
      options: _in(organisationId),
    );
    return response.data!;
  }

  Future<void> removeMember(String organisationId, String membershipId) =>
      _dio.delete<void>(
        '/api/v1/memberships/$membershipId',
        options: _in(organisationId),
      );

  /// The buildings a staff member works in, all of them at once.
  Future<void> setBuildings(
    String organisationId,
    String membershipId,
    List<String> buildingIds,
  ) => _dio.put<void>(
    '/api/v1/memberships/$membershipId/buildings',
    data: {'buildings': buildingIds},
    options: _in(organisationId),
  );

  /// The open invitations for the signed-in person's phone number or email.
  Future<List<MyInvitation>> myInvitations() async {
    final response = await _dio.get<Json>(
      '/api/v1/my-invitations',
      queryParameters: {'page_size': _pageSize},
    );
    return [
      for (final row in response.data!['results'] as List<dynamic>)
        MyInvitation.fromJson(row as Json),
    ];
  }

  Future<void> accept(String invitationId) =>
      _dio.post<void>('/api/v1/my-invitations/$invitationId/accept');

  Future<void> decline(String invitationId) =>
      _dio.post<void>('/api/v1/my-invitations/$invitationId/decline');

  /// Adds a photo of the work to a task and returns its record. The same
  /// [idempotencyKey] on a retry stores it once.
  Future<Json> uploadTaskPhoto(
    String organisationId, {
    required String taskId,
    required List<int> bytes,
    required String idempotencyKey,
  }) async {
    final response = await _dio.post<Json>(
      '/api/v1/task-photos',
      data: FormData.fromMap({
        'task': taskId,
        'photo': MultipartFile.fromBytes(bytes, filename: 'photo.jpg'),
      }),
      options: _in(organisationId, idempotencyKey: idempotencyKey),
    );
    return response.data!;
  }

  Future<void> deleteTaskPhoto(String organisationId, String photoId) =>
      _dio.delete<void>(
        '/api/v1/task-photos/$photoId',
        options: _in(organisationId),
      );

  /// Where a task photo's image is; fetching it needs photoHeaders.
  static String taskPhotoUrl(String photoId, {bool thumbnail = false}) =>
      '$apiBaseUrl/api/v1/task-photos/$photoId/file'
      '${thumbnail ? '?size=thumbnail' : ''}';
}

final Provider<TeamApi> teamApiProvider = Provider<TeamApi>(
  (ref) => TeamApi(ref.watch(dioProvider)),
);
