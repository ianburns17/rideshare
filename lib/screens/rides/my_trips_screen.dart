import 'package:flutter/material.dart';
import 'package:wayfare/models/user.dart';
import 'package:wayfare/models/ride.dart';
import 'package:wayfare/services/ride_service.dart';
import 'package:wayfare/utils/constants.dart';
import 'package:wayfare/widgets/ride_card.dart';

class MyTripsScreen extends StatefulWidget {
  final User currentUser;
  final String language;

  const MyTripsScreen({
    super.key,
    required this.currentUser,
    required this.language,
  });

  @override
  State<MyTripsScreen> createState() => _MyTripsScreenState();
}

class _MyTripsScreenState extends State<MyTripsScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  List<Ride> _myRides = [];
  List<RideRequest> _myRequests = [];
  List<RideRequest> _incomingRequests = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadData();
  }

  void _loadData() async {
    setState(() {
      _isLoading = true;
    });

    try {
      final myRides = await RideService.getMyRides();
      final myRequests = await RideService.getMyRequests();
      final incomingRequests = await RideService.getRideRequests();

      setState(() {
        _myRides = myRides;
        _myRequests = myRequests;
        _incomingRequests = incomingRequests;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(LocalizedStrings.get('my_trips', widget.language)),
        bottom: TabBar(
          controller: _tabController,
          tabs: [
            Tab(
              icon: const Icon(Icons.directions_car),
              text: widget.language == 'en' ? 'My Rides' : 'Mis Viajes',
            ),
            Tab(
              icon: const Icon(Icons.person),
              text: widget.language == 'en' ? 'As Passenger' : 'Como Pasajero',
            ),
            Tab(
              icon: const Icon(Icons.notifications),
              text: widget.language == 'en' ? 'Requests' : 'Solicitudes',
            ),
          ],
        ),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : TabBarView(
              controller: _tabController,
              children: [
                _buildMyRidesTab(),
                _buildMyRequestsTab(),
                _buildIncomingRequestsTab(),
              ],
            ),
    );
  }

  Widget _buildMyRidesTab() {
    if (_myRides.isEmpty) {
      return _buildEmptyState(
        icon: Icons.directions_car_outlined,
        title: widget.language == 'en' ? 'No rides posted' : 'No hay viajes publicados',
        subtitle: widget.language == 'en'
            ? 'Share your journey with others and help reduce traffic'
            : 'Comparte tu viaje con otros y ayuda a reducir el tráfico',
        buttonText: widget.language == 'en' ? 'Post a Ride' : 'Publicar Viaje',
        onButtonPressed: () => Navigator.of(context).pop(),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _myRides.length,
      itemBuilder: (context, index) {
        final ride = _myRides[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: MyRideCard(
            ride: ride,
            language: widget.language,
            onTap: () {
              // Navigate to ride management screen
            },
            onEdit: () => _editRide(ride),
            onCancel: () => _cancelRide(ride),
          ),
        );
      },
    );
  }

  Widget _buildMyRequestsTab() {
    if (_myRequests.isEmpty) {
      return _buildEmptyState(
        icon: Icons.search,
        title: widget.language == 'en' ? 'No ride requests' : 'No hay solicitudes de viaje',
        subtitle: widget.language == 'en'
            ? 'Find and request rides from other drivers'
            : 'Encuentra y solicita viajes de otros conductores',
        buttonText: widget.language == 'en' ? 'Find Rides' : 'Buscar Viajes',
        onButtonPressed: () => Navigator.of(context).pop(),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _myRequests.length,
      itemBuilder: (context, index) {
        final request = _myRequests[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: RequestCard(
            request: request,
            language: widget.language,
            isIncoming: false,
            onTap: () {
              // Navigate to request details
            },
            onAction: () => _cancelRequest(request),
          ),
        );
      },
    );
  }

  Widget _buildIncomingRequestsTab() {
    if (_incomingRequests.isEmpty) {
      return _buildEmptyState(
        icon: Icons.notifications_outlined,
        title: widget.language == 'en' ? 'No pending requests' : 'No hay solicitudes pendientes',
        subtitle: widget.language == 'en'
            ? 'Ride requests from other users will appear here'
            : 'Las solicitudes de viaje de otros usuarios aparecerán aquí',
        buttonText: null,
        onButtonPressed: null,
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _incomingRequests.length,
      itemBuilder: (context, index) {
        final request = _incomingRequests[index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 12),
          child: RequestCard(
            request: request,
            language: widget.language,
            isIncoming: true,
            onTap: () {
              // Navigate to request details
            },
            onAction: () => _acceptRequest(request),
            onReject: () => _rejectRequest(request),
          ),
        );
      },
    );
  }

  Widget _buildEmptyState({
    required IconData icon,
    required String title,
    required String subtitle,
    String? buttonText,
    VoidCallback? onButtonPressed,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              icon,
              size: 80,
              color: Colors.grey[400],
            ),
            const SizedBox(height: 16),
            Text(
              title,
              style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                color: Colors.grey[600],
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 8),
            Text(
              subtitle,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Colors.grey[500],
              ),
              textAlign: TextAlign.center,
            ),
            if (buttonText != null && onButtonPressed != null) ...[
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: onButtonPressed,
                child: Text(buttonText),
              ),
            ],
          ],
        ),
      ),
    );
  }

  void _editRide(Ride ride) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.language == 'en'
              ? 'Edit ride feature coming soon!'
              : '¡Función de editar viaje próximamente!',
        ),
      ),
    );
  }

  void _cancelRide(Ride ride) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(widget.language == 'en' ? 'Cancel Ride' : 'Cancelar Viaje'),
          content: Text(
            widget.language == 'en'
                ? 'Are you sure you want to cancel this ride? Passengers will be notified.'
                : '¿Estás seguro de que quieres cancelar este viaje? Se notificará a los pasajeros.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: Text(LocalizedStrings.get('no', widget.language)),
            ),
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
                _loadData(); // Refresh data
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(
                      widget.language == 'en'
                          ? 'Ride cancelled successfully'
                          : 'Viaje cancelado exitosamente',
                    ),
                    backgroundColor: Colors.orange[600],
                  ),
                );
              },
              child: Text(
                LocalizedStrings.get('yes', widget.language),
                style: TextStyle(color: Colors.red[600]),
              ),
            ),
          ],
        );
      },
    );
  }

  void _cancelRequest(RideRequest request) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.language == 'en'
              ? 'Request cancelled'
              : 'Solicitud cancelada',
        ),
        backgroundColor: Colors.orange[600],
      ),
    );
    _loadData();
  }

  void _acceptRequest(RideRequest request) async {
    RideResult result = await RideService.acceptRideRequest(request.id);
    
    if (result.success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: Colors.green[600],
        ),
      );
      _loadData();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result.message),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }

  void _rejectRequest(RideRequest request) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          widget.language == 'en'
              ? 'Request rejected'
              : 'Solicitud rechazada',
        ),
        backgroundColor: Colors.red[600],
      ),
    );
    _loadData();
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

