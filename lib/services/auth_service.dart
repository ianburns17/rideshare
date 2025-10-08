import 'dart:math';
import 'package:wayfare/models/user.dart';
import 'package:wayfare/services/storage_service.dart';

class AuthService {
  static User? _currentUser;
  static final Map<String, String> _otpStorage = {}; // In production, this would be server-side
  static final Random _random = Random();

  // Get current authenticated user
  static Future<User?> getCurrentUser() async {
    _currentUser ??= await StorageService.getCurrentUser();
    return _currentUser;
  }

  // Send OTP to phone number
  static Future<AuthResult> sendOTP(String phoneNumber) async {
    try {
      // Validate phone number format (Belize: +501-XXX-XXXX)
      if (!_isValidBelizePhone(phoneNumber)) {
        return AuthResult(
          success: false,
          message: 'Invalid phone number format. Use +501-XXX-XXXX format.',
        );
      }

      // Generate 6-digit OTP
      String otp = _generateOTP();
      
      // Store OTP (in production, this would be sent via SMS service)
      _otpStorage[phoneNumber] = otp;
      
      // For MVP testing, we'll show the OTP in the result message
      return AuthResult(
        success: true,
        message: 'OTP sent successfully. Test OTP: $otp',
        data: {'otp': otp}, // Remove this in production
      );
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Failed to send OTP: ${e.toString()}',
      );
    }
  }

  // Verify OTP and login/register user
  static Future<AuthResult> verifyOTP(String phoneNumber, String otp, {String? name}) async {
    try {
      // Check if OTP is valid
      if (_otpStorage[phoneNumber] != otp) {
        return AuthResult(
          success: false,
          message: 'Invalid verification code',
        );
      }

      // Remove used OTP
      _otpStorage.remove(phoneNumber);

      // Check if user exists
      User? existingUser = await _findUserByPhone(phoneNumber);
      
      if (existingUser != null) {
        // Login existing user
        existingUser = existingUser.copyWith(lastActive: DateTime.now());
        await _saveAndSetCurrentUser(existingUser);
        
        return AuthResult(
          success: true,
          message: 'Welcome back!',
          user: existingUser,
        );
      } else {
        // Register new user
        if (name == null || name.trim().isEmpty) {
          return AuthResult(
            success: false,
            message: 'Name is required for new users',
          );
        }

        User newUser = User(
          id: _generateUserId(),
          name: name.trim(),
          phone: phoneNumber,
          createdAt: DateTime.now(),
          lastActive: DateTime.now(),
          preferences: UserPreferences(),
        );

        await _saveAndSetCurrentUser(newUser);
        
        return AuthResult(
          success: true,
          message: 'Account created successfully!',
          user: newUser,
        );
      }
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Verification failed: ${e.toString()}',
      );
    }
  }

  // Verify UB student status
  static Future<AuthResult> verifyUBStudent(String email) async {
    try {
      User? currentUser = await getCurrentUser();
      if (currentUser == null) {
        return AuthResult(success: false, message: 'User not logged in');
      }

      // Check if email is UB domain
      if (!email.toLowerCase().endsWith('@ub.edu.bz')) {
        return AuthResult(
          success: false,
          message: 'Please use your UB student email (@ub.edu.bz)',
        );
      }

      // In production, this would send verification email to UB address
      // For MVP, we'll simulate verification
      User updatedUser = User(
        id: currentUser.id,
        name: currentUser.name,
        phone: currentUser.phone,
        email: email,
        isUbStudent: true,
        ubVerified: true, // In production, this would be false until email verified
        profilePhotoUrl: currentUser.profilePhotoUrl,
        rating: currentUser.rating,
        completedTrips: currentUser.completedTrips,
        createdAt: currentUser.createdAt,
        lastActive: DateTime.now(),
        emergencyContacts: currentUser.emergencyContacts,
        preferredLanguage: currentUser.preferredLanguage,
        preferences: currentUser.preferences,
      );

      await _saveAndSetCurrentUser(updatedUser);

      return AuthResult(
        success: true,
        message: 'UB student verification completed!',
        user: updatedUser,
      );
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'UB verification failed: ${e.toString()}',
      );
    }
  }

  // Update user profile
  static Future<AuthResult> updateProfile(User updatedUser) async {
    try {
      await _saveAndSetCurrentUser(updatedUser);
      return AuthResult(
        success: true,
        message: 'Profile updated successfully',
        user: updatedUser,
      );
    } catch (e) {
      return AuthResult(
        success: false,
        message: 'Failed to update profile: ${e.toString()}',
      );
    }
  }

  // Logout
  static Future<void> logout() async {
    _currentUser = null;
    await StorageService.clearUser();
  }

  // Private helper methods
  static bool _isValidBelizePhone(String phone) {
    // Belize phone format: +501-XXX-XXXX or 501-XXX-XXXX
    RegExp phoneRegex = RegExp(r'^(\+?501)?[-\s]?[0-9]{3}[-\s]?[0-9]{4}$');
    return phoneRegex.hasMatch(phone.trim());
  }

  static String _generateOTP() {
    return (_random.nextInt(900000) + 100000).toString(); // 6-digit OTP
  }

  static String _generateUserId() {
    return 'user_${DateTime.now().millisecondsSinceEpoch}_${_random.nextInt(1000)}';
  }

  static Future<User?> _findUserByPhone(String phoneNumber) async {
    // In production, this would query the backend
    // For MVP, check sample users and stored users
    List<User> sampleUsers = await StorageService.getSampleUsers();
    
    for (User user in sampleUsers) {
      if (user.phone == phoneNumber) {
        return user;
      }
    }
    
    return null; // User not found
  }

  static Future<void> _saveAndSetCurrentUser(User user) async {
    _currentUser = user;
    await StorageService.saveUser(user);
  }
}

class AuthResult {
  final bool success;
  final String message;
  final User? user;
  final Map<String, dynamic>? data;

  AuthResult({
    required this.success,
    required this.message,
    this.user,
    this.data,
  });
}

// Extension to add copyWith method to User model
extension UserCopyWith on User {
  User copyWith({
    String? id,
    String? name,
    String? phone,
    String? email,
    bool? isUbStudent,
    bool? ubVerified,
    String? profilePhotoUrl,
    double? rating,
    int? completedTrips,
    DateTime? createdAt,
    DateTime? lastActive,
    List<String>? emergencyContacts,
    String? preferredLanguage,
    UserPreferences? preferences,
  }) {
    return User(
      id: id ?? this.id,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      email: email ?? this.email,
      isUbStudent: isUbStudent ?? this.isUbStudent,
      ubVerified: ubVerified ?? this.ubVerified,
      profilePhotoUrl: profilePhotoUrl ?? this.profilePhotoUrl,
      rating: rating ?? this.rating,
      completedTrips: completedTrips ?? this.completedTrips,
      createdAt: createdAt ?? this.createdAt,
      lastActive: lastActive ?? this.lastActive,
      emergencyContacts: emergencyContacts ?? this.emergencyContacts,
      preferredLanguage: preferredLanguage ?? this.preferredLanguage,
      preferences: preferences ?? this.preferences,
    );
  }
}