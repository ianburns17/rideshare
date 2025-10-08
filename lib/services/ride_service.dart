import 'dart:math';
import 'package:wayfare/models/ride.dart';
import 'package:wayfare/models/user.dart';
import 'package:wayfare/models/trip.dart';
import 'package:wayfare/services/storage_service.dart';
import 'package:wayfare/services/auth_service.dart';
import 'package:wayfare/utils/matching_algorithm.dart';

class RideService {
  static final List<Ride> _activeRides = [];
  static final List<RideRequest> _activeRequests = [];
  static final List<Trip> _activeTrips = [];
  static final Random _random = Random();

  // Initialize service with sample data
  static Future<void> initialize() async {
    if (_activeRides.isEmpty) {
      await StorageService.generateSampleData();
      List<Ride> sampleRides = await StorageService.getSampleRides();
      _activeRides.addAll(sampleRides);
    }
  }

  // Create a new ride offer
  static Future<RideResult> createRide(CreateRideRequest request) async {
    try {
      User? currentUser = await AuthService.getCurrentUser();
      if (currentUser == null) {
        return RideResult(success: false, message: 'User not logged in');
      }

      // Validate ride request
      String? validationError = _validateCreateRideRequest(request);
      if (validationError != null) {
        return RideResult(success: false, message: validationError);
      }

      // Create new ride
      Ride newRide = Ride(
        id: _generateRideId(),
        driverId: currentUser.id,
        driver: currentUser,
        origin: request.origin,
        destination: request.destination,
        departureTime: request.departureTime,
        departureWindowMinutes: request.departureWindowMinutes,
        totalSeats: request.totalSeats,
        availableSeats: request.totalSeats,
        fareType: request.fareType,
        fareAmount: request.fareAmount,
        studentOnly: request.studentOnly,
        vehicleInfo: request.vehicleInfo,
        nonSmoking: request.nonSmoking,
        createdAt: DateTime.now(),
        notes: request.notes,
      );

      _activeRides.add(newRide);
      await _cacheRides();

      return RideResult(
        success: true,
        message: 'Ride posted successfully!',
        ride: newRide,
      );
    } catch (e) {
      return RideResult(
        success: false,
        message: 'Failed to create ride: ${e.toString()}',
      );
    }
  }

  // Search for available rides
  static Future<List<RideMatch>> searchRides(RideSearchRequest request) async {
    await initialize();

    List<Ride> availableRides = _activeRides.where((ride) {
      // Filter by community preference
      if (request.ubCommunityOnly && !ride.studentOnly) return false;
      if (request.ubCommunityOnly && ride.driver?.ubVerified != true) return false;
      
      // Filter by available seats
      if (ride.availableSeats < request.seatsNeeded) return false;
      
      // Filter by status
      if (ride.status != RideStatus.active) return false;
      
      return true;
    }).toList();

    // Create a mock RideRequest for matching algorithm
    RideRequest mockRequest = RideRequest(
      id: 'search_${DateTime.now().millisecondsSinceEpoch}',
      riderId: (await AuthService.getCurrentUser())?.id ?? 'anonymous',
      rideId: 'search',
      seatsRequested: request.seatsNeeded,
      createdAt: DateTime.now(),
      rider: await AuthService.getCurrentUser(),
    );

    // Use matching algorithm to find best matches
    List<RideMatch> matches = MatchingAlgorithm.findMatches(mockRequest, availableRides);
    
    return matches;
  }

  // Request to join a ride
  static Future<RideResult> requestRide(String rideId, int seatsRequested, {String? message}) async {
    try {
      User? currentUser = await AuthService.getCurrentUser();
      if (currentUser == null) {
        return RideResult(success: false, message: 'User not logged in');
      }

      Ride? ride = _activeRides.firstWhere(
        (r) => r.id == rideId,
        orElse: () => throw Exception('Ride not found'),
      );

      if (ride.availableSeats < seatsRequested) {
        return RideResult(success: false, message: 'Not enough available seats');
      }

      if (ride.driverId == currentUser.id) {
        return RideResult(success: false, message: 'Cannot request your own ride');
      }

      // Check for existing request
      bool hasExistingRequest = _activeRequests.any((req) =>
          req.rideId == rideId && 
          req.riderId == currentUser.id &&
          req.status == RideRequestStatus.pending);

      if (hasExistingRequest) {
        return RideResult(success: false, message: 'You already have a pending request for this ride');
      }

      // Create ride request
      RideRequest request = RideRequest(
        id: _generateRequestId(),
        riderId: currentUser.id,
        rideId: rideId,
        seatsRequested: seatsRequested,
        message: message,
        createdAt: DateTime.now(),
        rider: currentUser,
      );

      _activeRequests.add(request);
      await _cacheRequests();

      return RideResult(
        success: true,
        message: 'Ride request sent successfully!',
        request: request,
      );
    } catch (e) {
      return RideResult(
        success: false,
        message: 'Failed to request ride: ${e.toString()}',
      );
    }
  }

