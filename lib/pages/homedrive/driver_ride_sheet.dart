import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

class DriverRideSheet extends StatefulWidget {
  final ScrollController scrollController;
  final bool isOnline;
  final bool hasActiveRide;
  final Map<String, dynamic>? currentRide;
  final VoidCallback onToggleOnline;
  final Function(Map<String, dynamic>) onRideAccepted;
  final VoidCallback onRideCompleted;

  const DriverRideSheet({
    super.key,
    required this.scrollController,
    required this.isOnline,
    required this.hasActiveRide,
    this.currentRide,
    required this.onToggleOnline,
    required this.onRideAccepted,
    required this.onRideCompleted,
  });

  @override
  State<DriverRideSheet> createState() => _DriverRideSheetState();
}

class _DriverRideSheetState extends State<DriverRideSheet> {
  void _simulateRideRequest() {
    final ride = {
      'id': 'ride_${DateTime.now().millisecondsSinceEpoch}',
      'passengerName': 'Juan Pérez',
      'passengerRating': 4.8,
      'origin': 'Av. Arequipa 123, Miraflores',
      'destination': 'Jockey Plaza, Santiago de Surco',
      'distance': '2.5 km',
      'duration': '8 min',
      'price': 'S/ 12.00',
    };
    widget.onRideAccepted(ride);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF1A1A1A),
        borderRadius: const BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.3),
            blurRadius: 20,
            spreadRadius: 5,
          ),
        ],
      ),
      child: Column(
        children: [
          // Handle
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white30,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          Expanded(
            child: ListView(
              controller: widget.scrollController,
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
              children: [
                if (!widget.hasActiveRide) ...[
                  _buildOnlineStatus(),
                  const SizedBox(height: 20),
                  if (widget.isOnline) _buildWaitingForRides(),
                ] else ...[
                  _buildActiveRide(),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOnlineStatus() {
    return Column(
      children: [
        Text(
          widget.isOnline ? 'Modo Conductor Activo' : 'Estás Offline',
          style: GoogleFonts.montserrat(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: ElevatedButton(
            onPressed: widget.onToggleOnline,
            style: ElevatedButton.styleFrom(
              backgroundColor: widget.isOnline ? const Color(0xFFF44336) : const Color(0xFF4CAF50),
              padding: const EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(
              widget.isOnline ? 'DESACTIVAR' : 'ACTIVAR MODO CONDUCTOR',
              style: GoogleFonts.montserrat(
                fontWeight: FontWeight.w600,
                fontSize: 16,
                color: Colors.white,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildWaitingForRides() {
    return Column(
      children: [
        Icon(
          Icons.directions_car_rounded,
          color: const Color(0xFFD4AF37),
          size: 64,
        ),
        const SizedBox(height: 16),
        Text(
          'Esperando solicitudes',
          style: GoogleFonts.montserrat(
            color: Colors.white70,
            fontSize: 16,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          'Te notificaremos cuando recibas una carrera',
          style: GoogleFonts.montserrat(
            color: Colors.white54,
            fontSize: 14,
          ),
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 20),
        // Botón de simulación (para testing)
        ElevatedButton(
          onPressed: _simulateRideRequest,
          style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFFD4AF37),
            foregroundColor: Colors.black,
          ),
          child: Text('Simular Carrera (Testing)'),
        ),
      ],
    );
  }

  Widget _buildActiveRide() {
    final ride = widget.currentRide;
    if (ride == null) return SizedBox();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Carrera Activa',
          style: GoogleFonts.montserrat(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        const SizedBox(height: 16),
        _buildRideInfoItem('Pasajero', ride['passengerName']),
        _buildRideInfoItem('Calificación', '${ride['passengerRating']} ⭐'),
        _buildRideInfoItem('Desde', ride['origin']),
        _buildRideInfoItem('Hacia', ride['destination']),
        _buildRideInfoItem('Distancia', ride['distance']),
        _buildRideInfoItem('Tiempo', ride['duration']),
        _buildRideInfoItem('Precio', ride['price']),
        const SizedBox(height: 20),
        Row(
          children: [
            Expanded(
              child: OutlinedButton(
                onPressed: () {
                  // Lógica para rechazar carrera
                  widget.onRideCompleted();
                },
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text('Rechazar'),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: ElevatedButton(
                onPressed: () {
                  // Lógica para aceptar/continuar carrera
                  widget.onRideCompleted();
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: Text(widget.hasActiveRide ? 'Completar' : 'Aceptar'),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildRideInfoItem(String title, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Text(
            '$title: ',
            style: GoogleFonts.montserrat(
              color: Colors.white70,
              fontWeight: FontWeight.w500,
            ),
          ),
          Expanded(
            child: Text(
              value,
              style: GoogleFonts.montserrat(
                color: Colors.white,
                fontWeight: FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}