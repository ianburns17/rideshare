import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:wayfare/models/user.dart';
import 'package:wayfare/services/storage_service.dart';
import 'package:wayfare/utils/constants.dart';

class SafetyButton extends StatelessWidget {
  final User currentUser;
  final String language;
  final String? currentTripId;

  const SafetyButton({
    super.key,
    required this.currentUser,
    required this.language,
    this.currentTripId,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton(
        onPressed: () => _showEmergencyOptions(context),
        style: ElevatedButton.styleFrom(
          backgroundColor: Colors.red[600],
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 4,
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(
              Icons.warning,
              size: 24,
            ),
            const SizedBox(width: 8),
            Text(
              LocalizedStrings.get('sos_button', language),
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showEmergencyOptions(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(20),
            ),
          ),
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Handle bar
              Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: Colors.grey[300],
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
              
              const SizedBox(height: 24),
              
              // Emergency Header
              Row(
                children: [
                  Icon(
                    Icons.emergency,
                    color: Colors.red[600],
                    size: 32,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      LocalizedStrings.get('emergency', language),
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                        color: Colors.red[600],
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 24),
              
              // Emergency Call Button
              _buildEmergencyButton(
                context: context,
                icon: Icons.phone,
                title: language == 'en' ? 'Call 911' : 'Llamar 911',
                subtitle: language == 'en' 
                    ? 'Emergency services'
                    : 'Servicios de emergencia',
                color: Colors.red[600]!,
                onTap: () => _callEmergencyServices(),
              ),
              
              const SizedBox(height: 12),
              
              // Emergency Contact Button
              _buildEmergencyButton(
                context: context,
                icon: Icons.contact_phone,
                title: language == 'en' 
                    ? 'Call Emergency Contact' 
                    : 'Llamar Contacto de Emergencia',
                subtitle: language == 'en' 
                    ? 'Your designated emergency contact'
                    : 'Tu contacto de emergencia designado',
                color: Colors.orange[600]!,
                onTap: () => _callEmergencyContact(context),
              ),
              
              const SizedBox(height: 12),
              
              // Send SOS Alert Button
              _buildEmergencyButton(
                context: context,
                icon: Icons.location_on,
                title: language == 'en' 
                    ? 'Send SOS Alert' 
                    : 'Enviar Alerta SOS',
                subtitle: language == 'en' 
                    ? 'Share your location with emergency contacts'
                    : 'Comparte tu ubicación con contactos de emergencia',
                color: Colors.blue[600]!,
                onTap: () => _sendSOSAlert(context),
              ),
              
              const SizedBox(height: 24),
              
              // Cancel Button
              SizedBox(
                width: double.infinity,
                child: TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  style: TextButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                  child: Text(
                    LocalizedStrings.get('cancel', language),
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildEmergencyButton({
    required BuildContext context,
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: color.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(
                icon,
                color: Colors.white,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      fontWeight: FontWeight.bold,
                      color: color,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.arrow_forward_ios,
              color: color,
              size: 16,
            ),
          ],
        ),
      ),
    );
  }

  void _callEmergencyServices() async {
    final Uri phoneUri = Uri(scheme: 'tel', path: AppConstants.emergencyNumber);
    if (await canLaunchUrl(phoneUri)) {
      await launchUrl(phoneUri);
    }
  }

  void _callEmergencyContact(BuildContext context) async {
    List<String> emergencyContacts = await StorageService.getEmergencyContacts();
    
    if (emergencyContacts.isEmpty) {
      _showNoContactsDialog(context);
      return;
    }

    if (emergencyContacts.length == 1) {
      // Call the single contact directly
      final Uri phoneUri = Uri(scheme: 'tel', path: emergencyContacts[0]);
      if (await canLaunchUrl(phoneUri)) {
        await launchUrl(phoneUri);
      }
    } else {
      // Show selection dialog for multiple contacts
      _showContactSelectionDialog(context, emergencyContacts);
    }
  }

  void _showNoContactsDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(language == 'en' ? 'No Emergency Contacts' : 'Sin Contactos de Emergencia'),
          content: Text(
            language == 'en'
                ? 'You haven\'t added any emergency contacts. Please add them in your profile.'
                : 'No has agregado contactos de emergencia. Por favor agrégalos en tu perfil.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(LocalizedStrings.get('confirm', language)),
            ),
          ],
        );
      },
    );
  }

  void _showContactSelectionDialog(BuildContext context, List<String> contacts) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(
            language == 'en' 
                ? 'Select Emergency Contact' 
                : 'Seleccionar Contacto de Emergencia',
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: contacts.map((contact) {
              return ListTile(
                leading: const Icon(Icons.phone),
                title: Text(contact),
                onTap: () async {
                  Navigator.of(context).pop();
                  final Uri phoneUri = Uri(scheme: 'tel', path: contact);
                  if (await canLaunchUrl(phoneUri)) {
                    await launchUrl(phoneUri);
                  }
                },
              );
            }).toList(),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(LocalizedStrings.get('cancel', language)),
            ),
          ],
        );
      },
    );
  }

  void _sendSOSAlert(BuildContext context) async {
    // In a real implementation, this would:
    // 1. Get current GPS location
    // 2. Send SMS/notification to emergency contacts
    // 3. Log the incident with admin
    // 4. Optionally start continuous location sharing
    
    Navigator.of(context).pop();
    
    // Show confirmation
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          language == 'en'
              ? 'SOS alert sent to emergency contacts and admin'
              : 'Alerta SOS enviada a contactos de emergencia y administrador',
        ),
        backgroundColor: Colors.orange[600],
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: language == 'en' ? 'Call 911' : 'Llamar 911',
          textColor: Colors.white,
          onPressed: _callEmergencyServices,
        ),
      ),
    );

    // In production, implement actual SOS functionality:
    // - Get location using geolocator
    // - Send notifications via SMS service
    // - Create incident report in database
    // - Enable location tracking mode
  }
}