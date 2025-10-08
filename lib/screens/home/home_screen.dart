import 'package:flutter/material.dart';
import 'package:wayfare/models/user.dart';
import 'package:wayfare/screens/auth/login_screen.dart';
import 'package:wayfare/screens/rides/find_ride_screen.dart';
import 'package:wayfare/screens/rides/post_ride_screen.dart';
import 'package:wayfare/screens/rides/my_trips_screen.dart';
import 'package:wayfare/screens/profile/profile_screen.dart';
import 'package:wayfare/services/auth_service.dart';
import 'package:wayfare/services/storage_service.dart';
import 'package:wayfare/utils/constants.dart';
import 'package:wayfare/widgets/community_toggle.dart';
import 'package:wayfare/widgets/safety_button.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  User? _currentUser;
  String _currentLanguage = 'en';
  bool _ubCommunityMode = false;
  int _selectedIndex = 0;
  
  final PageController _pageController = PageController();

  @override
  void initState() {
    super.initState();
    _loadUserAndSettings();
  }

  void _loadUserAndSettings() async {
    User? user = await AuthService.getCurrentUser();
    String language = await StorageService.getLanguage();
    
    setState(() {
      _currentUser = user;
      _currentLanguage = language;
      _ubCommunityMode = user?.preferences.ubCommunityOnly ?? false;
    });

    // If no user logged in, redirect to login
    if (user == null) {
      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const LoginScreen(),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_currentUser == null) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Icon(
              Icons.directions_car,
              color: Theme.of(context).primaryColor,
            ),
            const SizedBox(width: 8),
            Text(
              LocalizedStrings.get('app_name', _currentLanguage),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).primaryColor,
              ),
            ),
          ],
        ),
        actions: [
          // Community Toggle
          CommunityToggle(
            isUbMode: _ubCommunityMode,
            isUbStudent: _currentUser!.ubVerified,
            language: _currentLanguage,
            onToggle: (isUbMode) {
              setState(() {
                _ubCommunityMode = isUbMode;
              });
            },
          ),
          const SizedBox(width: 8),
          
          // Profile Avatar
          GestureDetector(
            onTap: () => _navigateToProfile(),
            child: CircleAvatar(
              radius: 18,
              backgroundColor: Theme.of(context).primaryColor,
              child: _currentUser!.profilePhotoUrl != null
                  ? ClipOval(
                      child: Image.network(
                        _currentUser!.profilePhotoUrl!,
                        width: 36,
                        height: 36,
                        fit: BoxFit.cover,
                      ),
                    )
                  : Text(
                      _currentUser!.name.isNotEmpty 
                          ? _currentUser!.name[0].toUpperCase()
                          : '?',
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          // Welcome Section
          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${_currentLanguage == 'en' ? 'Hi' : 'Hola'}, ${_currentUser!.name.split(' ')[0]}!',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _ubCommunityMode
                      ? LocalizedStrings.get('ub_community', _currentLanguage)
                      : LocalizedStrings.get('open_community', _currentLanguage),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).primaryColor,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Icon(
                      Icons.star,
                      color: Colors.orange[600],
                      size: 16,
                    ),
                    const SizedBox(width: 4),
                    Text(
                      '${_currentUser!.rating.toStringAsFixed(1)} • ${_currentUser!.completedTrips} ${_currentLanguage == 'en' ? 'trips' : 'viajes'}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const Spacer(),
                    if (_currentUser!.ubVerified)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.blue[100],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.verified, size: 12, color: Colors.blue[700]),
                            const SizedBox(width: 4),
                            Text(
                              'UB',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.blue[700],
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
          
          // Main Action Buttons
          Expanded(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  // Find Ride Button
                  _buildMainActionButton(
                    context: context,
                    icon: Icons.search,
                    title: LocalizedStrings.get('find_ride', _currentLanguage),
                    subtitle: _currentLanguage == 'en' 
                        ? 'Find available rides near you'
                        : 'Encuentra viajes disponibles cerca',
                    color: Theme.of(context).primaryColor,
                    onTap: () => _navigateToFindRide(),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Offer Ride Button
                  _buildMainActionButton(
                    context: context,
                    icon: Icons.add_circle,
                    title: LocalizedStrings.get('offer_ride', _currentLanguage),
                    subtitle: _currentLanguage == 'en' 
                        ? 'Share your journey with others'
                        : 'Comparte tu viaje con otros',
                    color: Theme.of(context).colorScheme.secondary,
                    onTap: () => _navigateToPostRide(),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Quick Access Row
                  Row(
                    children: [
                      Expanded(
                        child: _buildQuickActionButton(
                          context: context,
                          icon: Icons.history,
                          title: LocalizedStrings.get('my_trips', _currentLanguage),
                          onTap: () => _navigateToMyTrips(),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildQuickActionButton(
                          context: context,
                          icon: Icons.person,
                          title: LocalizedStrings.get('profile', _currentLanguage),
                          onTap: () => _navigateToProfile(),
                        ),
                      ),
                    ],
                  ),
                  
                  const Spacer(),
                  
                  // Emergency SOS Button
                  SafetyButton(
                    currentUser: _currentUser!,
                    language: _currentLanguage,
                  ),
                  
                  const SizedBox(height: 16),
                  
                  // Safety Message
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.green[50],
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: Colors.green[200]!),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.security,
                          color: Colors.green[700],
                          size: 20,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            LocalizedStrings.get('safety_first', _currentLanguage),
                            style: TextStyle(
                              color: Colors.green[800],
                              fontWeight: FontWeight.w500,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainActionButton({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 28,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: color,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton({
    required BuildContext context,
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
        decoration: BoxDecoration(
          color: Colors.grey[100],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[300]!),
        ),
        child: Column(
          children: [
            Icon(
              icon,
              color: Theme.of(context).primaryColor,
              size: 32,
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  void _navigateToFindRide() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => FindRideScreen(
          ubCommunityMode: _ubCommunityMode,
          currentUser: _currentUser!,
          language: _currentLanguage,
        ),
      ),
    );
  }

  void _navigateToPostRide() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => PostRideScreen(
          currentUser: _currentUser!,
          language: _currentLanguage,
        ),
      ),
    );
  }

  void _navigateToMyTrips() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => MyTripsScreen(
          currentUser: _currentUser!,
          language: _currentLanguage,
        ),
      ),
    );
  }

  void _navigateToProfile() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => ProfileScreen(
          currentUser: _currentUser!,
          language: _currentLanguage,
        ),
      ),
    ).then((_) {
      // Reload user data when returning from profile
      _loadUserAndSettings();
    });
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
}