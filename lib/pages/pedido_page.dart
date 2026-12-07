import 'package:flutter/material.dart';
import '../models/producto_cafe.dart';

class PedidoPage extends StatefulWidget {
  final List<ProductoCafe> productos;
  final void Function(double totalPedido, double vuelto) onRegistrarCobro;

  const PedidoPage({
    super.key,
    required this.productos,
    required this.onRegistrarCobro,
  });

  @override
  State<PedidoPage> createState() => _PedidoPageState();
}

class _PedidoPageState extends State<PedidoPage> {
  final List<TextEditingController> _cantidadControllers = [];
  final TextEditingController _pagoController = TextEditingController();

  String _mensajeEstado = '';
  bool _esError = false;
  double? _totalCalculado;
  double? _vueltoCalculado;
  bool _pedidoCalculadoValido = false;

  @override
  void initState() {
    super.initState();
    _sincronizarControllers();
  }

  @override
  void didUpdateWidget(covariant PedidoPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.productos.length != widget.productos.length) {
      _sincronizarControllers();
    }
  }

  void _sincronizarControllers() {
    for (final c in _cantidadControllers) {
      c.dispose();
    }
    _cantidadControllers.clear();
    for (int i = 0; i < widget.productos.length; i++) {
      _cantidadControllers.add(TextEditingController(text: '0'));
    }
  }

  @override
  void dispose() {
    for (final c in _cantidadControllers) {
      c.dispose();
    }
    _pagoController.dispose();
    super.dispose();
  }

  void _calcularPedido() {
    double subtotalGeneral = 0.0;
    int totalUnidades = 0;

    for (int i = 0; i < widget.productos.length; i++) {
      final textoCantidad = _cantidadControllers[i].text.trim();
      if (textoCantidad.isEmpty) {
        setState(() {
          _esError = true;
          _pedidoCalculadoValido = false;
          _mensajeEstado =
              'La cantidad de "${widget.productos[i].nombre}" no puede estar vacía (usa 0 si no aplica).';
        });
        return;
      }

      final int? cantidad = int.tryParse(textoCantidad);
      if (cantidad == null) {
        setState(() {
          _esError = true;
          _pedidoCalculadoValido = false;
          _mensajeEstado =
              'La cantidad de "${widget.productos[i].nombre}" debe ser un número entero válido.';
        });
        return;
      }

      if (cantidad < 0) {
        setState(() {
          _esError = true;
          _pedidoCalculadoValido = false;
          _mensajeEstado =
              'La cantidad de "${widget.productos[i].nombre}" no puede ser negativa.';
        });
        return;
      }

      totalUnidades += cantidad;
      subtotalGeneral += cantidad * widget.productos[i].precio;
    }

    if (totalUnidades == 0 || subtotalGeneral <= 0) {
      setState(() {
        _esError = true;
        _pedidoCalculadoValido = false;
        _mensajeEstado = 'Ingresa al menos 1 unidad en algún producto para calcular el pedido.';
      });
      return;
    }

    final textoPago = _pagoController.text.trim().replaceAll(',', '.');
    if (textoPago.isEmpty) {
      setState(() {
        _esError = true;
        _pedidoCalculadoValido = false;
        _mensajeEstado = 'Ingresa el monto pagado por el cliente.';
      });
      return;
    }

    final double? montoPagado = double.tryParse(textoPago);
    if (montoPagado == null) {
      setState(() {
        _esError = true;
        _pedidoCalculadoValido = false;
        _mensajeEstado = 'El monto pagado debe ser un número válido.';
      });
      return;
    }

    if (montoPagado < 0) {
      setState(() {
        _esError = true;
        _pedidoCalculadoValido = false;
        _mensajeEstado = 'El monto pagado no puede ser negativo.';
      });
      return;
    }

    if (montoPagado < subtotalGeneral) {
      setState(() {
        _esError = true;
        _pedidoCalculadoValido = false;
        _mensajeEstado =
            'Pago insuficiente: el total es \$${subtotalGeneral.toStringAsFixed(2)} y el cliente pagó \$${montoPagado.toStringAsFixed(2)}.';
      });
      return;
    }

    final double vuelto = montoPagado - subtotalGeneral;

    setState(() {
      _esError = false;
      _pedidoCalculadoValido = true;
      _totalCalculado = subtotalGeneral;
      _vueltoCalculado = vuelto;
      _mensajeEstado =
          'Cálculo listo. Total: \$${subtotalGeneral.toStringAsFixed(2)} | Vuelto: \$${vuelto.toStringAsFixed(2)}';
    });
  }

  void _registrarCobroActual() {
    if (!_pedidoCalculadoValido || _totalCalculado == null || _vueltoCalculado == null) {
      setState(() {
        _esError = true;
        _mensajeEstado = 'Primero calcula un pedido válido antes de registrar el cobro.';
      });
      return;
    }

    final double totalRegistrado = _totalCalculado!;
    final double vueltoRegistrado = _vueltoCalculado!;

    widget.onRegistrarCobro(totalRegistrado, vueltoRegistrado);

    setState(() {
      for (final c in _cantidadControllers) {
        c.text = '0';
      }
      _pagoController.clear();
      _pedidoCalculadoValido = false;
      _totalCalculado = null;
      _vueltoCalculado = null;
      _esError = false;
      _mensajeEstado =
          'Cobro registrado: \$${totalRegistrado.toStringAsFixed(2)} (Vuelto: \$${vueltoRegistrado.toStringAsFixed(2)}).';
    });
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Cantidades del pedido',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          ...List.generate(widget.productos.length, (index) {
            final producto = widget.productos[index];
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: TextField(
                controller: _cantidadControllers[index],
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: '${producto.nombre} (\$${producto.precio.toStringAsFixed(2)})',
                  hintText: 'Cantidad (0 o más)',
                  filled: true,
                  fillColor: const Color(0xFF1E1E1E),
                  border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                ),
              ),
            );
          }),
          const SizedBox(height: 8),
          TextField(
            controller: _pagoController,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            decoration: InputDecoration(
              labelText: 'Monto pagado por el cliente (\$)',
              hintText: 'Ej. 10.00',
              filled: true,
              fillColor: const Color(0xFF1E1E1E),
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
            ),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: _calcularPedido,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFFF6D00),
              foregroundColor: Colors.black,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text(
              'Calcular Total y Vuelto',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
          const SizedBox(height: 10),
          ElevatedButton(
            onPressed: _registrarCobroActual,
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFF2C2C2C),
              foregroundColor: const Color(0xFFFF9E40),
              side: const BorderSide(color: Color(0xFFFF6D00)),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            child: const Text(
              'Registrar Cobro en el Turno',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15),
            ),
          ),
          const SizedBox(height: 16),
          if (_totalCalculado != null && _vueltoCalculado != null) ...[
            Text(
              'Total del pedido: \$${_totalCalculado!.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            Text(
              'Vuelto a entregar: \$${_vueltoCalculado!.toStringAsFixed(2)}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Color(0xFFFF9E40)),
            ),
            const SizedBox(height: 10),
          ],
          if (_mensajeEstado.isNotEmpty)
            Text(
              _mensajeEstado,
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
                color: _esError ? Colors.redAccent : Colors.greenAccent,
              ),
            ),
        ],
      ),
    );
  }
}