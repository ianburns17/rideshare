import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wayfare/models/user.dart';
import 'package:wayfare/models/ride.dart';

class StorageService {
  static const String _keyUser = 'current_user';
  static const String _keyLanguage = 'preferred_language';
  static const String _keyOnboarded = 'onboarding_completed';
  static const String _keyMyRides = 'my_rides';
  static const String _keyMyRequests = 'my_requests';
  static const String _keyEmergencyContacts = 'emergency_contacts';

  static SharedPreferences? _prefs;

  static Future<void> init() async {
    _prefs ??= await SharedPreferences.getInstance();
  }

  // User Management
  static Future<void> saveUser(User user) async {
    await init();
    await _prefs!.setString(_keyUser, jsonEncode(user.toJson()));
  }

  static Future<User?> getCurrentUser() async {
    await init();
    final userJson = _prefs!.getString(_keyUser);
    if (userJson != null) {
      return User.fromJson(jsonDecode(userJson));
    }
    return null;
  }

  static Future<void> clearUser() async {
    await init();
    await _prefs!.remove(_keyUser);
  }

  // Language Preferences
  static Future<void> setLanguage(String language) async {
    await init();
    await _prefs!.setString(_keyLanguage, language);
  }

  static Future<String> getLanguage() async {
    await init();
    return _prefs!.getString(_keyLanguage) ?? 'en';
  }

  // Onboarding
  static Future<void> setOnboardingCompleted() async {
    await init();
    await _prefs!.setBool(_keyOnboarded, true);
  }

  static Future<bool> isOnboardingCompleted() async {
    await init();
    return _prefs!.getBool(_keyOnboarded) ?? false;
  }

  // Emergency Contacts
  static Future<void> saveEmergencyContacts(List<String> contacts) async {
    await init();
    await _prefs!.setStringList(_keyEmergencyContacts, contacts);
  }

  static Future<List<String>> getEmergencyContacts() async {
    await init();
    return _prefs!.getStringList(_keyEmergencyContacts) ?? [];
  }

  // Local Ride Cache (for offline functionality)
  static Future<void> cacheMyRides(List<Ride> rides) async {
    await init();
    final ridesJson = rides.map((r) => jsonEncode(r.toJson())).toList();
    await _prefs!.setStringList(_keyMyRides, ridesJson);
  }

  static Future<List<Ride>> getCachedRides() async {
    await init();
    final ridesJson = _prefs!.getStringList(_keyMyRides) ?? [];
    return ridesJson.map((json) => Ride.fromJson(jsonDecode(json))).toList();
  }

  static Future<void> cacheMyRequests(List<RideRequest> requests) async {
    await init();
    final requestsJson = requests.map((r) => jsonEncode(r.toJson())).toList();
    await _prefs!.setStringList(_keyMyRequests, requestsJson);
  }

  static Future<List<RideRequest>> getCachedRequests() async {
    await init();
    final requestsJson = _prefs!.getStringList(_keyMyRequests) ?? [];
    return requestsJson.map((json) => RideRequest.fromJson(jsonDecode(json))).toList();
  }

