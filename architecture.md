# Wayfare Carpooling App - Architecture Document

## Overview
Wayfare is a community-driven carpooling platform for Belmopan, Belize, serving both University of Belize (UB) students and local community members. The app prioritizes safety, simplicity, and trust.

## Core Features (MVP)
1. **Authentication**: Phone-based SMS OTP system
2. **User Verification**: UB student verification via email or ID upload
3. **Dual Communities**: "UB Community" and "Open Community" sections
4. **Ride Management**: Post rides (drivers) and request rides (passengers)
5. **Matching Engine**: Intelligent ride matching based on location, time, and preferences
6. **Safety Features**: Emergency SOS, user reporting, rating system
7. **Communication**: In-app messaging with masked phone relay
8. **Bilingual Support**: English and Spanish interface

## Technical Architecture

### Data Models
- **User**: Profile, verification status, ratings, preferences
- **Vehicle**: Driver's vehicle information and verification
- **Ride**: Ride offers with origin, destination, timing, seats
- **RideRequest**: Passenger requests to join rides
- **Trip**: Completed ride records with ratings
- **Report**: Safety incident reporting system

### File Structure
```
lib/
├── main.dart                 # App entry point
├── theme.dart               # Custom themes and colors
├── models/                  # Data models
│   ├── user.dart
│   ├── ride.dart
│   ├── vehicle.dart
│   └── trip.dart
├── services/               # Business logic and API calls
│   ├── auth_service.dart
│   ├── ride_service.dart
│   ├── location_service.dart
│   └── storage_service.dart
├── screens/               # UI screens
│   ├── auth/
│   │   ├── login_screen.dart
│   │   ├── otp_screen.dart
│   │   └── verification_screen.dart
│   ├── home/
│   │   └── home_screen.dart
│   ├── rides/
│   │   ├── post_ride_screen.dart
│   │   ├── find_ride_screen.dart
│   │   └── ride_details_screen.dart
│   └── profile/
│       └── profile_screen.dart
├── widgets/               # Reusable UI components
│   ├── community_toggle.dart
│   ├── ride_card.dart
│   ├── safety_button.dart
│   └── rating_widget.dart
└── utils/                # Utilities and helpers
    ├── constants.dart
    ├── validators.dart
    ├── localizations.dart
    └── matching_algorithm.dart
```

## Implementation Priority
1. **Phase 1**: Authentication, basic ride posting/finding, simple matching
2. **Phase 2**: Enhanced safety features, messaging system, ratings
3. **Phase 3**: Admin dashboard, advanced analytics, payment integration

## Development Timeline (8 weeks)
- **Week 1-2**: Authentication, user models, basic navigation
- **Week 3-4**: Ride posting/finding, location services
- **Week 5-6**: Matching algorithm, messaging, safety features
- **Week 7-8**: Testing, UI polish, bilingual support, deployment prep

## Key Design Principles
- **Simplicity First**: Large buttons, minimal screens for low digital literacy users
- **Safety Priority**: Verification badges, SOS button, reporting system
- **Community Focus**: Separate UB/Open sections for appropriate matching
- **Local Context**: Belize timezone, Spanish translation, local routes