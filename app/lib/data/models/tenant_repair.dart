import 'package:pms/data/models/repair.dart';
import 'package:pms/data/services/sync_api.dart';

/// A repair of the signed-in tenant's, as `my-repairs` sends it. Online only:
/// never saved on the phone. Never the worker's phone number nor any cost.
class TenantRepair {
  const new({
    required this.id,
    required this.organisationId,
    required this.leaseId,
    required this.place,
    required this.category,
    required this.urgency,
    required this.description,
    required this.mayEnter,
    required this.visitTimes,
    required this.status,
    required this.assigneeName,
    required this.rating,
    required this.ratingComment,
    required this.updates,
    required this.photos,
    required this.createdAt,
  });

  factory fromJson(Json json) => TenantRepair(
    id: json['id'] as String,
    organisationId: json['organisation'] as String,
    leaseId: json['lease'] as String?,
    place: json['place'] as String,
    category: RepairCategory.fromValue(json['category'] as String),
    urgency: RepairUrgency.fromValue(json['urgency'] as String),
    description: json['description'] as String,
    mayEnter: json['may_enter'] as bool?,
    visitTimes: json['visit_times'] as String? ?? '',
    status: RepairStatus.fromValue(json['status'] as String),
    assigneeName: json['assignee_name'] as String? ?? '',
    rating: json['rating'] as int?,
    ratingComment: json['rating_comment'] as String? ?? '',
    updates: [
      for (final update in json['updates'] as List<dynamic>)
        TenantRepairUpdate.fromJson(update as Json),
    ],
    photos: [
      for (final photo in json['photos'] as List<dynamic>)
        TenantRepairPhoto.fromJson(photo as Json),
    ],
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  final String id;
  final String organisationId;
  final String? leaseId;

  /// "Building · Unit", as the server writes it.
  final String place;
  final RepairCategory category;
  final RepairUrgency urgency;
  final String description;
  final bool? mayEnter;
  final String visitTimes;
  final RepairStatus status;
  final String assigneeName;
  final int? rating;
  final String ratingComment;
  final List<TenantRepairUpdate> updates;
  final List<TenantRepairPhoto> photos;
  final DateTime createdAt;

  /// What the tenant can do now.
  List<RepairAction> get actions => repairActions(status, {RepairRole.tenant});
}

class TenantRepairUpdate {
  const new({
    required this.id,
    required this.action,
    required this.note,
    required this.assigneeName,
    required this.rating,
    required this.byName,
    required this.mine,
    required this.createdAt,
  });

  factory fromJson(Json json) => TenantRepairUpdate(
    id: json['id'] as String,
    action: RepairAction.fromValue(json['kind'] as String),
    note: json['note'] as String? ?? '',
    assigneeName: json['assignee_name'] as String? ?? '',
    rating: json['rating'] as int?,
    byName: json['by_name'] as String? ?? '',
    mine: json['mine'] as bool? ?? false,
    createdAt: DateTime.parse(json['created_at'] as String),
  );

  final String id;
  final RepairAction action;
  final String note;
  final String assigneeName;
  final int? rating;
  final String byName;
  final bool mine;
  final DateTime createdAt;
}

class TenantRepairPhoto {
  const new({required this.id, required this.stage, required this.mine});

  factory fromJson(Json json) => TenantRepairPhoto(
    id: json['id'] as String,
    stage: json['stage'] as String,
    mine: json['mine'] as bool? ?? false,
  );

  final String id;
  final String stage;
  final bool mine;
}
