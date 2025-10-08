import 'package:flutter/material.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:intl/intl.dart';
import 'package:wayfare/models/ride.dart';
import 'package:wayfare/utils/constants.dart';
import 'package:wayfare/utils/matching_algorithm.dart';

class RideMatchCard extends StatelessWidget {
  final RideMatch match;
  final String language;
  final VoidCallback onTap;
  final VoidCallback onRequest;

  const RideMatchCard({
    super.key,
    required this.match,
    required this.language,
    required this.onTap,
    required this.onRequest,
  });

  @override
  Widget build(BuildContext context) {
    final ride = match.ride;
    final driver = ride.driver;
    
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header with driver info and compatibility score
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: Theme.of(context).primaryColor,
                    child: driver?.profilePhotoUrl != null
                        ? ClipOval(
                            child: Image.network(
                              driver!.profilePhotoUrl!,
                              width: 40,
                              height: 40,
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
                            ),
                          ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              driver?.name ?? 'Driver',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            const SizedBox(width: 8),
                            if (driver?.ubVerified == true)
                              Container(
                                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: Colors.blue[100],
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(Icons.verified, size: 10, color: Colors.blue[700]),
                                    const SizedBox(width: 2),
                                    Text(
                                      'UB',
                                      style: TextStyle(
                                        fontSize: 10,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.blue[700],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                        
                        Row(
                          children: [
                            RatingBarIndicator(
                              rating: driver?.rating ?? 5.0,
                              itemBuilder: (context, index) => Icon(
                                Icons.star,
                                color: Colors.amber[600],
                              ),
                              itemCount: 5,
                              itemSize: 14,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${driver?.rating.toStringAsFixed(1)} • ${driver?.completedTrips} trips',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  // Compatibility Score
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: _getScoreColor(match.compatibilityScore).withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      '${match.compatibilityScore.toInt()}% ${language == 'en' ? 'match' : 'compatible'}',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: _getScoreColor(match.compatibilityScore),
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Route Information
              Row(
                children: [
                  Expanded(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Colors.green[600],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                ride.origin.displayName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        
                        const SizedBox(height: 8),
                        
                        Row(
                          children: [
                            Container(
                              width: 8,
                              height: 8,
                              decoration: BoxDecoration(
                                color: Colors.red[600],
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                ride.destination.displayName,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w500,
                                ),
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(width: 16),
                  
                  // Time and Details
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        DateFormat('MMM d, h:mm a').format(ride.departureTime),
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      
                      if (match.timeDifferenceMinutes > 0)
                        Text(
                          '±${match.timeDifferenceMinutes}min',
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.orange[600],
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Trip Details Row
              Row(
                children: [
                  _buildDetailChip(
                    icon: Icons.people,
                    text: '${ride.availableSeats}/${ride.totalSeats} seats',
                    color: ride.availableSeats > 0 ? Colors.green[600]! : Colors.red[600]!,
                  ),
                  
                  const SizedBox(width: 8),
                  
                  _buildDetailChip(
                    icon: _getFareIcon(ride.fareType),
                    text: _getFareText(ride),
                    color: Colors.blue[600]!,
                  ),
                  
                  const SizedBox(width: 8),
                  
                  if (ride.nonSmoking)
                    _buildDetailChip(
                      icon: Icons.smoke_free,
                      text: language == 'en' ? 'No smoking' : 'No fumar',
                      color: Colors.green[600]!,
                    ),
                  
                  const Spacer(),
                  
                  // Distance info
                  if (match.originDistanceKm < 5)
                    Text(
                      '${match.originDistanceKm.toStringAsFixed(1)}km away',
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[600],
                      ),
                    ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Action Buttons
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: onTap,
                      child: Text(language == 'en' ? 'View Details' : 'Ver Detalles'),
                    ),
                  ),
                  
                  const SizedBox(width: 8),
                  
                  Expanded(
                    child: ElevatedButton(
                      onPressed: ride.availableSeats > 0 ? onRequest : null,
                      child: Text(language == 'en' ? 'Request Seat' : 'Solicitar Asiento'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailChip({
    required IconData icon,
    required String text,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 12, color: color),
          const SizedBox(width: 4),
          Text(
            text,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w500,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Color _getScoreColor(double score) {
    if (score >= 80) return Colors.green[600]!;
    if (score >= 60) return Colors.orange[600]!;
    return Colors.red[600]!;
  }

  IconData _getFareIcon(FareType fareType) {
    switch (fareType) {
      case FareType.free:
        return Icons.money_off;
      case FareType.suggested:
        return Icons.volunteer_activism;
      case FareType.fixed:
        return Icons.attach_money;
    }
  }

  String _getFareText(Ride ride) {
    switch (ride.fareType) {
      case FareType.free:
        return language == 'en' ? 'Free' : 'Gratis';
      case FareType.suggested:
        return language == 'en' ? 'Suggested' : 'Sugerido';
      case FareType.fixed:
        return 'BZ\$${ride.fareAmount?.toStringAsFixed(0) ?? '0'}';
    }
  }
}

class AlternativeRideCard extends StatelessWidget {
  final AlternativeOption alternative;
  final String language;
  final VoidCallback onTap;

  const AlternativeRideCard({
    super.key,
    required this.alternative,
    required this.language,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ride = alternative.ride;
    final driver = ride.driver;
    
    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: Colors.orange[300]!, width: 1),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Alternative badge
              Row(
                children: [
                  Icon(Icons.schedule, color: Colors.orange[600], size: 16),
                  const SizedBox(width: 4),
                  Text(
                    language == 'en' ? 'Alternative Option' : 'Opción Alternativa',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: Colors.orange[600],
                    ),
                  ),
                  const Spacer(),
                  Text(
                    alternative.suggestion,
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 12),
              
              // Simplified ride info
              Row(
                children: [
                  CircleAvatar(
                    radius: 16,
                    backgroundColor: Colors.grey[300],
                    child: driver?.profilePhotoUrl != null
                        ? ClipOval(
                            child: Image.network(
                              driver!.profilePhotoUrl!,
                              width: 32,
                              height: 32,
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
                              fontSize: 14,
                            ),
                          ),
                  ),
                  
                  const SizedBox(width: 12),
                  
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${ride.origin.displayName} → ${ride.destination.displayName}',
                          style: const TextStyle(
                            fontWeight: FontWeight.w500,
                          ),
                          overflow: TextOverflow.ellipsis,
                        ),
                        
                        Text(
                          DateFormat('MMM d, h:mm a').format(ride.departureTime),
                          style: TextStyle(
                            fontSize: 12,
                            color: Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  OutlinedButton(
                    onPressed: onTap,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                    ),
                    child: Text(
                      language == 'en' ? 'View' : 'Ver',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}