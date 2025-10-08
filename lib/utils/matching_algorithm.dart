import 'dart:math' as math;
import 'package:wayfare/models/ride.dart';
import 'package:wayfare/utils/constants.dart';

class MatchingAlgorithm {
  /// Calculate distance between two points using Haversine formula
  static double haversineDistance(double lat1, double lon1, double lat2, double lon2) {
    const double earthRadiusKm = 6371.0;
    
    double dLat = _degreesToRadians(lat2 - lat1);
    double dLon = _degreesToRadians(lon2 - lon1);
    
    double a = math.sin(dLat / 2) * math.sin(dLat / 2) +
        math.cos(_degreesToRadians(lat1)) *
        math.cos(_degreesToRadians(lat2)) *
        math.sin(dLon / 2) *
        math.sin(dLon / 2);
    
    double c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a));
    return earthRadiusKm * c;
  }

  static double _degreesToRadians(double degrees) {
    return degrees * (math.pi / 180);
  }

  /// Find matching rides for a rider request
  static List<RideMatch> findMatches(RideRequest request, List<Ride> availableRides) {
    List<RideMatch> matches = [];
    
    for (Ride ride in availableRides) {
      // Skip if no available seats
      if (ride.availableSeats < request.seatsRequested) continue;
      
      // Skip if student-only ride and requester not verified
      if (ride.studentOnly && request.rider?.ubVerified != true) continue;
      
      // Step 1: Spatial filter
      double originDistance = haversineDistance(
        request.origin.latitude,
        request.origin.longitude,
        ride.origin.latitude,
        ride.origin.longitude,
      );
      
      double destinationDistance = haversineDistance(
        request.destination.latitude,
        request.destination.longitude,
        ride.destination.latitude,
        ride.destination.longitude,
      );
      
      // Both origin and destination should be within reasonable distance
      if (originDistance > AppConstants.maxSearchRadiusKm || 
          destinationDistance > AppConstants.maxSearchRadiusKm) continue;
      
      // Step 2: Temporal filter
      int timeDifferenceMinutes = ride.departureTime.difference(request.desiredDepartureTime).inMinutes.abs();
      int maxTimeDifference = ride.departureWindowMinutes + (request.timeFlexibilityMinutes ?? 30);
      
      if (timeDifferenceMinutes > maxTimeDifference) continue;
      
      // Step 3: Route similarity and detour calculation
      double directDistance = haversineDistance(
        ride.origin.latitude,
        ride.origin.longitude,
        ride.destination.latitude,
        ride.destination.longitude,
      );
      
      // Calculate detour: origin -> pickup -> destination -> dropoff
      double detourDistance = originDistance + 
                              haversineDistance(
                                request.origin.latitude,
                                request.origin.longitude,
                                request.destination.latitude,
                                request.destination.longitude,
                              ) + 
                              destinationDistance;
      
      double detourPercentage = directDistance > 0 ? 
          ((detourDistance - directDistance) / directDistance) * 100 : 0;
      
      if (detourPercentage > AppConstants.maxDetourPercentage) continue;
      
      // Step 4: Calculate compatibility score
      double score = _calculateCompatibilityScore(request, ride, 
          originDistance, destinationDistance, timeDifferenceMinutes, detourPercentage);
      
      matches.add(RideMatch(
        ride: ride,
        compatibilityScore: score,
        originDistanceKm: originDistance,
        destinationDistanceKm: destinationDistance,
        timeDifferenceMinutes: timeDifferenceMinutes,
        estimatedDetourMinutes: (detourPercentage / 100 * directDistance / 60 * 60).round(),
        detourPercentage: detourPercentage,
      ));
    }
    
    // Sort by compatibility score (highest first)
    matches.sort((a, b) => b.compatibilityScore.compareTo(a.compatibilityScore));
    
    return matches.take(10).toList(); // Return top 10 matches
  }

  static double _calculateCompatibilityScore(
    RideRequest request, 
    Ride ride, 
    double originDistance, 
    double destinationDistance,
    int timeDifference,
    double detourPercentage,
  ) {
    double score = 0;
    
    // Base compatibility score
    score += 50;
    
    // Time proximity bonus (max 25 points)
    score += math.max(0, 25 - (timeDifference / 2));
    
    // Distance proximity bonus (max 20 points)
    double avgDistance = (originDistance + destinationDistance) / 2;
    score += math.max(0, 20 - avgDistance);
    
    // Detour penalty (subtract based on detour percentage)
    score -= detourPercentage * 0.5;
    
    // Verification bonuses
    if (ride.driver?.ubVerified == true) score += 15;
    if ((ride.driver?.completedTrips ?? 0) > 0) score += 10;
    
    // Rating bonus (1-5 stars -> 0-20 points)
    if (ride.driver?.rating != null) {
      score += (ride.driver!.rating - 1) * 5;
    }
    
    // Preference matches
    if (request.rider?.preferences.preferredGender != null &&
        request.rider?.preferences.preferredGender == ride.driver?.preferences.preferredGender) {
      score += 10;
    }
    
    if (request.rider?.preferences.nonSmokerOnly == true && ride.nonSmoking) {
      score += 8;
    }
    
    // Student community bonus
    if (ride.studentOnly && request.rider?.ubVerified == true) {
      score += 12;
    }
    
    // Previous interactions bonus (if they've ridden together before)
    // This would require tracking ride history - simplified for MVP
    
    return math.max(0, score); // Ensure score doesn't go negative
  }

  /// Suggest alternative options when no direct matches found
  static List<AlternativeOption> suggestAlternatives(
    RideRequest request, 
    List<Ride> allRides
  ) {
    List<AlternativeOption> alternatives = [];
    
    // Find rides with flexible timing (±2 hours)
    for (Ride ride in allRides) {
      int timeDifference = ride.departureTime.difference(request.desiredDepartureTime).inMinutes.abs();
      
      if (timeDifference <= 120 && timeDifference > (ride.departureWindowMinutes + 30)) {
        double score = _calculateCompatibilityScore(request, ride, 0, 0, timeDifference, 0);
        
        alternatives.add(AlternativeOption(
          type: AlternativeType.flexibleTime,
          ride: ride,
          score: score,
          suggestion: timeDifference > 60 
              ? 'Ride available ${(timeDifference / 60).round()} hours ${timeDifference > 0 ? "later" : "earlier"}'
              : 'Ride available $timeDifference minutes ${timeDifference > 0 ? "later" : "earlier"}',
        ));
      }
    }
    
    // Sort alternatives by score
    alternatives.sort((a, b) => b.score.compareTo(a.score));
    
    return alternatives.take(3).toList();
  }
}

