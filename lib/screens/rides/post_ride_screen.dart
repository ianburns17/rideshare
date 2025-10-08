import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wayfare/models/user.dart';
import 'package:wayfare/models/ride.dart';
import 'package:wayfare/services/ride_service.dart';
import 'package:wayfare/utils/constants.dart';

class PostRideScreen extends StatefulWidget {
  final User currentUser;
  final String language;

  const PostRideScreen({
    super.key,
    required this.currentUser,
    required this.language,
  });

  @override
  State<PostRideScreen> createState() => _PostRideScreenState();
}

class _PostRideScreenState extends State<PostRideScreen> {
  final TextEditingController _originController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  final TextEditingController _vehicleController = TextEditingController();
  final TextEditingController _notesController = TextEditingController();
  final TextEditingController _fareController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();

  DateTime _selectedDate = DateTime.now().add(Duration(hours: 1));
  TimeOfDay _selectedTime = TimeOfDay.now();
  int _totalSeats = 3;
  int _departureWindow = 15;
  FareType _fareType = FareType.free;
  bool _studentOnly = false;
  bool _nonSmoking = true;
  bool _isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(LocalizedStrings.get('offer_ride', widget.language)),
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Header
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).primaryColor.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.directions_car,
                      color: Theme.of(context).primaryColor,
                      size: 32,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            widget.language == 'en' 
                                ? 'Share your ride'
                                : 'Comparte tu viaje',
                            style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Text(
                            widget.language == 'en'
                                ? 'Help others get around Belize safely'
                                : 'Ayuda a otros a moverse por Belice de forma segura',
                            style: TextStyle(color: Colors.grey[600]),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              // Route Section
              Text(
                widget.language == 'en' ? 'Route Details' : 'Detalles de Ruta',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: _originController,
                decoration: InputDecoration(
                  labelText: widget.language == 'en' ? 'From' : 'Desde',
                  prefixIcon: const Icon(Icons.trip_origin),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.location_searching),
                    onPressed: () => _showLocationPicker(_originController),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return widget.language == 'en' 
                        ? 'Origin is required'
                        : 'Origen es requerido';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _destinationController,
                decoration: InputDecoration(
                  labelText: widget.language == 'en' ? 'To' : 'Hasta',
                  prefixIcon: const Icon(Icons.location_on),
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: const Icon(Icons.location_searching),
                    onPressed: () => _showLocationPicker(_destinationController),
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return widget.language == 'en' 
                        ? 'Destination is required'
                        : 'Destino es requerido';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              // Time Section
              Text(
                widget.language == 'en' ? 'Departure Time' : 'Hora de Salida',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              Row(
                children: [
                  Expanded(
                    child: InkWell(
                      onTap: _selectDate,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[400]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.calendar_today),
                            const SizedBox(width: 8),
                            Text(DateFormat('MMM d, yyyy').format(_selectedDate)),
                          ],
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  Expanded(
                    child: InkWell(
                      onTap: _selectTime,
                      child: Container(
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          border: Border.all(color: Colors.grey[400]!),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Row(
                          children: [
                            const Icon(Icons.access_time),
                            const SizedBox(width: 8),
                            Text(_selectedTime.format(context)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

              // Departure Window
              Text(
                widget.language == 'en' 
                    ? 'Departure flexibility: ±${_departureWindow} minutes'
                    : 'Flexibilidad de salida: ±${_departureWindow} minutos',
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              
              Slider(
                value: _departureWindow.toDouble(),
                min: 5,
                max: 60,
                divisions: 11,
                label: '±${_departureWindow}min',
                onChanged: (value) {
                  setState(() {
                    _departureWindow = value.round();
                  });
                },
              ),

              const SizedBox(height: 24),

              // Vehicle and Capacity
              Text(
                widget.language == 'en' ? 'Vehicle Details' : 'Detalles del Vehículo',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              TextFormField(
                controller: _vehicleController,
                decoration: InputDecoration(
                  labelText: widget.language == 'en' 
                      ? 'Vehicle info (optional)'
                      : 'Info del vehículo (opcional)',
                  hintText: widget.language == 'en' 
                      ? 'e.g., Honda Civic - Blue'
                      : 'ej., Honda Civic - Azul',
                  prefixIcon: const Icon(Icons.directions_car),
                  border: const OutlineInputBorder(),
                ),
              ),

              const SizedBox(height: 16),

              // Available Seats
              Row(
                children: [
                  Icon(Icons.airline_seat_recline_normal, color: Colors.grey[600]),
                  const SizedBox(width: 8),
                  Text(
                    widget.language == 'en' ? 'Available seats:' : 'Asientos disponibles:',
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
                          onPressed: _totalSeats > 1 ? () => setState(() => _totalSeats--) : null,
                          icon: const Icon(Icons.remove),
                        ),
                        Text(
                          _totalSeats.toString(),
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        IconButton(
                          onPressed: _totalSeats < 8 ? () => setState(() => _totalSeats++) : null,
                          icon: const Icon(Icons.add),
                        ),
                      ],
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 24),

              // Fare Section
              Text(
                widget.language == 'en' ? 'Fare Details' : 'Detalles de Tarifa',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              SegmentedButton<FareType>(
                segments: [
                  ButtonSegment(
                    value: FareType.free,
                    label: Text(widget.language == 'en' ? 'Free' : 'Gratis'),
                    icon: const Icon(Icons.money_off),
                  ),
                  ButtonSegment(
                    value: FareType.suggested,
                    label: Text(widget.language == 'en' ? 'Suggested' : 'Sugerido'),
                    icon: const Icon(Icons.volunteer_activism),
                  ),
                  ButtonSegment(
                    value: FareType.fixed,
                    label: Text(widget.language == 'en' ? 'Fixed' : 'Fijo'),
                    icon: const Icon(Icons.attach_money),
                  ),
                ],
                selected: {_fareType},
                onSelectionChanged: (Set<FareType> selected) {
                  setState(() {
                    _fareType = selected.first;
                  });
                },
              ),

              if (_fareType == FareType.fixed) ...[
                const SizedBox(height: 12),
                TextFormField(
                  controller: _fareController,
                  decoration: InputDecoration(
                    labelText: widget.language == 'en' ? 'Fare amount (BZ\$)' : 'Monto tarifa (BZ\$)',
                    prefixIcon: const Icon(Icons.attach_money),
                    border: const OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                  validator: _fareType == FareType.fixed ? (value) {
                    if (value == null || value.trim().isEmpty) {
                      return widget.language == 'en' 
                          ? 'Fare amount is required'
                          : 'Monto de tarifa es requerido';
                    }
                    return null;
                  } : null,
                ),
              ],

              const SizedBox(height: 24),

              // Preferences
              Text(
                widget.language == 'en' ? 'Ride Preferences' : 'Preferencias del Viaje',
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 12),

              if (widget.currentUser.ubVerified)
                CheckboxListTile(
                  title: Text(LocalizedStrings.get('student_only', widget.language)),
                  subtitle: Text(
                    widget.language == 'en'
                        ? 'Only accept UB students'
                        : 'Solo aceptar estudiantes UB',
                  ),
                  value: _studentOnly,
                  onChanged: (value) {
                    setState(() {
                      _studentOnly = value!;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.trailing,
                ),

              CheckboxListTile(
                title: Text(
                  widget.language == 'en' ? 'Non-smoking ride' : 'Viaje sin fumar',
                ),
                subtitle: Text(
                  widget.language == 'en'
                      ? 'No smoking allowed in vehicle'
                      : 'No se permite fumar en el vehículo',
                ),
                value: _nonSmoking,
                onChanged: (value) {
                  setState(() {
                    _nonSmoking = value!;
                  });
                },
                controlAffinity: ListTileControlAffinity.trailing,
              ),

              const SizedBox(height: 16),

              // Additional Notes
              TextFormField(
                controller: _notesController,
                decoration: InputDecoration(
                  labelText: widget.language == 'en' ? 'Additional notes (optional)' : 'Notas adicionales (opcional)',
                  hintText: widget.language == 'en' 
                      ? 'Pickup details, special requirements, etc.'
                      : 'Detalles de recogida, requisitos especiales, etc.',
                  prefixIcon: const Icon(Icons.note),
                  border: const OutlineInputBorder(),
                ),
                maxLines: 3,
              ),

              const SizedBox(height: 32),

              // Post Ride Button
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _postRide,
                  style: ElevatedButton.styleFrom(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          widget.language == 'en' ? 'Post Ride' : 'Publicar Viaje',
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
      ),
    );
  }

  void _selectDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 30)),
    );
    
    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  void _selectTime() async {
    TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
    );
    
    if (picked != null) {
      setState(() {
        _selectedTime = picked;
      });
    }
  }

  void _showLocationPicker(TextEditingController controller) {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return Container(
          padding: const EdgeInsets.all(16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                widget.language == 'en' ? 'Select Location' : 'Seleccionar Ubicación',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              
              ...BelizeLocations.locationNames.map((location) {
                return ListTile(
                  leading: const Icon(Icons.location_on),
                  title: Text(location),
                  onTap: () {
                    controller.text = location;
                    Navigator.of(context).pop();
                  },
                );
              }),
            ],
          ),
        );
      },
    );
  }

  void _postRide() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
    });

    DateTime departureDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    CreateRideRequest request = CreateRideRequest(
      origin: Location(
        latitude: BelizeLocations.commonPlaces[_originController.text]?[0] ?? 17.2513,
        longitude: BelizeLocations.commonPlaces[_originController.text]?[1] ?? -88.7651,
        displayName: _originController.text,
      ),
      destination: Location(
        latitude: BelizeLocations.commonPlaces[_destinationController.text]?[0] ?? 17.2513,
        longitude: BelizeLocations.commonPlaces[_destinationController.text]?[1] ?? -88.7651,
        displayName: _destinationController.text,
      ),
      departureTime: departureDateTime,
      departureWindowMinutes: _departureWindow,
      totalSeats: _totalSeats,
      fareType: _fareType,
      fareAmount: _fareType == FareType.fixed ? double.tryParse(_fareController.text) : null,
      studentOnly: _studentOnly,
      vehicleInfo: _vehicleController.text.trim().isNotEmpty ? _vehicleController.text.trim() : null,
      nonSmoking: _nonSmoking,
      notes: _notesController.text.trim().isNotEmpty ? _notesController.text.trim() : null,
    );

    RideResult result = await RideService.createRide(request);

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
}