  // Accept a ride request (driver only)
  static Future<RideResult> acceptRideRequest(String requestId) async {
    try {
      User? currentUser = await AuthService.getCurrentUser();
      if (currentUser == null) {
        return RideResult(success: false, message: 'User not logged in');
      }

      RideRequest request = _activeRequests.firstWhere(
        (r) => r.id == requestId,
        orElse: () => throw Exception('Request not found'),
      );

      Ride ride = _activeRides.firstWhere(
        (r) => r.id == request.rideId,
        orElse: () => throw Exception('Ride not found'),
      );

      if (ride.driverId != currentUser.id) {
        return RideResult(success: false, message: 'Only the driver can accept requests');
      }

      if (ride.availableSeats < request.seatsRequested) {
        return RideResult(success: false, message: 'Not enough available seats');
      }

      // Update request status
      int requestIndex = _activeRequests.indexWhere((r) => r.id == requestId);
      _activeRequests[requestIndex] = RideRequest(
        id: request.id,
        riderId: request.riderId,
        rideId: request.rideId,
        seatsRequested: request.seatsRequested,
        status: RideRequestStatus.accepted,
        createdAt: request.createdAt,
        message: request.message,
        rider: request.rider,
      );

      // Update ride available seats
      int rideIndex = _activeRides.indexWhere((r) => r.id == request.rideId);
      _activeRides[rideIndex] = Ride(
        id: ride.id,
        driverId: ride.driverId,
        driver: ride.driver,
        origin: ride.origin,
        destination: ride.destination,
        departureTime: ride.departureTime,
        departureWindowMinutes: ride.departureWindowMinutes,
        totalSeats: ride.totalSeats,
        availableSeats: ride.availableSeats - request.seatsRequested,
        fareType: ride.fareType,
        fareAmount: ride.fareAmount,
        studentOnly: ride.studentOnly,
        vehicleInfo: ride.vehicleInfo,
        nonSmoking: ride.nonSmoking,
        status: ride.availableSeats - request.seatsRequested <= 0 ? RideStatus.full : ride.status,
        createdAt: ride.createdAt,
        notes: ride.notes,
      );

      await _cacheRides();
      await _cacheRequests();

      return RideResult(
        success: true,
        message: 'Ride request accepted!',
        request: _activeRequests[requestIndex],
      );
    } catch (e) {
      return RideResult(
        success: false,
        message: 'Failed to accept request: ${e.toString()}',
      );
    }
  }

  // Get rides created by current user
  static Future<List<Ride>> getMyRides() async {
    User? currentUser = await AuthService.getCurrentUser();
    if (currentUser == null) return [];

    await initialize();
    return _activeRides.where((ride) => ride.driverId == currentUser.id).toList();
  }

  // Get ride requests for current user's rides
  static Future<List<RideRequest>> getRideRequests() async {
    User? currentUser = await AuthService.getCurrentUser();
    if (currentUser == null) return [];

    await initialize();
    
    List<String> myRideIds = _activeRides
        .where((ride) => ride.driverId == currentUser.id)
        .map((ride) => ride.id)
        .toList();

    return _activeRequests
        .where((request) => myRideIds.contains(request.rideId))
        .toList();
  }

  // Get ride requests made by current user
  static Future<List<RideRequest>> getMyRequests() async {
    User? currentUser = await AuthService.getCurrentUser();
    if (currentUser == null) return [];

    await initialize();
    return _activeRequests.where((request) => request.riderId == currentUser.id).toList();
  }

