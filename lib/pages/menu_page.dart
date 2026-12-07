import 'package:flutter/material.dart';
import '../models/producto_cafe.dart';
import '../widgets/producto_precio_tile.dart';

class MenuPage extends StatefulWidget {
  final List<ProductoCafe> productos;
  final void Function(String idProducto, double nuevoPrecio) onActualizarPrecio;

  const MenuPage({
    super.key,
    required this.productos,
    required this.onActualizarPrecio,
  });

  @override
  State<MenuPage> createState() => _MenuPageState();
}

class _MenuPageState extends State<MenuPage> {
  final List<TextEditingController> _precioControllers = [];
  String _mensajeEstado = '';
  bool _esError = false;

  @override
  void initState() {
    super.initState();
    _sincronizarControllers();
  }

  @override
  void didUpdateWidget(covariant MenuPage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.productos.length != widget.productos.length) {
      _sincronizarControllers();
    }
  }

  void _sincronizarControllers() {
    for (final c in _precioControllers) {
      c.dispose();
    }
    _precioControllers.clear();
    for (final producto in widget.productos) {
      _precioControllers.add(
        TextEditingController(text: producto.precio.toStringAsFixed(2)),
      );
    }
  }

  @override
  void dispose() {
    for (final c in _precioControllers) {
      c.dispose();
    }
    super.dispose();
  }

  void _guardarPrecio(int index) {
    final producto = widget.productos[index];
    final textoPrecio = _precioControllers[index].text.trim().replaceAll(',', '.');

    if (textoPrecio.isEmpty) {
      setState(() {
        _esError = true;
        _mensajeEstado = 'Ingresa un nuevo precio para "${producto.nombre}".';
      });
      return;
    }

    final double? nuevoPrecio = double.tryParse(textoPrecio);
    if (nuevoPrecio == null) {
      setState(() {
        _esError = true;
        _mensajeEstado = 'El precio de "${producto.nombre}" debe ser un número válido.';
      });
      return;
    }

    if (nuevoPrecio <= 0) {
      setState(() {
        _esError = true;
        _mensajeEstado = 'El precio de "${producto.nombre}" debe ser mayor que \$0.00.';
      });
      return;
    }

    widget.onActualizarPrecio(producto.id, nuevoPrecio);

    setState(() {
      _precioControllers[index].text = nuevoPrecio.toStringAsFixed(2);
      _esError = false;
      _mensajeEstado =
          'Precio actualizado: "${producto.nombre}" ahora cuesta \$${nuevoPrecio.toStringAsFixed(2)}.';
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
            'Productos disponibles y precios',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          ...List.generate(widget.productos.length, (index) {
            final producto = widget.productos[index];
            return Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ProductoPrecioTile(producto: producto),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _precioControllers[index],
                        keyboardType: const TextInputType.numberWithOptions(decimal: true),
                        decoration: InputDecoration(
                          labelText: 'Nuevo precio (\$)',
                          filled: true,
                          fillColor: const Color(0xFF1E1E1E),
                          border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    ElevatedButton(
                      onPressed: () => _guardarPrecio(index),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFFF6D00),
                        foregroundColor: Colors.black,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                      ),
                      child: const Text(
                        'Actualizar',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 18),
              ],
            );
          }),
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