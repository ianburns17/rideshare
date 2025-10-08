import 'package:flutter/material.dart';
import 'package:wayfare/models/user.dart';
import 'package:wayfare/screens/home/home_screen.dart';
import 'package:wayfare/services/auth_service.dart';
import 'package:wayfare/services/storage_service.dart';
import 'package:wayfare/utils/constants.dart';

class ProfileSetupScreen extends StatefulWidget {
  final User user;
  final String language;

  const ProfileSetupScreen({
    super.key,
    required this.user,
    required this.language,
  });

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _emergencyController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  
  bool _isLoading = false;
  bool _isUbStudent = false;
  bool _nonSmokerOnly = false;
  bool _shareLocation = true;
  String _preferredGender = 'any';
  List<String> _emergencyContacts = [];

  @override
  void initState() {
    super.initState();
    _nameController.text = widget.user.name;
    _emailController.text = widget.user.email ?? '';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: 20),
                
                // Header
                Icon(
                  Icons.person_add,
                  size: 80,
                  color: Theme.of(context).primaryColor,
                ),
                
                const SizedBox(height: 24),
                
                Text(
                  widget.language == 'en'
                      ? 'Complete Your Profile'
                      : 'Completa tu Perfil',
                  style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 8),
                
                Text(
                  widget.language == 'en'
                      ? 'Help others know who they\'re riding with'
                      : 'Ayuda a otros a saber con quién van',
                  style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: Colors.grey[600],
                  ),
                  textAlign: TextAlign.center,
                ),
                
                const SizedBox(height: 40),
                
                // Full Name
                TextFormField(
                  controller: _nameController,
                  decoration: InputDecoration(
                    labelText: widget.language == 'en' ? 'Full Name' : 'Nombre Completo',
                    prefixIcon: const Icon(Icons.person),
                    border: const OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return widget.language == 'en' 
                          ? 'Name is required'
                          : 'Nombre es requerido';
                    }
                    return null;
                  },
                  style: const TextStyle(fontSize: 16),
                ),
                
                const SizedBox(height: 20),
                
                // UB Student Toggle
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.blue[50],
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.blue[200]!),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.school, color: Colors.blue[700]),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text(
                              widget.language == 'en'
                                  ? 'University of Belize Student'
                                  : 'Estudiante Universidad de Belice',
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 16,
                              ),
                            ),
                          ),
                          Switch(
                            value: _isUbStudent,
                            onChanged: (value) {
                              setState(() {
                                _isUbStudent = value;
                              });
                            },
                          ),
                        ],
                      ),
                      
                      if (_isUbStudent) ...[
                        const SizedBox(height: 16),
                        TextFormField(
                          controller: _emailController,
                          decoration: InputDecoration(
                            labelText: widget.language == 'en' 
                                ? 'UB Student Email' 
                                : 'Email Estudiante UB',
                            hintText: 'ejemplo@ub.edu.bz',
                            prefixIcon: const Icon(Icons.email),
                            border: const OutlineInputBorder(),
                            filled: true,
                            fillColor: Colors.white,
                          ),
                          keyboardType: TextInputType.emailAddress,
                          validator: _isUbStudent ? (value) {
                            if (value == null || value.trim().isEmpty) {
                              return widget.language == 'en' 
                                  ? 'UB email is required'
                                  : 'Email UB es requerido';
                            }
                            if (!value.toLowerCase().endsWith('@ub.edu.bz')) {
                              return widget.language == 'en'
                                  ? 'Must use @ub.edu.bz email'
                                  : 'Debe usar email @ub.edu.bz';
                            }
                            return null;
                          } : null,
                        ),
                      ],
                    ],
                  ),
                ),
                
                const SizedBox(height: 24),
                
                // Preferences Section
                Text(
                  widget.language == 'en' ? 'Ride Preferences' : 'Preferencias de Viaje',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Gender Preference
                DropdownButtonFormField<String>(
                  value: _preferredGender,
                  decoration: InputDecoration(
                    labelText: widget.language == 'en' 
                        ? 'Preferred to ride with'
                        : 'Preferencia para viajar',
                    prefixIcon: const Icon(Icons.people),
                    border: const OutlineInputBorder(),
                    filled: true,
                    fillColor: Colors.grey[50],
                  ),
                  items: [
                    DropdownMenuItem(
                      value: 'any',
                      child: Text(widget.language == 'en' ? 'Anyone' : 'Cualquiera'),
                    ),
                    DropdownMenuItem(
                      value: 'male',
                      child: Text(widget.language == 'en' ? 'Males only' : 'Solo hombres'),
                    ),
                    DropdownMenuItem(
                      value: 'female',
                      child: Text(widget.language == 'en' ? 'Females only' : 'Solo mujeres'),
                    ),
                  ],
                  onChanged: (value) {
                    setState(() {
                      _preferredGender = value!;
                    });
                  },
                ),
                
                const SizedBox(height: 16),
                
                // Non-smoker preference
                CheckboxListTile(
                  title: Text(
                    widget.language == 'en' 
                        ? 'Non-smoking rides only'
                        : 'Solo viajes sin fumar',
                  ),
                  subtitle: Text(
                    widget.language == 'en'
                        ? 'Prefer rides where smoking is not allowed'
                        : 'Prefiero viajes donde no se permita fumar',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  value: _nonSmokerOnly,
                  onChanged: (value) {
                    setState(() {
                      _nonSmokerOnly = value!;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.trailing,
                ),
                
                // Location sharing
                CheckboxListTile(
                  title: Text(
                    widget.language == 'en' 
                        ? 'Share location during trips'
                        : 'Compartir ubicación durante viajes',
                  ),
                  subtitle: Text(
                    widget.language == 'en'
                        ? 'For safety and coordination'
                        : 'Para seguridad y coordinación',
                    style: TextStyle(color: Colors.grey[600]),
                  ),
                  value: _shareLocation,
                  onChanged: (value) {
                    setState(() {
                      _shareLocation = value!;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.trailing,
                ),
                
                const SizedBox(height: 24),
                
                // Emergency Contact Section
                Text(
                  widget.language == 'en' ? 'Emergency Contact' : 'Contacto de Emergencia',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                
                const SizedBox(height: 16),
                
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _emergencyController,
                        decoration: InputDecoration(
                          labelText: widget.language == 'en' 
                              ? 'Emergency Phone'
                              : 'Teléfono de Emergencia',
                          hintText: '+501-XXX-XXXX',
                          prefixIcon: const Icon(Icons.emergency),
                          border: const OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.grey[50],
                        ),
                        keyboardType: TextInputType.phone,
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      onPressed: _addEmergencyContact,
                      icon: const Icon(Icons.add_circle),
                      color: Theme.of(context).primaryColor,
                      iconSize: 32,
                    ),
                  ],
                ),
                
                if (_emergencyContacts.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  ...(_emergencyContacts.asMap().entries.map((entry) {
                    int index = entry.key;
                    String contact = entry.value;
                    
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 4),
                      child: Row(
                        children: [
                          Icon(Icons.phone, color: Colors.green[600], size: 16),
                          const SizedBox(width: 8),
                          Expanded(child: Text(contact)),
                          IconButton(
                            onPressed: () => _removeEmergencyContact(index),
                            icon: const Icon(Icons.remove_circle),
                            color: Colors.red[600],
                            iconSize: 20,
                          ),
                        ],
                      ),
                    );
                  })),
                ],
                
                const SizedBox(height: 40),
                
                // Complete Profile Button
                SizedBox(
                  width: double.infinity,
                  height: 54,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _completeProfile,
                    style: ElevatedButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _isLoading
                        ? const SizedBox(
                            height: 20,
                            width: 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                        : Text(
                            widget.language == 'en' 
                                ? 'Complete Profile'
                                : 'Completar Perfil',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                  ),
                ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _addEmergencyContact() {
    String contact = _emergencyController.text.trim();
    if (contact.isNotEmpty && _emergencyContacts.length < 3) {
      setState(() {
        _emergencyContacts.add(contact);
        _emergencyController.clear();
      });
    }
  }

  void _removeEmergencyContact(int index) {
    setState(() {
      _emergencyContacts.removeAt(index);
    });
  }

  void _completeProfile() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    // Create updated user object
    User updatedUser = User(
      id: widget.user.id,
      name: _nameController.text.trim(),
      phone: widget.user.phone,
      email: _isUbStudent ? _emailController.text.trim() : null,
      isUbStudent: _isUbStudent,
      ubVerified: false, // Will be verified later if UB student
      profilePhotoUrl: widget.user.profilePhotoUrl,
      rating: widget.user.rating,
      completedTrips: widget.user.completedTrips,
      createdAt: widget.user.createdAt,
      lastActive: DateTime.now(),
      emergencyContacts: _emergencyContacts,
      preferredLanguage: widget.language,
      preferences: UserPreferences(
        preferredGender: _preferredGender,
        nonSmokerOnly: _nonSmokerOnly,
        ubCommunityOnly: _isUbStudent,
        enableNotifications: true,
        shareLocationDuringTrips: _shareLocation,
      ),
    );

    // Save emergency contacts
    await StorageService.saveEmergencyContacts(_emergencyContacts);
    await StorageService.setLanguage(widget.language);

    AuthResult result = await AuthService.updateProfile(updatedUser);

    if (result.success) {
      // If UB student, verify email
      if (_isUbStudent && _emailController.text.trim().isNotEmpty) {
        await AuthService.verifyUBStudent(_emailController.text.trim());
      }

      // Mark onboarding as completed
      await StorageService.setOnboardingCompleted();

      if (mounted) {
        Navigator.of(context).pushReplacement(
          MaterialPageRoute(
            builder: (context) => const HomeScreen(),
          ),
        );
      }
    } else {
      setState(() {
        _isLoading = false;
      });
      _showErrorDialog(result.message);
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(LocalizedStrings.get('error', widget.language)),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(LocalizedStrings.get('confirm', widget.language)),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _emergencyController.dispose();
    super.dispose();
  }
}