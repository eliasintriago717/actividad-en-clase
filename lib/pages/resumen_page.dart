import 'package:flutter/material.dart';
import '../widgets/resumen_metric_card.dart';

class ResumenPage extends StatefulWidget {
  final double totalVentasTurno;
  final int cantidadPedidos;
  final double totalVueltosEntregados;
  final VoidCallback onReiniciarTurno;

  const ResumenPage({
    super.key,
    required this.totalVentasTurno,
    required this.cantidadPedidos,
    required this.totalVueltosEntregados,
    required this.onReiniciarTurno,
  });

  @override
  State<ResumenPage> createState() => _ResumenPageState();
}

class _ResumenPageState extends State<ResumenPage> {
  String _mensajeReinicio = '';

  void _manejarReinicio() {
    widget.onReiniciarTurno();
    setState(() {
      _mensajeReinicio = 'Turno reiniciado. Todos los acumulados volvieron a \$0.00 / 0 pedidos.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final double ticketPromedio = widget.cantidadPedidos > 0
        ? widget.totalVentasTurno / widget.cantidadPedidos
        : 0.0;

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Resumen del turno actual',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ResumenMetricCard(
            titulo: 'Total de ventas del turno',
            valor: '\$${widget.totalVentasTurno.toStringAsFixed(2)}',
            icono: Icons.attach_money,
          ),
          ResumenMetricCard(
            titulo: 'Pedidos realizados',
            valor: '${widget.cantidadPedidos}',
            icono: Icons.receipt_long,
          ),
          ResumenMetricCard(
            titulo: 'Ticket promedio por pedido',
            valor: '\$${ticketPromedio.toStringAsFixed(2)}',
            icono: Icons.analytics,
          ),
          ResumenMetricCard(
            titulo: 'Total de vueltos entregados',
            valor: '\$${widget.totalVueltosEntregados.toStringAsFixed(2)}',
            icono: Icons.payments,
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: _manejarReinicio,
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.redAccent.shade700,
              foregroundColor: Colors.white,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text(
              'Reiniciar Turno',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
          const SizedBox(height: 12),
          if (_mensajeReinicio.isNotEmpty)
            Text(
              _mensajeReinicio,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: Colors.greenAccent,
              ),
            ),
        ],
      ),
    );
  }
}