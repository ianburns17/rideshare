import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:wayfare/models/user.dart';
import 'package:wayfare/models/ride.dart';
import 'package:wayfare/services/ride_service.dart';
import 'package:wayfare/utils/constants.dart';
import 'package:wayfare/utils/matching_algorithm.dart';
import 'package:wayfare/widgets/ride_card.dart';
import 'package:wayfare/screens/rides/ride_details_screen.dart';

class FindRideScreen extends StatefulWidget {
  final bool ubCommunityMode;
  final User currentUser;
  final String language;

  const FindRideScreen({
    super.key,
    required this.ubCommunityMode,
    required this.currentUser,
    required this.language,
  });

  @override
  State<FindRideScreen> createState() => _FindRideScreenState();
}

class _FindRideScreenState extends State<FindRideScreen> {
  final TextEditingController _originController = TextEditingController();
  final TextEditingController _destinationController = TextEditingController();
  
  DateTime _selectedDate = DateTime.now();
  TimeOfDay _selectedTime = TimeOfDay.now();
  int _seatsNeeded = 1;
  bool _isLoading = false;
  bool _hasSearched = false;
  
  List<RideMatch> _searchResults = [];
  List<AlternativeOption> _alternatives = [];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(LocalizedStrings.get('find_ride', widget.language)),
        actions: [
          if (widget.ubCommunityMode)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              margin: const EdgeInsets.only(right: 16),
              decoration: BoxDecoration(
                color: Theme.of(context).primaryColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(Icons.school, size: 16, color: Colors.white),
                  const SizedBox(width: 4),
                  Text(
                    'UB',
                    style: const TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
      body: Column(
        children: [
          // Search Form
          Container(
            padding: const EdgeInsets.all(20),
            color: Colors.grey[50],
            child: Column(
              children: [
                // Origin Field
                _buildLocationField(
                  controller: _originController,
                  label: widget.language == 'en' ? 'From' : 'Desde',
                  hint: widget.language == 'en' ? 'Enter pickup location' : 'Ubicación de recogida',
                  icon: Icons.trip_origin,
                ),
                
                const SizedBox(height: 16),
                
                // Destination Field
                _buildLocationField(
                  controller: _destinationController,
                  label: widget.language == 'en' ? 'To' : 'Hasta',
                  hint: widget.language == 'en' ? 'Enter destination' : 'Destino',
                  icon: Icons.location_on,
                ),
                
                const SizedBox(height: 16),
                
                // Date and Time Row
                Row(
                  children: [
                    Expanded(
                      child: InkWell(
                        onTap: _selectDate,
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[400]!),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white,
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.calendar_today, color: Colors.grey[600], size: 20),
                              const SizedBox(width: 8),
                              Text(
                                DateFormat('MMM d').format(_selectedDate),
                                style: const TextStyle(fontSize: 16),
                              ),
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
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 16),
                          decoration: BoxDecoration(
                            border: Border.all(color: Colors.grey[400]!),
                            borderRadius: BorderRadius.circular(8),
                            color: Colors.white,
                          ),
                          child: Row(
                            children: [
                              Icon(Icons.access_time, color: Colors.grey[600], size: 20),
                              const SizedBox(width: 8),
                              Text(
                                _selectedTime.format(context),
                                style: const TextStyle(fontSize: 16),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 16),
                
                // Seats Needed
                Row(
                  children: [
                    Icon(Icons.people, color: Colors.grey[600]),
                    const SizedBox(width: 8),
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
                            onPressed: _seatsNeeded > 1 ? () => setState(() => _seatsNeeded--) : null,
                            icon: const Icon(Icons.remove),
                            iconSize: 20,
                          ),
                          Text(
                            _seatsNeeded.toString(),
                            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            onPressed: _seatsNeeded < 8 ? () => setState(() => _seatsNeeded++) : null,
                            icon: const Icon(Icons.add),
                            iconSize: 20,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                
                const SizedBox(height: 20),
                
                // Search Button
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _isLoading ? null : _searchRides,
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
                        : Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              const Icon(Icons.search, size: 20),
                              const SizedBox(width: 8),
                              Text(
                                widget.language == 'en' ? 'Search Rides' : 'Buscar Viajes',
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                  ),
                ),
              ],
            ),
          ),
          
          // Search Results
          Expanded(
            child: _buildSearchResults(),
          ),
        ],
      ),
    );
  }

  Widget _buildLocationField({
    required TextEditingController controller,
    required String label,
    required String hint,
    required IconData icon,
  }) {
    return TextFormField(
      controller: controller,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        prefixIcon: Icon(icon),
        border: const OutlineInputBorder(),
        filled: true,
        fillColor: Colors.white,
        suffixIcon: IconButton(
          icon: const Icon(Icons.location_searching),
          onPressed: () => _showLocationPicker(controller),
        ),
      ),
    );
  }

  Widget _buildSearchResults() {
    if (!_hasSearched) {
      return _buildEmptyState();
    }

    if (_isLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(),
            SizedBox(height: 16),
            Text('Searching for rides...'),
          ],
        ),
      );
    }

    if (_searchResults.isEmpty && _alternatives.isEmpty) {
      return _buildNoResultsState();
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (_searchResults.isNotEmpty) ...[
            Text(
              widget.language == 'en' ? 'Available Rides' : 'Viajes Disponibles',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            
            ..._searchResults.map((match) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: RideMatchCard(
                match: match,
                language: widget.language,
                onTap: () => _navigateToRideDetails(match.ride),
                onRequest: () => _requestRide(match.ride),
              ),
            )),
          ],
          
          if (_alternatives.isNotEmpty) ...[
            if (_searchResults.isNotEmpty) const SizedBox(height: 24),
            
            Text(
              widget.language == 'en' ? 'Alternative Options' : 'Opciones Alternativas',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 12),
            
            ..._alternatives.map((alternative) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: AlternativeRideCard(
                alternative: alternative,
                language: widget.language,
                onTap: () => _navigateToRideDetails(alternative.ride),
              ),
            )),
          ],
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.search,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            widget.language == 'en' 
                ? 'Find your next ride'
                : 'Encuentra tu próximo viaje',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.language == 'en'
                ? 'Enter your pickup and destination to get started'
                : 'Ingresa tu punto de recogida y destino para comenzar',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildNoResultsState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.directions_car_outlined,
            size: 80,
            color: Colors.grey[400],
          ),
          const SizedBox(height: 16),
          Text(
            widget.language == 'en' 
                ? 'No rides found'
                : 'No se encontraron viajes',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              color: Colors.grey[600],
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            widget.language == 'en'
                ? 'Try adjusting your search criteria or post a wanted ride request'
                : 'Intenta ajustar tus criterios de búsqueda o publica una solicitud de viaje',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.grey[500],
            ),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: _postWantedRide,
            icon: const Icon(Icons.add),
            label: Text(
              widget.language == 'en' 
                  ? 'Post Wanted Ride' 
                  : 'Publicar Viaje Buscado',
            ),
          ),
        ],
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

  void _searchRides() async {
    if (_originController.text.trim().isEmpty || _destinationController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.language == 'en'
                ? 'Please enter both pickup and destination'
                : 'Por favor ingresa tanto el punto de recogida como el destino',
          ),
          backgroundColor: Colors.red[600],
        ),
      );
      return;
    }

    setState(() {
      _isLoading = true;
      _hasSearched = true;
    });

    // Create search request
    DateTime desiredDateTime = DateTime(
      _selectedDate.year,
      _selectedDate.month,
      _selectedDate.day,
      _selectedTime.hour,
      _selectedTime.minute,
    );

    RideSearchRequest request = RideSearchRequest(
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
      desiredDepartureTime: desiredDateTime,
      seatsNeeded: _seatsNeeded,
      ubCommunityOnly: widget.ubCommunityMode,
    );

    try {
      List<RideMatch> matches = await RideService.searchRides(request);
      
      // If no matches, get alternatives
      List<AlternativeOption> alternatives = [];
      if (matches.isEmpty) {
        // This would use a mock request for the algorithm
        alternatives = MatchingAlgorithm.suggestAlternatives(
          RideRequest(
            id: 'search',
            riderId: widget.currentUser.id,
            rideId: 'search',
            createdAt: desiredDateTime,
          ),
          matches.map((m) => m.ride).toList(),
        );
      }

      setState(() {
        _searchResults = matches;
        _alternatives = alternatives;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            widget.language == 'en'
                ? 'Search failed: ${e.toString()}'
                : 'Búsqueda falló: ${e.toString()}',
          ),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }

  void _navigateToRideDetails(Ride ride) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => RideDetailsScreen(
          ride: ride,
          currentUser: widget.currentUser,
          language: widget.language,
        ),
      ),
    );
  }

  void _requestRide(Ride ride) async {
    // Quick request without going to details
    RideResult result = await RideService.requestRide(
      ride.id,
      _seatsNeeded,
      message: widget.language == 'en' ? 'Hi, I would like to join your ride!' : '¡Hola, me gustaría unirme a tu viaje!',
    );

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

  void _postWantedRide() {
    // Navigate to post ride screen with pre-filled wanted ride data
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.language == 'en'
              ? 'Wanted ride feature coming soon!'
              : '¡Función de viaje buscado próximamente!',
        ),
      ),
    );
  }
}