  // Start a trip (driver only)
  static Future<RideResult> startTrip(String rideId) async {
    try {
      User? currentUser = await AuthService.getCurrentUser();
      if (currentUser == null) {
        return RideResult(success: false, message: 'User not logged in');
      }

      Ride ride = _activeRides.firstWhere(
        (r) => r.id == rideId,
        orElse: () => throw Exception('Ride not found'),
      );

      if (ride.driverId != currentUser.id) {
        return RideResult(success: false, message: 'Only the driver can start the trip');
      }

      // Get accepted passengers
      List<String> passengerIds = _activeRequests
          .where((req) => req.rideId == rideId && req.status == RideRequestStatus.accepted)
          .map((req) => req.riderId)
          .toList();

      // Create trip
      Trip trip = Trip(
        id: _generateTripId(),
        rideId: rideId,
        driverId: currentUser.id,
        passengerIds: passengerIds,
        startTime: DateTime.now(),
      );

      _activeTrips.add(trip);

      // Update ride status
      int rideIndex = _activeRides.indexWhere((r) => r.id == rideId);
      _activeRides[rideIndex] = Ride(
        id: ride.id,
        driverId: ride.driverId,
        driver: ride.driver,
        origin: ride.origin,
        destination: ride.destination,
        departureTime: ride.departureTime,
        departureWindowMinutes: ride.departureWindowMinutes,
        totalSeats: ride.totalSeats,
        availableSeats: ride.availableSeats,
        fareType: ride.fareType,
        fareAmount: ride.fareAmount,
        studentOnly: ride.studentOnly,
        vehicleInfo: ride.vehicleInfo,
        nonSmoking: ride.nonSmoking,
        status: RideStatus.inProgress,
        createdAt: ride.createdAt,
        notes: ride.notes,
      );

      await _cacheRides();

      return RideResult(
        success: true,
        message: 'Trip started successfully!',
        trip: trip,
      );
    } catch (e) {
      return RideResult(
        success: false,
        message: 'Failed to start trip: ${e.toString()}',
      );
    }
  }

  // Private helper methods
  static String _generateRideId() {
    return 'ride_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1000)}';
  }

  static String _generateRequestId() {
    return 'req_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1000)}';
  }

  static String _generateTripId() {
    return 'trip_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1000)}';
  }

  static String? _validateCreateRideRequest(CreateRideRequest request) {
    if (request.totalSeats < 1 || request.totalSeats > 8) {
      return 'Total seats must be between 1 and 8';
    }
    
    if (request.departureTime.isBefore(DateTime.now())) {
      return 'Departure time cannot be in the past';
    }
    
    if (request.fareType == FareType.fixed && (request.fareAmount == null || request.fareAmount! <= 0)) {
      return 'Fixed fare amount must be greater than 0';
    }
    
    return null;
  }

  static Future<void> _cacheRides() async {
    await StorageService.cacheMyRides(_activeRides);
  }

  static Future<void> _cacheRequests() async {
    await StorageService.cacheMyRequests(_activeRequests);
  }
}

class CreateRideRequest {
  final Location origin;
  final Location destination;
  final DateTime departureTime;
  final int departureWindowMinutes;
  final int totalSeats;
  final FareType fareType;
  final double? fareAmount;
  final bool studentOnly;
  final String? vehicleInfo;
  final bool nonSmoking;
  final String? notes;

  CreateRideRequest({
    required this.origin,
    required this.destination,
    required this.departureTime,
    this.departureWindowMinutes = 15,
    required this.totalSeats,
    required this.fareType,
    this.fareAmount,
    this.studentOnly = false,
    this.vehicleInfo,
    this.nonSmoking = false,
    this.notes,
  });
}

class RideSearchRequest {
  final Location origin;
  final Location destination;
  final DateTime desiredDepartureTime;
  final int timeFlexibilityMinutes;
  final int seatsNeeded;
  final bool ubCommunityOnly;

  RideSearchRequest({
    required this.origin,
    required this.destination,
    required this.desiredDepartureTime,
    this.timeFlexibilityMinutes = 30,
    this.seatsNeeded = 1,
    this.ubCommunityOnly = false,
  });
}

class RideResult {
  final bool success;
  final String message;
  final Ride? ride;
  final RideRequest? request;
  final Trip? trip;

  RideResult({
    required this.success,
    required this.message,
    this.ride,
    this.request,
    this.trip,
  });
}