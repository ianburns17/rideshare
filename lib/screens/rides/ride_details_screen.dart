import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:intl/intl.dart';
import 'package:wayfare/models/user.dart';
import 'package:wayfare/models/ride.dart';
import 'package:wayfare/services/ride_service.dart';
import 'package:wayfare/utils/constants.dart';

class RideDetailsScreen extends StatefulWidget {
  final Ride ride;
  final User currentUser;
  final String language;

  const RideDetailsScreen({
    super.key,
    required this.ride,
    required this.currentUser,
    required this.language,
  });

  @override
  State<RideDetailsScreen> createState() => _RideDetailsScreenState();
}

class _RideDetailsScreenState extends State<RideDetailsScreen> {
  final TextEditingController _messageController = TextEditingController();
  int _seatsRequested = 1;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    final driver = widget.ride.driver;
    final isMyRide = widget.ride.driverId == widget.currentUser.id;

    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.language == 'en' ? 'Ride Details' : 'Detalles del Viaje',
        ),
        actions: [
          if (!isMyRide)
            IconButton(
              icon: const Icon(Icons.flag),
              onPressed: _reportRide,
            ),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Driver Information
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: Colors.grey[50],
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 40,
                    backgroundColor: Theme.of(context).primaryColor,
                    child: driver?.profilePhotoUrl != null
                        ? ClipOval(
                            child: Image.network(
                              driver!.profilePhotoUrl!,
                              width: 80,
                              height: 80,
                              fit: BoxFit.cover,
                            ),
                          )
                        : Text(
                            driver?.name.isNotEmpty == true
                                ? driver!.name[0].toUpperCase()
                                : '?',
                            style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 32,
                            ),
                          ),
                  ),
                  
                  const SizedBox(height: 12),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text(
                        driver?.name ?? 'Driver',
                        style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (driver?.ubVerified == true) ...[
                        const SizedBox(width: 8),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: Colors.blue[100],
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.verified, size: 14, color: Colors.blue[700]),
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
                      ],
                    ],
                  ),
                  
                  const SizedBox(height: 8),
                  
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      RatingBarIndicator(
                        rating: driver?.rating ?? 5.0,
                        itemBuilder: (context, index) => Icon(
                          Icons.star,
                          color: Colors.amber[600],
                        ),
                        itemCount: 5,
                        itemSize: 20,
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${driver?.rating.toStringAsFixed(1)} (${driver?.completedTrips} ${widget.language == 'en' ? 'trips' : 'viajes'})',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            
            // Route Details
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.language == 'en' ? 'Route' : 'Ruta',
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  
                  const SizedBox(height: 16),
                  
                  _buildRoutePoint(
                    icon: Icons.trip_origin,
                    color: Colors.green[600]!,
                    title: widget.language == 'en' ? 'From' : 'Desde',
                    location: widget.ride.origin.displayName,
                    time: DateFormat('h:mm a').format(widget.ride.departureTime),
                  ),
                  
                  Container(
                    height: 30,
                    margin: const EdgeInsets.only(left: 12),
                    width: 2,
                    color: Colors.grey[300],
                  ),
                  
                  _buildRoutePoint(
                    icon: Icons.location_on,
                    color: Colors.red[600]!,
                    title: widget.language == 'en' ? 'To' : 'Hasta',
                    location: widget.ride.destination.displayName,
                    time: widget.language == 'en' ? 'Arrival time varies' : 'Hora de llegada varía',
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Trip Details Grid
                  Row(
                    children: [
                      Expanded(
                        child: _buildDetailCard(
                          icon: Icons.calendar_today,
                          title: widget.language == 'en' ? 'Date' : 'Fecha',
                          value: DateFormat('MMM d, yyyy').format(widget.ride.departureTime),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDetailCard(
                          icon: Icons.people,
                          title: widget.language == 'en' ? 'Seats' : 'Asientos',
                          value: '${widget.ride.availableSeats}/${widget.ride.totalSeats}',
                        ),
                      ),
                    ],
                  ),
                  
                  const SizedBox(height: 12),
                  
                  Row(
                    children: [
                      Expanded(
                        child: _buildDetailCard(
                          icon: Icons.attach_money,
                          title: widget.language == 'en' ? 'Fare' : 'Tarifa',
                          value: _getFareText(widget.ride),
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _buildDetailCard(
                          icon: Icons.access_time,
                          title: widget.language == 'en' ? 'Flexibility' : 'Flexibilidad',
                          value: '±${widget.ride.departureWindowMinutes}min',
                        ),
                      ),
                    ],
                  ),
                  
                  if (widget.ride.vehicleInfo?.isNotEmpty == true) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.grey[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.grey[200]!),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.directions_car, color: Colors.grey[600]),
                          const SizedBox(width: 12),
                          Text(
                            widget.ride.vehicleInfo!,
                            style: const TextStyle(fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ),
                  ],
                  
                  if (widget.ride.notes?.isNotEmpty == true) ...[
                    const SizedBox(height: 16),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.blue[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.blue[200]!),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.language == 'en' ? 'Driver Notes' : 'Notas del Conductor',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(widget.ride.notes!),
                        ],
                      ),
                    ),
                  ],
                  
                  // Tags
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 8,
                    children: [
                      if (widget.ride.studentOnly)
                        _buildTag(
                          Icons.school,
                          widget.language == 'en' ? 'UB Students Only' : 'Solo Estudiantes UB',
                          Colors.blue[600]!,
                        ),
                      if (widget.ride.nonSmoking)
                        _buildTag(
                          Icons.smoke_free,
                          widget.language == 'en' ? 'Non-smoking' : 'No fumar',
                          Colors.green[600]!,
                        ),
                    ],
                  ),
                  
                  if (!isMyRide && widget.ride.availableSeats > 0) ...[
                    const SizedBox(height: 32),
                    
                    // Request Form
                    Text(
                      widget.language == 'en' ? 'Request to Join' : 'Solicitar Unirse',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    
                    const SizedBox(height: 16),
                    
                    Row(
                      children: [
                        Text(
                          widget.language == 'en' ? 'Seats needed:' : 'Asientos necesarios:',
                          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                        ),
                        const Spacer(),
                        Container(
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[400]!),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                onPressed: _seatsRequested > 1 ? () => setState(() => _seatsRequested--) : null,
                                icon: const Icon(Icons.remove),
                              ),
                              Text(
                                _seatsRequested.toString(),
                                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                              ),
                              IconButton(
                                onPressed: _seatsRequested < widget.ride.availableSeats 
                                    ? () => setState(() => _seatsRequested++) 
                                    : null,
                                icon: const Icon(Icons.add),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    
                    const SizedBox(height: 16),
                    
                    TextFormField(
                      controller: _messageController,
                      decoration: InputDecoration(
                        labelText: widget.language == 'en' ? 'Message (optional)' : 'Mensaje (opcional)',
                        hintText: widget.language == 'en' 
                            ? 'Hi, I would like to join your ride!'
                            : '¡Hola, me gustaría unirme a tu viaje!',
                        border: const OutlineInputBorder(),
                      ),
                      maxLines: 3,
                    ),
                    
                    const SizedBox(height: 20),
                    
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _requestRide,
                        child: _isLoading
                            ? const CircularProgressIndicator(color: Colors.white)
                            : Text(
                                widget.language == 'en' ? 'Send Request' : 'Enviar Solicitud',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRoutePoint({
    required IconData icon,
    required Color color,
    required String title,
    required String location,
    required String time,
  }) {
    return Row(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  fontSize: 12,
                  color: Colors.grey[600],
                  fontWeight: FontWeight.w500,
                ),
              ),
              Text(
                location,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Text(
                time,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey[700],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailCard({
    required IconData icon,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        children: [
          Icon(icon, color: Colors.grey[600], size: 24),
          const SizedBox(height: 8),
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTag(IconData icon, String label, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  String _getFareText(Ride ride) {
    switch (ride.fareType) {
      case FareType.free:
        return widget.language == 'en' ? 'Free' : 'Gratis';
      case FareType.suggested:
        return widget.language == 'en' ? 'Suggested' : 'Sugerido';
      case FareType.fixed:
        return 'BZ\$${ride.fareAmount?.toStringAsFixed(0) ?? '0'}';
    }
  }

  void _requestRide() async {
    setState(() {
      _isLoading = true;
    });

    RideResult result = await RideService.requestRide(
      widget.ride.id,
      _seatsRequested,
      message: _messageController.text.trim().isNotEmpty 
          ? _messageController.text.trim()
          : null,
    );

    setState(() {
      _isLoading = false;
    });

    if (result.success) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(result.message),
            backgroundColor: Colors.green[600],
          ),
        );
        Navigator.of(context).pop();
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }

  void _reportRide() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(widget.language == 'en' ? 'Report Ride' : 'Reportar Viaje'),
          content: Text(
            widget.language == 'en'
                ? 'Are you sure you want to report this ride? This action will be reviewed by our team.'
                : '¿Estás seguro de que quieres reportar este viaje? Esta acción será revisada por nuestro equipo.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(LocalizedStrings.get('cancel', widget.language)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      widget.language == 'en'
                          ? 'Report submitted. Thank you for keeping our community safe.'
                          : 'Reporte enviado. Gracias por mantener nuestra comunidad segura.',
                    ),
                    backgroundColor: Colors.orange[600],
                  ),
                );
              },
              child: Text(
                widget.language == 'en' ? 'Report' : 'Reportar',
                style: TextStyle(color: Colors.red[600]),
              ),
            ),
          ],
        );
      },
    );
  }
}