class RideMatch {
  final Ride ride;
  final double compatibilityScore;
  final double originDistanceKm;
  final double destinationDistanceKm;
  final int timeDifferenceMinutes;
  final int estimatedDetourMinutes;
  final double detourPercentage;

  RideMatch({
    required this.ride,
    required this.compatibilityScore,
    required this.originDistanceKm,
    required this.destinationDistanceKm,
    required this.timeDifferenceMinutes,
    required this.estimatedDetourMinutes,
    required this.detourPercentage,
  });
}

class AlternativeOption {
  final AlternativeType type;
  final Ride ride;
  final double score;
  final String suggestion;

  AlternativeOption({
    required this.type,
    required this.ride,
    required this.score,
    required this.suggestion,
  });
}

enum AlternativeType {
  flexibleTime,
  nearbyLocation,
  differentRoute,
}

// Extension to RideRequest for matching algorithm
extension RideRequestMatching on RideRequest {
  Location get origin => Location(
    latitude: 17.2513, // Default to Belmopan - would be set by user
    longitude: -88.7651,
    displayName: 'Current Location',
  );
  
  Location get destination => Location(
    latitude: 17.2513, // Default - would be set by user
    longitude: -88.7651,
    displayName: 'Destination',
  );
  
  DateTime get desiredDepartureTime => createdAt; // Simplified for MVP
  
  int? get timeFlexibilityMinutes => 30; // Default flexibility
}