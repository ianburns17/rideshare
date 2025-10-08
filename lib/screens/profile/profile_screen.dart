import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:wayfare/models/user.dart';
import 'package:wayfare/screens/auth/login_screen.dart';
import 'package:wayfare/services/auth_service.dart';
import 'package:wayfare/services/storage_service.dart';
import 'package:wayfare/utils/constants.dart';

class ProfileScreen extends StatefulWidget {
  final User currentUser;
  final String language;

  const ProfileScreen({
    super.key,
    required this.currentUser,
    required this.language,
  });

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _emergencyController = TextEditingController();
  
  late User _user;
  bool _isEditing = false;
  bool _isLoading = false;
  List<String> _emergencyContacts = [];

  @override
  void initState() {
    super.initState();
    _user = widget.currentUser;
    _nameController.text = _user.name;
    _emailController.text = _user.email ?? '';
    _emergencyContacts = List.from(_user.emergencyContacts);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(LocalizedStrings.get('profile', widget.language)),
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.save : Icons.edit),
            onPressed: _isEditing ? _saveProfile : _startEditing,
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            // Profile Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                children: [
                  Stack(
                    children: [
                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Theme.of(context).primaryColor,
                        child: _user.profilePhotoUrl != null
                            ? ClipOval(
                                child: Image.network(
                                  _user.profilePhotoUrl!,
                                  width: 100,
                                  height: 100,
                                  fit: BoxFit.cover,
                                ),
                              )
                            : Text(
                                _user.name.isNotEmpty 
                                    ? _user.name[0].toUpperCase()
                                    : '?',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 36,
                                ),
                              ),
                      ),
                      if (_isEditing)
                        Positioned(
                          bottom: 0,
                          right: 0,
                          child: Container(
                            decoration: BoxDecoration(
                              color: Theme.of(context).primaryColor,
                              shape: BoxShape.circle,
                            ),
                            child: IconButton(
                              icon: const Icon(Icons.camera_alt, color: Colors.white, size: 20),
                              onPressed: _changeProfilePhoto,
                            ),
                          ),
                        ),
                    ],
                  ),
                  
                  const SizedBox(height: 16),
                  
                  if (_isEditing)
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        border: OutlineInputBorder(),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    )
                  else
                    Text(
                      _user.name,
                      style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  
                  const SizedBox(height: 8),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RatingBarIndicator(
                        rating: _user.rating,
                        itemBuilder: (context, index) => Icon(
                          Icons.star,
                          color: Colors.amber[600],
                        ),
                        itemCount: 5,
                        itemSize: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${_user.rating.toStringAsFixed(1)} • ${_user.completedTrips} ${widget.language == 'en' ? 'trips' : 'viajes'}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_user.ubVerified) ...[
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: Colors.blue[100],
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.verified, size: 16, color: Colors.blue[700]),
                              const SizedBox(width: 4),
                              Text(
                                'UB Verified',
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.blue[700],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: Colors.green[100],
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.phone_enabled, size: 16, color: Colors.green[700]),
                            const SizedBox(width: 4),
                            Text(
                              widget.language == 'en' ? 'Phone Verified' : 'Teléfono Verificado',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                                color: Colors.green[700],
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
            
            const SizedBox(height: 24),
            
            // Contact Information
            _buildSection(
              title: widget.language == 'en' ? 'Contact Information' : 'Información de Contacto',
              children: [
                _buildInfoTile(
                  icon: Icons.phone,
                  title: widget.language == 'en' ? 'Phone Number' : 'Número de Teléfono',
                  value: _user.phone,
                ),
                
                if (_user.email?.isNotEmpty == true || _isEditing)
                  _buildInfoTile(
                    icon: Icons.email,
                    title: widget.language == 'en' ? 'Email' : 'Correo Electrónico',
                    value: _user.email ?? '',
                    controller: _isEditing ? _emailController : null,
                  ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Emergency Contacts
            _buildSection(
              title: widget.language == 'en' ? 'Emergency Contacts' : 'Contactos de Emergencia',
              children: [
                if (_emergencyContacts.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Text(
                      widget.language == 'en' 
                          ? 'No emergency contacts added'
                          : 'No hay contactos de emergencia agregados',
                      style: TextStyle(color: Colors.grey[600]),
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  ..._emergencyContacts.asMap().entries.map((entry) {
                    int index = entry.key;
                    String contact = entry.value;
                    
                    return ListTile(
                      leading: Icon(Icons.emergency, color: Colors.red[600]),
                      title: Text(contact),
                      trailing: _isEditing
                          ? IconButton(
                              icon: const Icon(Icons.delete, color: Colors.red),
                              onPressed: () => _removeEmergencyContact(index),
                            )
                          : null,
                    );
                  }),
                
                if (_isEditing) ...[
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _emergencyController,
                            decoration: InputDecoration(
                              labelText: widget.language == 'en' 
                                  ? 'Add emergency contact'
                                  : 'Agregar contacto de emergencia',
                              border: const OutlineInputBorder(),
                            ),
                            keyboardType: TextInputType.phone,
                          ),
                        ),
                        const SizedBox(width: 8),
                        IconButton(
                          onPressed: _addEmergencyContact,
                          icon: const Icon(Icons.add_circle),
                          color: Theme.of(context).primaryColor,
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Preferences
            _buildSection(
              title: widget.language == 'en' ? 'Preferences' : 'Preferencias',
              children: [
                _buildInfoTile(
                  icon: Icons.language,
                  title: widget.language == 'en' ? 'Language' : 'Idioma',
                  value: widget.language == 'en' ? 'English' : 'Español',
                  trailing: _isEditing
                      ? SegmentedButton<String>(
                          segments: const [
                            ButtonSegment(value: 'en', label: Text('EN')),
                            ButtonSegment(value: 'es', label: Text('ES')),
                          ],
                          selected: {widget.language},
                          onSelectionChanged: (Set<String> selected) {
                            StorageService.setLanguage(selected.first);
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text(
                                  selected.first == 'en'
                                      ? 'Language changed to English'
                                      : 'Idioma cambiado a Español',
                                ),
                              ),
                            );
                          },
                        )
                      : null,
                ),
                
                _buildInfoTile(
                  icon: Icons.people,
                  title: widget.language == 'en' ? 'Preferred Gender' : 'Género Preferido',
                  value: _getPreferenceText(_user.preferences.preferredGender),
                ),
                
                if (_user.preferences.nonSmokerOnly)
                  _buildInfoTile(
                    icon: Icons.smoke_free,
                    title: widget.language == 'en' ? 'Non-smoker only' : 'Solo no fumador',
                    value: '',
                  ),
                
                if (_user.preferences.ubCommunityOnly)
                  _buildInfoTile(
                    icon: Icons.school,
                    title: widget.language == 'en' ? 'UB Community only' : 'Solo comunidad UB',
                    value: '',
                  ),
              ],
            ),
            
            const SizedBox(height: 32),
            
            // Action Buttons
            Column(
              children: [
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _shareProfile,
                    icon: const Icon(Icons.share),
                    label: Text(widget.language == 'en' ? 'Share Profile' : 'Compartir Perfil'),
                  ),
                ),
                
                const SizedBox(height: 12),
                
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _showHelpDialog,
                    icon: const Icon(Icons.help_outline),
                    label: Text(widget.language == 'en' ? 'Help & Support' : 'Ayuda y Soporte'),
                  ),
                ),
                
                const SizedBox(height: 12),
                
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: _logout,
                    icon: const Icon(Icons.logout),
                    label: Text(widget.language == 'en' ? 'Logout' : 'Cerrar Sesión'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.red[600],
                      foregroundColor: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({required String title, required List<Widget> children}) {
    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              title,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const Divider(height: 1),
          ...children,
        ],
      ),
    );
  }

  Widget _buildInfoTile({
    required IconData icon,
    required String title,
    required String value,
    TextEditingController? controller,
    Widget? trailing,
  }) {
    return ListTile(
      leading: Icon(icon, color: Colors.grey[600]),
      title: Text(title),
      subtitle: controller != null
          ? TextFormField(
              controller: controller,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                isDense: true,
              ),
            )
          : value.isNotEmpty
              ? Text(value)
              : null,
      trailing: trailing,
    );
  }

  String _getPreferenceText(String? preference) {
    switch (preference) {
      case 'male':
        return widget.language == 'en' ? 'Males only' : 'Solo hombres';
      case 'female':
        return widget.language == 'en' ? 'Females only' : 'Solo mujeres';
      default:
        return widget.language == 'en' ? 'Anyone' : 'Cualquiera';
    }
  }

  void _startEditing() {
    setState(() {
      _isEditing = true;
    });
  }

  void _saveProfile() async {
    setState(() {
      _isLoading = true;
    });

    User updatedUser = User(
      id: _user.id,
      name: _nameController.text.trim(),
      phone: _user.phone,
      email: _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
      isUbStudent: _user.isUbStudent,
      ubVerified: _user.ubVerified,
      profilePhotoUrl: _user.profilePhotoUrl,
      rating: _user.rating,
      completedTrips: _user.completedTrips,
      createdAt: _user.createdAt,
      lastActive: DateTime.now(),
      emergencyContacts: _emergencyContacts,
      preferredLanguage: _user.preferredLanguage,
      preferences: _user.preferences,
    );

    AuthResult result = await AuthService.updateProfile(updatedUser);
    await StorageService.saveEmergencyContacts(_emergencyContacts);

    setState(() {
      _isLoading = false;
      _isEditing = false;
      _user = updatedUser;
    });

    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: Colors.green[600],
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: Colors.red[600],
        ),
      );
    }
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

  void _changeProfilePhoto() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.language == 'en'
              ? 'Photo upload feature coming soon!'
              : '¡Función de subir foto próximamente!',
        ),
      ),
    );
  }

  void _shareProfile() {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.language == 'en'
              ? 'Share profile feature coming soon!'
              : '¡Función de compartir perfil próximamente!',
        ),
      ),
    );
  }

  void _showHelpDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(widget.language == 'en' ? 'Help & Support' : 'Ayuda y Soporte'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.phone),
                title: Text(widget.language == 'en' ? 'Call Support' : 'Llamar Soporte'),
                subtitle: Text(AppConstants.supportPhone),
                onTap: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        widget.language == 'en'
                            ? 'Support: ${AppConstants.supportPhone}'
                            : 'Soporte: ${AppConstants.supportPhone}',
                      ),
                    ),
                  );
                },
              ),
              
              ListTile(
                leading: const Icon(Icons.email),
                title: Text(widget.language == 'en' ? 'Email Support' : 'Email Soporte'),
                subtitle: const Text('support@wayfare.bz'),
                onTap: () {
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                      content: Text('support@wayfare.bz'),
                    ),
                  );
                },
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(LocalizedStrings.get('cancel', widget.language)),
            ),
          ],
        );
      },
    );
  }

  void _logout() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(widget.language == 'en' ? 'Logout' : 'Cerrar Sesión'),
          content: Text(
            widget.language == 'en'
                ? 'Are you sure you want to logout?'
                : '¿Estás seguro de que quieres cerrar sesión?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(LocalizedStrings.get('cancel', widget.language)),
            ),
            TextButton(
              onPressed: () async {
                Navigator.of(context).pop();
                await AuthService.logout();
                if (mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                    MaterialPageRoute(builder: (context) => const LoginScreen()),
                    (route) => false,
                  );
                }
              },
              child: Text(
                widget.language == 'en' ? 'Logout' : 'Cerrar Sesión',
                style: TextStyle(color: Colors.red[600]),
              ),
            ),
          ],
        );
      },
    );
  }
}