  // Sample Data Generation for MVP Testing
  static Future<void> generateSampleData() async {
    // Create sample users
    final sampleUsers = [
      User(
        id: 'user_1',
        name: 'María González',
        phone: '+501-623-4567',
        email: 'maria.gonzalez@ub.edu.bz',
        isUbStudent: true,
        ubVerified: true,
        rating: 4.8,
        completedTrips: 15,
        createdAt: DateTime.now().subtract(Duration(days: 30)),
        lastActive: DateTime.now().subtract(Duration(hours: 2)),
        emergencyContacts: ['+501-223-1111', '+501-223-2222'],
        preferences: UserPreferences(
          nonSmokerOnly: true,
          ubCommunityOnly: true,
          preferredGender: 'any',
        ),
      ),
      User(
        id: 'user_2',
        name: 'Carlos Mendez',
        phone: '+501-634-7890',
        isUbStudent: false,
        ubVerified: false,
        rating: 4.5,
        completedTrips: 8,
        createdAt: DateTime.now().subtract(Duration(days: 60)),
        lastActive: DateTime.now().subtract(Duration(minutes: 30)),
        emergencyContacts: ['+501-223-3333'],
        preferences: UserPreferences(
          nonSmokerOnly: false,
          ubCommunityOnly: false,
          preferredGender: 'any',
        ),
      ),
      User(
        id: 'user_3',
        name: 'Ana Rodriguez',
        phone: '+501-645-1234',
        email: 'ana.rodriguez@gmail.com',
        isUbStudent: false,
        ubVerified: false,
        rating: 4.9,
        completedTrips: 22,
        createdAt: DateTime.now().subtract(Duration(days: 90)),
        lastActive: DateTime.now().subtract(Duration(hours: 1)),
        emergencyContacts: ['+501-223-4444', '+501-223-5555'],
        preferences: UserPreferences(
          nonSmokerOnly: true,
          ubCommunityOnly: false,
          preferredGender: 'female',
        ),
      ),
    ];

    // Create sample rides
    final tomorrow = DateTime.now().add(Duration(days: 1));
    final sampleRides = [
      Ride(
        id: 'ride_1',
        driverId: 'user_1',
        origin: Location(
          latitude: 17.1825,
          longitude: -88.7283,
          displayName: 'Armenia Village',
          address: 'Armenia Village, Belize',
        ),
        destination: Location(
          latitude: 17.2513,
          longitude: -88.7651,
          displayName: 'University of Belize',
          address: 'UB Campus, Belmopan',
        ),
        departureTime: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 7, 30),
        totalSeats: 3,
        availableSeats: 2,
        fareType: FareType.suggested,
        fareAmount: 5.0,
        studentOnly: true,
        vehicleInfo: 'Honda Civic - Blue',
        nonSmoking: true,
        createdAt: DateTime.now().subtract(Duration(hours: 6)),
        notes: 'Pickup at Armenia Village bus stop',
      ),
      Ride(
        id: 'ride_2',
        driverId: 'user_2',
        origin: Location(
          latitude: 17.1167,
          longitude: -88.8167,
          displayName: 'Mile 39',
          address: 'Mile 39, Western Highway',
        ),
        destination: Location(
          latitude: 17.2513,
          longitude: -88.7651,
          displayName: 'Belmopan Market',
          address: 'Market Square, Belmopan',
        ),
        departureTime: DateTime(tomorrow.year, tomorrow.month, tomorrow.day, 5, 0),
        totalSeats: 4,
        availableSeats: 3,
        fareType: FareType.fixed,
        fareAmount: 8.0,
        studentOnly: false,
        vehicleInfo: 'Toyota Hilux - White',
        nonSmoking: false,
        createdAt: DateTime.now().subtract(Duration(hours: 12)),
        notes: 'Early morning trip for market vendors',
      ),
    ];

    // Save sample data
    await _prefs!.setString('sample_users', jsonEncode(sampleUsers.map((u) => u.toJson()).toList()));
    await _prefs!.setString('sample_rides', jsonEncode(sampleRides.map((r) => r.toJson()).toList()));
  }

  static Future<List<User>> getSampleUsers() async {
    await init();
    final usersJson = _prefs!.getString('sample_users');
    if (usersJson != null) {
      final usersList = jsonDecode(usersJson) as List;
      return usersList.map((json) => User.fromJson(json)).toList();
    }
    return [];
  }

  static Future<List<Ride>> getSampleRides() async {
    await init();
    final ridesJson = _prefs!.getString('sample_rides');
    if (ridesJson != null) {
      final ridesList = jsonDecode(ridesJson) as List;
      return ridesList.map((json) => Ride.fromJson(json)).toList();
    }
    return [];
  }
}