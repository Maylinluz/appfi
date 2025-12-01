import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../models/models.dart';
import '../../services/auth_service.dart';
import '../../services/data_service.dart';
import 'package:intl/intl.dart';

class ReservationDetailScreen extends StatefulWidget {
  final TimeSlot timeSlot;
  final DateTime date;

  const ReservationDetailScreen({
    required this.timeSlot,
    required this.date,
    super.key,
  });

  @override
  State<ReservationDetailScreen> createState() =>
      _ReservationDetailScreenState();
}

class _ReservationDetailScreenState extends State<ReservationDetailScreen> {
  late TextEditingController _childNameController;
  late TextEditingController _notesController;
  int? _childAge;
  int? _guestCount;
  final Set<String> _selectedServiceIds = {};
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _childNameController = TextEditingController();
    _notesController = TextEditingController();
  }

  @override
  void dispose() {
    _childNameController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _confirmReservation() async {
    if (_childNameController.text.isEmpty ||
        _childAge == null ||
        _guestCount == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Por favor completa todos los campos')),
      );
      return;
    }

    setState(() => _isLoading = true);

    try {
      final authService = context.read<AuthService>();
      final dataService = context.read<DataService>();

      // Obtener servicios seleccionados
      final allServices = dataService.getAllExtraServices();
      final selectedServices = allServices
          .where((s) => _selectedServiceIds.contains(s.id))
          .toList();

      // Calcular monto de señal (50% del total)
      double servicesCost =
          selectedServices.fold(0, (sum, s) => sum + s.price);
      double totalCost = widget.timeSlot.price + servicesCost;
      double signalAmount = totalCost * 0.5; // 50%

      // Crear reserva
      final reservation = Reservation(
        customerId: authService.currentUser!.id,
        timeSlotId: widget.timeSlot.id,
        date: widget.date,
        extraServices: selectedServices,
        signalAmount: signalAmount,
        status: ReservationStatus.pending,
        paymentStatus: PaymentStatus.pending,
        childName: _childNameController.text.trim(),
        childAge: _childAge!,
        guestCount: _guestCount!,
        notes: _notesController.text.isEmpty ? null : _notesController.text,
      );

      // Guardar reserva
      await dataService.createReservation(reservation);

      // Crear checklist automático para staff
      final checklist = PreparationChecklist(
        reservationId: reservation.id,
        items: _generateDefaultChecklist(selectedServices),
      );
      await dataService.createChecklist(checklist);

      setState(() => _isLoading = false);

      if (!mounted) return;

      // Ir a pantalla de pago
      Navigator.of(context).push(
        MaterialPageRoute(
          builder: (context) =>
              PaymentScreen(reservation: reservation),
        ),
      );
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.toString()}')),
        );
      }
    }
  }

  List<ChecklistItem> _generateDefaultChecklist(
      List<ExtraService> services) {
    final items = [
      ChecklistItem(
        title: 'Preparar local',
        description: 'Limpiar y preparar el espacio',
      ),
      ChecklistItem(
        title: 'Revisar decoración',
        description: 'Verificar que decoración esté conforme',
      ),
    ];

    // Agregar items según servicios
    for (final service in services) {
      if (service.category == 'animation') {
        items.add(ChecklistItem(
          title: 'Preparar actividades',
          description: 'Organizar juegos y entretenimiento',
        ));
      } else if (service.category == 'catering') {
        items.add(ChecklistItem(
          title: 'Preparar alimentos',
          description: 'Verificar comida y bebidas',
        ));
      } else if (service.category == 'decoration') {
        items.add(ChecklistItem(
          title: 'Verificar decoración temática',
          description: 'Confirmar temática instalada',
        ));
      }
    }

    items.add(ChecklistItem(
      title: 'Última revisión',
      description: 'Inspección final antes de los clientes',
    ));

    return items;
  }

  @override
  Widget build(BuildContext context) {
    final dataService = context.read<DataService>();
    final allServices = dataService.getAllExtraServices();

    // Calcular totales
    final selectedServices = allServices
        .where((s) => _selectedServiceIds.contains(s.id))
        .toList();
    double servicesCost =
        selectedServices.fold(0, (sum, s) => sum + s.price);
    double totalCost = widget.timeSlot.price + servicesCost;
    double signalAmount = totalCost * 0.5;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalles de Reserva'),
        backgroundColor: Colors.purple,
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Resumen franja
            Container(
              color: Colors.purple.shade100,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Fecha y Hora',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat('dd MMM yyyy', 'es_ES').format(widget.date),
                      ),
                      Text(
                        widget.timeSlot.displayTime,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'Precio: \$${widget.timeSlot.price.toStringAsFixed(2)}',
                    style: const TextStyle(color: Colors.green),
                  ),
                ],
              ),
            ),

            // Formulario
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Nombre niño
                  const Text(
                    'Nombre del niño',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _childNameController,
                    decoration: InputDecoration(
                      hintText: 'Ej. Juan García',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.child_care),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Edad
                  const Text(
                    'Edad del niño',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: _childAge,
                    items: List.generate(
                      13,
                      (i) => DropdownMenuItem(
                        value: i + 2,
                        child: Text('${i + 2} años'),
                      ),
                    ),
                    onChanged: (value) => setState(() => _childAge = value),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.cake),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Cantidad de invitados
                  const Text(
                    'Cantidad de invitados (incluye al cumpleañero)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<int>(
                    value: _guestCount,
                    items: List.generate(
                      31,
                      (i) => DropdownMenuItem(
                        value: i + 5,
                        child: Text('${i + 5} niños'),
                      ),
                    ),
                    onChanged: (value) => setState(() => _guestCount = value),
                    decoration: InputDecoration(
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                      prefixIcon: const Icon(Icons.group),
                    ),
                  ),
                  const SizedBox(height: 20),

                  // Servicios extras
                  const Text(
                    'Servicios Extras',
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 12),
                  ...allServices.map((service) {
                    return Card(
                      margin: const EdgeInsets.only(bottom: 12),
                      child: CheckboxListTile(
                        title: Text(service.name),
                        subtitle: Text(service.description),
                        secondary: Text(
                          '\$${service.price.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        value: _selectedServiceIds.contains(service.id),
                        onChanged: (selected) {
                          setState(() {
                            if (selected ?? false) {
                              _selectedServiceIds.add(service.id);
                            } else {
                              _selectedServiceIds.remove(service.id);
                            }
                          });
                        },
                      ),
                    );
                  }),
                  const SizedBox(height: 20),

                  // Notas
                  const Text(
                    'Notas adicionales (opcional)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  TextField(
                    controller: _notesController,
                    maxLines: 3,
                    decoration: InputDecoration(
                      hintText: 'Ej. Alergia a frutos secos...',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Resumen de costos
            Container(
              color: Colors.grey[100],
              padding: const EdgeInsets.all(16),
              margin: const EdgeInsets.symmetric(vertical: 16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Alquiler local:'),
                      Text('\$${widget.timeSlot.price.toStringAsFixed(2)}'),
                    ],
                  ),
                  if (servicesCost > 0)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        const Text('Servicios extras:'),
                        Text('\$${servicesCost.toStringAsFixed(2)}'),
                      ],
                    ),
                  const Divider(),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '\$${totalCost.toStringAsFixed(2)}',
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.blue[100],
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Señal a pagar (50%):',
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '\$${signalAmount.toStringAsFixed(2)}',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: Colors.blue,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // Botón confirmar
            Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _confirmReservation,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                  ),
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Text(
                          'Ir a Pago',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
                          ),
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Pantalla de pago
class PaymentScreen extends StatefulWidget {
  final Reservation reservation;

  const PaymentScreen({
    required this.reservation,
    super.key,
  });

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  late TextEditingController _cardController;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _cardController = TextEditingController();
  }

  @override
  void dispose() {
    _cardController.dispose();
    super.dispose();
  }

  Future<void> _processPayment() async {
    if (_cardController.text.length != 16) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Número de tarjeta debe tener 16 dígitos')),
      );
      return;
    }

    setState(() => _isProcessing = true);

    // Simular procesamiento
    await Future.delayed(const Duration(seconds: 2));

    setState(() => _isProcessing = false);

    if (!mounted) return;

    // Actualizar reserva como confirmada
    final dataService = context.read<DataService>();
    final updatedReservation = Reservation(
      id: widget.reservation.id,
      customerId: widget.reservation.customerId,
      timeSlotId: widget.reservation.timeSlotId,
      date: widget.reservation.date,
      extraServices: widget.reservation.extraServices,
      signalAmount: widget.reservation.signalAmount,
      status: ReservationStatus.confirmed,
      paymentStatus: PaymentStatus.completed,
      childName: widget.reservation.childName,
      childAge: widget.reservation.childAge,
      guestCount: widget.reservation.guestCount,
      notes: widget.reservation.notes,
      createdAt: widget.reservation.createdAt,
      modifiedAt: DateTime.now(),
      contractUrl: 'assets/contracts/${widget.reservation.id}.pdf',
    );

    await dataService.updateReservation(updatedReservation);

    // Mostrar éxito
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('¡Pago Exitoso!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Tu reserva ha sido confirmada.'),
            const SizedBox(height: 16),
            Text('Número de reserva: ${widget.reservation.id}'),
            const SizedBox(height: 8),
            Text(
              'Señal pagada: \$${widget.reservation.signalAmount.toStringAsFixed(2)}',
            ),
            const SizedBox(height: 16),
            const Text('Tu contrato está listo para descargar.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.of(context).pop(); // Cerrar dialog
              Navigator.of(context).pop(); // Volver a calendar
              Navigator.of(context).pop(); // Volver a home
            },
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Pagar Señal'),
        backgroundColor: Colors.purple,
      ),
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Resumen
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Resumen de Pago',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Niño:'),
                          Text(
                            widget.reservation.childName,
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Invitados:'),
                          Text(
                            '${widget.reservation.guestCount}',
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      const Divider(),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text('Monto a pagar:'),
                          Text(
                            '\$${widget.reservation.signalAmount.toStringAsFixed(2)}',
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: Colors.green,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 32),

              // Formulario de pago
              const Text(
                'Información de Tarjeta',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _cardController,
                decoration: InputDecoration(
                  hintText: 'Número de tarjeta (16 dígitos)',
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                  ),
                  prefixIcon: const Icon(Icons.credit_card),
                ),
                keyboardType: TextInputType.number,
                maxLength: 16,
              ),
              const SizedBox(height: 24),

              // Info
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue[50],
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Datos de Demo:',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                    SizedBox(height: 8),
                    Text('Tarjeta: 4242424242424242'),
                    Text('Vencimiento: 12/25'),
                    Text('CVC: 123'),
                  ],
                ),
              ),
              const SizedBox(height: 32),

              // Botón pagar
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isProcessing ? null : _processPayment,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.green,
                  ),
                  child: _isProcessing
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            valueColor:
                                AlwaysStoppedAnimation(Colors.white),
                          ),
                        )
                      : const Text(
                          'Procesar Pago',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            color: Colors.white,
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
}
