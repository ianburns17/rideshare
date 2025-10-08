import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wayfare/screens/auth/otp_screen.dart';
import 'package:wayfare/services/auth_service.dart';
import 'package:wayfare/utils/constants.dart';
import 'package:wayfare/services/storage_service.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final TextEditingController _phoneController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  bool _isLoading = false;
  String _currentLanguage = 'en';

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  void _loadLanguage() async {
    String language = await StorageService.getLanguage();
    setState(() {
      _currentLanguage = language;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 40),
              
              // Language Toggle
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(value: 'en', label: Text('EN')),
                      ButtonSegment(value: 'es', label: Text('ES')),
                    ],
                    selected: {_currentLanguage},
                    onSelectionChanged: (Set<String> selected) {
                      setState(() {
                        _currentLanguage = selected.first;
                      });
                      StorageService.setLanguage(_currentLanguage);
                    },
                  ),
                ],
              ),
              
              const SizedBox(height: 40),
              
              // App Logo and Title
              Icon(
                Icons.directions_car,
                size: 80,
                color: Theme.of(context).primaryColor,
              ),
              
              const SizedBox(height: 16),
              
              Text(
                LocalizedStrings.get('app_name', _currentLanguage),
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Theme.of(context).primaryColor,
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 8),
              
              Text(
                _currentLanguage == 'en' 
                    ? 'Safe rides for Belize'
                    : 'Viajes seguros para Belice',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                  color: Colors.grey[600],
                ),
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 60),
              
              Text(
                LocalizedStrings.get('welcome', _currentLanguage),
                style: Theme.of(context).textTheme.headlineSmall,
                textAlign: TextAlign.center,
              ),
              
              const SizedBox(height: 32),
              
              // Phone Number Form
              Form(
                key: _formKey,
                child: Column(
                  children: [
                    TextFormField(
                      controller: _phoneController,
                      decoration: InputDecoration(
                        labelText: LocalizedStrings.get('phone_number', _currentLanguage),
                        hintText: '+501-XXX-XXXX',
                        prefixIcon: const Icon(Icons.phone),
                        border: const OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.grey[50],
                      ),
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.allow(RegExp(r'[0-9+\-\s]')),
                        LengthLimitingTextInputFormatter(15),
                      ],
                      validator: (value) {
                        if (value == null || value.trim().isEmpty) {
                          return _currentLanguage == 'en' 
                              ? 'Phone number is required'
                              : 'Número de teléfono es requerido';
                        }
                        
                        // Basic format validation for Belize numbers
                        if (!RegExp(r'^(\+?501)?[-\s]?[0-9]{3}[-\s]?[0-9]{4}$').hasMatch(value.trim())) {
                          return _currentLanguage == 'en'
                              ? 'Invalid phone format. Use +501-XXX-XXXX'
                              : 'Formato inválido. Use +501-XXX-XXXX';
                        }
                        
                        return null;
                      },
                      style: const TextStyle(fontSize: 18),
                    ),
                    
                    const SizedBox(height: 24),
                    
                    SizedBox(
                      width: double.infinity,
                      height: 54,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _sendOTP,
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
                                LocalizedStrings.get('continue', _currentLanguage),
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ),
              ),
              
              const Spacer(),
              
              // Safety Message
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.primaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.security,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        LocalizedStrings.get('safety_first', _currentLanguage),
                        style: TextStyle(
                          color: Theme.of(context).colorScheme.onPrimaryContainer,
                          fontWeight: FontWeight.w500,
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
    );
  }

  void _sendOTP() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    String phoneNumber = _phoneController.text.trim();
    
    // Normalize phone number format
    if (!phoneNumber.startsWith('+501')) {
      if (phoneNumber.startsWith('501')) {
        phoneNumber = '+$phoneNumber';
      } else {
        phoneNumber = '+501-$phoneNumber';
      }
    }

    AuthResult result = await AuthService.sendOTP(phoneNumber);

    setState(() {
      _isLoading = false;
    });

    if (result.success) {
      // Navigate to OTP verification screen
      if (mounted) {
        Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => OTPScreen(
              phoneNumber: phoneNumber,
              language: _currentLanguage,
              testOTP: result.data?['otp'], // Remove in production
            ),
          ),
        );
      }
    } else {
      _showErrorDialog(result.message);
    }
  }

  void _showErrorDialog(String message) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(LocalizedStrings.get('error', _currentLanguage)),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(LocalizedStrings.get('confirm', _currentLanguage)),
            ),
          ],
        );
      },
    );
  }

  @override
  void dispose() {
    _phoneController.dispose();
    super.dispose();
  }
}