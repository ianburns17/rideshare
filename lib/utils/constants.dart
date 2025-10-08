// Common locations in Belize for autocomplete
class BelizeLocations {
  static const Map<String, List<double>> commonPlaces = {
    // Belmopan Area
    'University of Belize': [17.2513, -88.7651],
    'Belmopan Market': [17.2513, -88.7651],
    'Government Complex': [17.2519, -88.7622],
    'Belmopan Bus Terminal': [17.2503, -88.7658],
    
    // Villages and Towns
    'Armenia Village': [17.1825, -88.7283],
    'Roaring Creek': [17.2133, -88.8767],
    'Teakettle': [17.1167, -88.8667],
    'Spanish Lookout': [17.3167, -88.9500],
    'Mile 39': [17.1167, -88.8167],
    
    // Belize City Area
    'Belize City': [17.5045, -88.1962],
    'Philip Goldson International Airport': [17.5392, -88.3081],
    
    // Other Major Towns
    'San Ignacio': [17.1594, -89.0697],
    'Benque Viejo': [17.0833, -89.1333],
    'Dangriga': [16.9700, -88.2331],
  };
  
  static List<String> get locationNames => commonPlaces.keys.toList();
}

class AppConstants {
  static const String appName = 'Dih Ride share';
  static const String appVersion = '1.0.0';
  
  // Time constants
  static const int defaultDepartureWindowMinutes = 15;
  static const int maxSearchRadiusKm = 20;
  static const int maxDetourPercentage = 30;
  
  // User limits
  static const int maxSeatsPerRide = 8;
  static const int minRatingForDisplay = 1;
  static const int maxRatingForDisplay = 5;
  
  // Emergency
  static const String emergencyNumber = '911';
  static const String supportPhone = '+501-223-1234';
  
  // Verification
  static const String ubEmailDomain = '@ub.edu.bz';
  
  // Fare limits (in BZD)
  static const double maxFareAmount = 50.0;
  static const double suggestedFarePerKm = 0.30;
}

class LocalizedStrings {
  static const Map<String, Map<String, String>> strings = {
    'en': {
      // Common
      'app_name': 'Dih Ride share',
      'continue': 'Continue',
      'cancel': 'Cancel',
      'save': 'Save',
      'loading': 'Loading...',
      'error': 'Error',
      'success': 'Success',
      'confirm': 'Confirm',
      'yes': 'Yes',
      'no': 'No',
      
      // Auth
      'welcome': 'Welcome to Dih Ride share',
      'phone_number': 'Phone Number',
      'enter_phone': 'Enter your phone number',
      'verify_phone': 'Verify Phone',
      'enter_otp': 'Enter verification code',
      'resend_code': 'Resend Code',
      'invalid_otp': 'Invalid verification code',
      
      // Navigation
      'find_ride': 'Find Ride',
      'offer_ride': 'Offer Ride',
      'my_trips': 'My Trips',
      'profile': 'Profile',
      
      // Communities
      'ub_community': 'UB Community',
      'open_community': 'Open Community',
      'student_only': 'Students Only',
      
      // Ride Details
      'departure_time': 'Departure Time',
      'available_seats': 'Available Seats',
      'fare': 'Fare',
      'free_ride': 'Free',
      'driver': 'Driver',
      'passenger': 'Passenger',
      
      // Safety
      'emergency': 'Emergency',
      'report_user': 'Report User',
      'safety_first': 'Your safety is our priority',
      'sos_button': 'Emergency SOS',
      
      // Ratings
      'rate_trip': 'Rate this trip',
      'leave_review': 'Leave a review (optional)',
      'rating': 'Rating',
    },
    'es': {
      // Common
      'app_name': 'Dih Ride share',
      'continue': 'Continuar',
      'cancel': 'Cancelar',
      'save': 'Guardar',
      'loading': 'Cargando...',
      'error': 'Error',
      'success': 'Éxito',
      'confirm': 'Confirmar',
      'yes': 'Sí',
      'no': 'No',
      
      // Auth
      'welcome': 'Bienvenido a Dih Ride share',
      'phone_number': 'Número de Teléfono',
      'enter_phone': 'Ingrese su número de teléfono',
      'verify_phone': 'Verificar Teléfono',
      'enter_otp': 'Ingrese el código de verificación',
      'resend_code': 'Reenviar Código',
      'invalid_otp': 'Código de verificación inválido',
      
      // Navigation
      'find_ride': 'Buscar Viaje',
      'offer_ride': 'Ofrecer Viaje',
      'my_trips': 'Mis Viajes',
      'profile': 'Perfil',
      
      // Communities
      'ub_community': 'Comunidad UB',
      'open_community': 'Comunidad Abierta',
      'student_only': 'Solo Estudiantes',
      
      // Ride Details
      'departure_time': 'Hora de Salida',
      'available_seats': 'Asientos Disponibles',
      'fare': 'Tarifa',
      'free_ride': 'Gratis',
      'driver': 'Conductor',
      'passenger': 'Pasajero',
      
      // Safety
      'emergency': 'Emergencia',
      'report_user': 'Reportar Usuario',
      'safety_first': 'Tu seguridad es nuestra prioridad',
      'sos_button': 'SOS Emergencia',
      
      // Ratings
      'rate_trip': 'Calificar este viaje',
      'leave_review': 'Dejar una reseña (opcional)',
      'rating': 'Calificación',
    },
  };
  
  static String get(String key, String locale) {
    return strings[locale]?[key] ?? strings['en']?[key] ?? key;
  }
}