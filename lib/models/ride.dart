import 'package:wayfare/models/user.dart';

class Ride {
  final String id;
  final String driverId;
  final User? driver; // Populated when fetched with driver info
  final Location origin;
  final Location destination;
  final DateTime departureTime;
  final int departureWindowMinutes; // ±tolerance in minutes
  final int totalSeats;
  final int availableSeats;
  final FareType fareType;
  final double? fareAmount;
  final bool studentOnly;
  final String? vehicleInfo;
  final bool nonSmoking;
  final RideStatus status;
  final DateTime createdAt;
  final String? notes;

  Ride({
    required this.id,
    required this.driverId,
    this.driver,
    required this.origin,
    required this.destination,
    required this.departureTime,
    this.departureWindowMinutes = 15,
    required this.totalSeats,
    required this.availableSeats,
    required this.fareType,
    this.fareAmount,
    this.studentOnly = false,
    this.vehicleInfo,
    this.nonSmoking = false,
    this.status = RideStatus.active,
    required this.createdAt,
    this.notes,
  });

  factory Ride.fromJson(Map<String, dynamic> json) {
    return Ride(
      id: json['id'],
      driverId: json['driver_id'],
      driver: json['driver'] != null ? User.fromJson(json['driver']) : null,
      origin: Location.fromJson(json['origin']),
      destination: Location.fromJson(json['destination']),
      departureTime: DateTime.parse(json['departure_time']),
      departureWindowMinutes: json['departure_window_minutes'] ?? 15,
      totalSeats: json['total_seats'],
      availableSeats: json['available_seats'],
      fareType: FareType.values.firstWhere(
        (e) => e.toString().split('.').last == json['fare_type'],
        orElse: () => FareType.free,
      ),
      fareAmount: json['fare_amount']?.toDouble(),
      studentOnly: json['student_only'] ?? false,
      vehicleInfo: json['vehicle_info'],
      nonSmoking: json['non_smoking'] ?? false,
      status: RideStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => RideStatus.active,
      ),
      createdAt: DateTime.parse(json['created_at']),
      notes: json['notes'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'driver_id': driverId,
      'origin': origin.toJson(),
      'destination': destination.toJson(),
      'departure_time': departureTime.toIso8601String(),
      'departure_window_minutes': departureWindowMinutes,
      'total_seats': totalSeats,
      'available_seats': availableSeats,
      'fare_type': fareType.toString().split('.').last,
      'fare_amount': fareAmount,
      'student_only': studentOnly,
      'vehicle_info': vehicleInfo,
      'non_smoking': nonSmoking,
      'status': status.toString().split('.').last,
      'created_at': createdAt.toIso8601String(),
      'notes': notes,
    };
  }
}

class Location {
  final double latitude;
  final double longitude;
  final String displayName;
  final String? address;

  Location({
    required this.latitude,
    required this.longitude,
    required this.displayName,
    this.address,
  });

  factory Location.fromJson(Map<String, dynamic> json) {
    return Location(
      latitude: json['latitude'].toDouble(),
      longitude: json['longitude'].toDouble(),
      displayName: json['display_name'],
      address: json['address'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'latitude': latitude,
      'longitude': longitude,
      'display_name': displayName,
      'address': address,
    };
  }
}

class RideRequest {
  final String id;
  final String riderId;
  final String rideId;
  final int seatsRequested;
  final RideRequestStatus status;
  final DateTime createdAt;
  final String? message;
  final User? rider; // Populated when fetched with rider info

  RideRequest({
    required this.id,
    required this.riderId,
    required this.rideId,
    this.seatsRequested = 1,
    this.status = RideRequestStatus.pending,
    required this.createdAt,
    this.message,
    this.rider,
  });

  factory RideRequest.fromJson(Map<String, dynamic> json) {
    return RideRequest(
      id: json['id'],
      riderId: json['rider_id'],
      rideId: json['ride_id'],
      seatsRequested: json['seats_requested'] ?? 1,
      status: RideRequestStatus.values.firstWhere(
        (e) => e.toString().split('.').last == json['status'],
        orElse: () => RideRequestStatus.pending,
      ),
      createdAt: DateTime.parse(json['created_at']),
      message: json['message'],
      rider: json['rider'] != null ? User.fromJson(json['rider']) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'rider_id': riderId,
      'ride_id': rideId,
      'seats_requested': seatsRequested,
      'status': status.toString().split('.').last,
      'created_at': createdAt.toIso8601String(),
      'message': message,
    };
  }
}

enum FareType {
  free,
  suggested,
  fixed,
}

enum RideStatus {
  active,
  full,
  inProgress,
  completed,
  cancelled,
}

enum RideRequestStatus {
  pending,
  accepted,
  rejected,
  cancelled,
}