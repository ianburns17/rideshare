import 'package:wayfare/models/user.dart';
import 'package:wayfare/models/ride.dart';

class Trip {
  final String id;
  final String rideId;
  final String driverId;
  final List<String> passengerIds;
  final DateTime startTime;
  final DateTime? endTime;
  final TripStatus status;
  final Location? currentLocation;
  final List<TripRating> ratings;
  final double? totalFare;
  final String? notes;

  Trip({
    required this.id,
    required this.rideId,
    required this.driverId,
    required this.passengerIds,
    required this.startTime,
    this.endTime,
    this.status = TripStatus.active,
    this.currentLocation,
    this.ratings = const [],
    this.totalFare,
    this.notes,
  });

  factory Trip.fromJson(Map<String, dynamic> json) {
    return Trip(
      id: json['id'],
      rideId: json['ride_id'],
      driverId: json['driver_id'],
      passengerIds: List<String>.from(json['passenger_ids'] ?? []),
      startTime: DateTime.parse(json['start_time']),
      endTime: json['end_time'] != null ? DateTime.parse(json['end_time']) : null,
      status: TripStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => TripStatus.active,
      ),
      currentLocation: json['current_location'] != null 
          ? Location.fromJson(json['current_location']) 
          : null,
      ratings: (json['ratings'] as List<dynamic>?)
          ?.map((r) => TripRating.fromJson(r))
          .toList() ?? [],
      totalFare: json['total_fare']?.toDouble(),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'ride_id': rideId,
      'driver_id': driverId,
      'passenger_ids': passengerIds,
      'start_time': startTime.toIso8601String(),
      'end_time': endTime?.toIso8601String(),
      'status': status.toString().split('.').last,
      'current_location': currentLocation?.toJson(),
      'ratings': ratings.map((r) => r.toJson()).toList(),
      'total_fare': totalFare,
      'notes': notes,
    };
  }
}

class TripRating {
  final String id;
  final String tripId;
  final String raterId;
  final String ratedUserId;
  final int rating; // 1-5 stars
  final String? comment;
  final DateTime createdAt;

  TripRating({
    required this.id,
    required this.tripId,
    required this.raterId,
    required this.ratedUserId,
    required this.rating,
    this.comment,
    required this.createdAt,
  });

  factory TripRating.fromJson(Map<String, dynamic> json) {
    return TripRating(
      id: json['id'],
      tripId: json['trip_id'],
      raterId: json['rater_id'],
      ratedUserId: json['rated_user_id'],
      rating: json['rating'],
      comment: json['comment'],
      createdAt: DateTime.parse(json['created_at']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'trip_id': tripId,
      'rater_id': raterId,
      'rated_user_id': ratedUserId,
      'rating': rating,
      'comment': comment,
      'created_at': createdAt.toIso8601String(),
    };
  }
}

class SafetyReport {
  final String id;
  final String reporterId;
  final String reportedUserId;
  final String? tripId;
  final ReportReason reason;
  final String description;
  final ReportStatus status;
  final DateTime createdAt;
  final DateTime? resolvedAt;
  final String? adminNotes;

  SafetyReport({
    required this.id,
    required this.reporterId,
    required this.reportedUserId,
    this.tripId,
    required this.reason,
    required this.description,
    this.status = ReportStatus.pending,
    required this.createdAt,
    this.resolvedAt,
    this.adminNotes,
  });

  factory SafetyReport.fromJson(Map<String, dynamic> json) {
    return SafetyReport(
      id: json['id'],
      reporterId: json['reporter_id'],
      reportedUserId: json['reported_user_id'],
      tripId: json['trip_id'],
      reason: ReportReason.values.firstWhere(
        (e) => e.toString().split('.').last == json['reason'],
        orElse: () => ReportReason.other,
      ),
      description: json['description'],
      status: ReportStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => ReportStatus.pending,
      ),
      createdAt: DateTime.parse(json['created_at']),
      resolvedAt: json['resolved_at'] != null ? DateTime.parse(json['resolved_at']) : null,
      adminNotes: json['admin_notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reporter_id': reporterId,
      'reported_user_id': reportedUserId,
      'trip_id': tripId,
      'reason': reason.toString().split('.').last,
      'description': description,
      'status': status.toString().split('.').last,
      'created_at': createdAt.toIso8601String(),
      'resolved_at': resolvedAt?.toIso8601String(),
      'admin_notes': adminNotes,
    };
  }
}

enum TripStatus {
  active,
  completed,
  cancelled,
  emergency,
}

enum ReportReason {
  unsafeDriving,
  inappropriate,
  noShow,
  harassment,
  other,
}

enum ReportStatus {
  pending,
  investigating,
  resolved,
  dismissed,
}