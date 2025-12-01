import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../services/auth_service.dart';
import '../../services/data_service.dart';
import '../../models/models.dart';
import 'package:intl/intl.dart';

class MyReservationsScreen extends StatefulWidget {
  const MyReservationsScreen({super.key});

  @override
  State<MyReservationsScreen> createState() => _MyReservationsScreenState();
}

class _MyReservationsScreenState extends State<MyReservationsScreen> {
  @override
  Widget build(BuildContext context) {
    final authService = context.read<AuthService>();
    final dataService = context.read<DataService>();
    
    if (!authService.isAuthenticated) {
      return const Center(child: Text('No autenticado'));
    }

    final reservations = dataService
        .getReservationsByCustomerId(authService.currentUser!.id);

    return reservations.isEmpty
        ? const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.event_note, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text('Aún no tienes reservas'),
                SizedBox(height: 8),
                Text(
                  'Crea una desde la pestaña "Reservar"',
                  style: TextStyle(color: Colors.grey),
                ),
              ],
            ),
          )
        : ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: reservations.length,
            itemBuilder: (context, index) {
              final reservation = reservations[index];
              final timeSlot = dataService.getTimeSlotById(reservation.timeSlotId);

              return Card(
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Encabezado
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Niño: ${reservation.childName}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getStatusColor(
                                  reservation.status),
                              borderRadius: BorderRadius.circular(4),
                            ),
                            child: Text(
                              _getStatusText(reservation.status),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Detalles
                      Row(
                        children: [
                          const Icon(Icons.calendar_today, size: 16),
                          const SizedBox(width: 8),
                          Text(
                            DateFormat('dd MMM yyyy', 'es_ES')
                                .format(reservation.date),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      if (timeSlot != null)
                        Row(
                          children: [
                            const Icon(Icons.schedule, size: 16),
                            const SizedBox(width: 8),
                            Text(timeSlot.displayTime),
                          ],
                        ),
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.people, size: 16),
                          const SizedBox(width: 8),
                          Text('${reservation.guestCount} invitados (${reservation.childAge} años)'),
                        ],
                      ),
                      const SizedBox(height: 12),

                      // Costos
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[100],
                          borderRadius: BorderRadius.circular(4),
                        ),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text('Total:'),
                            Text(
                              '\$${reservation.totalCost.toStringAsFixed(2)}',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),

                      // Servicios
                      if (reservation.extraServices.isNotEmpty)
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Servicios:',
                              style: TextStyle(fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 8),
                            ...reservation.extraServices.map((service) {
                              return Padding(
                                padding: const EdgeInsets.only(bottom: 4),
                                child: Text(
                                  '• ${service.name}',
                                  style: const TextStyle(fontSize: 14),
                                ),
                              );
                            }),
                            const SizedBox(height: 12),
                          ],
                        ),

                      // Botones
                      Row(
                        children: [
                          if (reservation.status == ReservationStatus.confirmed)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Contrato descargado'),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.download),
                                label: const Text('Contrato'),
                              ),
                            ),
                          if (reservation.status != ReservationStatus.cancelled)
                            const SizedBox(width: 8),
                          if (reservation.status != ReservationStatus.cancelled)
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () {
                                  _showCancelDialog(
                                    context,
                                    reservation,
                                    dataService,
                                  );
                                },
                                icon: const Icon(Icons.close),
                                label: const Text('Cancelar'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: Colors.red,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            },
          );
  }

  Color _getStatusColor(ReservationStatus status) {
    return switch (status) {
      ReservationStatus.pending => Colors.orange,
      ReservationStatus.confirmed => Colors.green,
      ReservationStatus.cancelled => Colors.grey,
      ReservationStatus.completed => Colors.blue,
    };
  }

  String _getStatusText(ReservationStatus status) {
    return switch (status) {
      ReservationStatus.pending => 'Pendiente',
      ReservationStatus.confirmed => 'Confirmada',
      ReservationStatus.cancelled => 'Cancelada',
      ReservationStatus.completed => 'Completada',
    };
  }

  void _showCancelDialog(
    BuildContext context,
    Reservation reservation,
    DataService dataService,
  ) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('¿Cancelar reserva?'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Se procesará un reembolso según la política:'),
            const SizedBox(height: 12),
            const Text('• 48h+ antes: 80% del total'),
            const Text('• 24-48h antes: 50% del total'),
            const Text('• Menos de 24h: sin reembolso'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('No, continuar'),
          ),
          TextButton(
            onPressed: () {
              dataService.cancelReservation(
                reservation.id,
                'Cancelada por cliente',
              );
              Navigator.of(context).pop();
              setState(() {});
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Reserva cancelada'),
                ),
              );
            },
            child: const Text(
              'Sí, cancelar',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }
}

