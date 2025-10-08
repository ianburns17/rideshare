import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:wayfare/screens/auth/profile_setup_screen.dart';
import 'package:wayfare/screens/home/home_screen.dart';
import 'package:wayfare/utils/constants.dart';
import 'package:wayfare/models/user.dart' as app_user;

class OTPScreen extends StatefulWidget {
  final String phoneNumber;
  final String language;
  final String? testOTP; // For MVP testing only

  const OTPScreen({
    super.key,
    required this.phoneNumber,
    required this.language,
    this.testOTP,
  });

  @override
  State<OTPScreen> createState() => _OTPScreenState();
}

class _OTPScreenState extends State<OTPScreen> {
  final List<TextEditingController> _controllers =
      List.generate(6, (index) => TextEditingController());
  final List<FocusNode> _focusNodes = List.generate(6, (index) => FocusNode());

  bool _isLoading = false;
  bool _canVerify = true; // Always allow verify for preview

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _focusNodes[0].requestFocus();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 20),
              Icon(Icons.message, size: 80, color: Theme.of(context).primaryColor),
              const SizedBox(height: 32),
              Text(
                LocalizedStrings.get('verify_phone', widget.language),
                style: Theme.of(context).textTheme.headlineLarge?.copyWith(fontWeight: FontWeight.bold),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              Text(
                widget.language == 'en'
                    ? 'We sent a 6-digit code to\n${widget.phoneNumber}'
                    : 'Enviamos un código de 6 dígitos a\n${widget.phoneNumber}',
                style: Theme.of(context).textTheme.bodyLarge?.copyWith(color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
              if (widget.testOTP != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.orange[50],
                    border: Border.all(color: Colors.orange),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    widget.language == 'en'
                        ? 'Test OTP: ${widget.testOTP}'
                        : 'OTP de prueba: ${widget.testOTP}',
                    style: TextStyle(color: Colors.orange[800], fontWeight: FontWeight.bold),
                    textAlign: TextAlign.center,
                  ),
                ),
              ],
              const SizedBox(height: 48),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: List.generate(6, (index) {
                  return SizedBox(
                    width: 50,
                    height: 60,
                    child: TextFormField(
                      controller: _controllers[index],
                      focusNode: _focusNodes[index],
                      decoration: InputDecoration(
                        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
                        filled: true,
                        fillColor: Colors.grey[50],
                        counterText: '',
                      ),
                      style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                      keyboardType: TextInputType.number,
                      maxLength: 1,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      onChanged: (value) => _onOTPChanged(value, index),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 32),
              SizedBox(
                width: double.infinity,
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading || !_canVerify ? null : _verifyOTP,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, valueColor: AlwaysStoppedAnimation<Color>(Colors.white)),
                        )
                      : Text(
                          LocalizedStrings.get('verify_phone', widget.language),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600),
                        ),
                ),
              ),
              const Spacer(),
              Text(
                widget.language == 'en'
                    ? 'By continuing, you agree to our Terms of Service and Privacy Policy'
                    : 'Al continuar, aceptas nuestros Términos de Servicio y Política de Privacidad',
                style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.grey[600]),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _onOTPChanged(String value, int index) {
    if (value.isNotEmpty && index < 5) {
      _focusNodes[index + 1].requestFocus();
    } else if (value.isEmpty && index > 0) {
      _focusNodes[index - 1].requestFocus();
    }

    if (index == 5 && value.isNotEmpty && _canVerify) {
      _verifyOTP();
    }
  }

  void _verifyOTP() async {
    setState(() => _isLoading = true);

    // Fake app user for preview
    final appUser = app_user.User(
      id: 'preview_user',
      name: 'Preview User',
      phone: widget.phoneNumber,
      email: null,
      isUbStudent: false,
      ubVerified: false,
      profilePhotoUrl: null,
      rating: 5.0,
      completedTrips: 0,
      createdAt: DateTime.now(),
      lastActive: DateTime.now(),
      emergencyContacts: [],
      preferredLanguage: widget.language,
      preferences: app_user.UserPreferences(),
    );

    // Navigate straight to ProfileSetupScreen
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => ProfileSetupScreen(user: appUser, language: widget.language),
      ),
    );

    setState(() => _isLoading = false);
  }

  @override
  void dispose() {
    for (var c in _controllers) c.dispose();
    for (var f in _focusNodes) f.dispose();
    super.dispose();
  }
}