// Additional card widgets for the trips screen
class MyRideCard extends StatelessWidget {
  final Ride ride;
  final String language;
  final VoidCallback onTap;
  final VoidCallback onEdit;
  final VoidCallback onCancel;

  const MyRideCard({
    super.key,
    required this.ride,
    required this.language,
    required this.onTap,
    required this.onEdit,
    required this.onCancel,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              '${ride.origin.displayName} → ${ride.destination.displayName}',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8),
            Text(
              '${ride.availableSeats}/${ride.totalSeats} ${language == 'en' ? 'seats available' : 'asientos disponibles'}',
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: onEdit,
                    child: Text(language == 'en' ? 'Edit' : 'Editar'),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: ElevatedButton(
                    onPressed: onCancel,
                    style: ElevatedButton.styleFrom(backgroundColor: Colors.red[600]),
                    child: Text(language == 'en' ? 'Cancel' : 'Cancelar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class RequestCard extends StatelessWidget {
  final RideRequest request;
  final String language;
  final bool isIncoming;
  final VoidCallback onTap;
  final VoidCallback onAction;
  final VoidCallback? onReject;

  const RequestCard({
    super.key,
    required this.request,
    required this.language,
    required this.isIncoming,
    required this.onTap,
    required this.onAction,
    this.onReject,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              isIncoming 
                  ? '${request.rider?.name ?? 'User'} ${language == 'en' ? 'wants to join' : 'quiere unirse'}'
                  : language == 'en' ? 'Your request' : 'Tu solicitud',
              style: const TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text('${request.seatsRequested} ${language == 'en' ? 'seats' : 'asientos'}'),
            if (request.message?.isNotEmpty == true) ...[
              const SizedBox(height: 4),
              Text('"${request.message}"', style: const TextStyle(fontStyle: FontStyle.italic)),
            ],
            const SizedBox(height: 12),
            if (isIncoming) ...[
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onReject,
                      child: Text(language == 'en' ? 'Reject' : 'Rechazar'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: onAction,
                      child: Text(language == 'en' ? 'Accept' : 'Aceptar'),
                    ),
                  ),
                ],
              ),
            ] else ...[
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: onAction,
                  child: Text(language == 'en' ? 'Cancel Request' : 'Cancelar Solicitud'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}