import 'package:flutter/material.dart';
import 'models/producto_cafe.dart';
import 'pages/pedido_page.dart';
import 'pages/menu_page.dart';
import 'pages/resumen_page.dart';

void main() {
  runApp(const CafeExpressApp());
}

class CafeExpressApp extends StatelessWidget {
  const CafeExpressApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Café Express',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF121212),
        colorScheme: const ColorScheme.dark(
          primary: Color(0xFFFF6D00),
          secondary: Color(0xFFFF9E40),
          surface: Color(0xFF1E1E1E),
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF1A1A1A),
          foregroundColor: Colors.white,
          elevation: 0,
        ),
        useMaterial3: true,
      ),
      home: const CafeHomeScaffold(),
    );
  }
}

class CafeHomeScaffold extends StatefulWidget {
  const CafeHomeScaffold({super.key});

  @override
  State<CafeHomeScaffold> createState() => _CafeHomeScaffoldState();
}

class _CafeHomeScaffoldState extends State<CafeHomeScaffold> {
  int _selectedIndex = 0;

  // Estado compartido en memoria del menú y del turno
  final List<ProductoCafe> _productos = [
    ProductoCafe(id: '1', nombre: 'Café Espresso', precio: 1.50),
    ProductoCafe(id: '2', nombre: 'Capuchino', precio: 2.50),
    ProductoCafe(id: '3', nombre: 'Croissant de Mantequilla', precio: 2.00),
  ];

  double _totalVentasTurno = 0.0;
  int _cantidadPedidos = 0;
  double _totalVueltosEntregados = 0.0;

  void _registrarCobro(double totalPedido, double vuelto) {
    setState(() {
      _totalVentasTurno += totalPedido;
      _cantidadPedidos += 1;
      _totalVueltosEntregados += vuelto;
    });
  }

  void _actualizarPrecioProducto(String idProducto, double nuevoPrecio) {
    setState(() {
      final index = _productos.indexWhere((p) => p.id == idProducto);
      if (index != -1) {
        _productos[index].precio = nuevoPrecio;
      }
    });
  }

  void _reiniciarTurno() {
    setState(() {
      _totalVentasTurno = 0.0;
      _cantidadPedidos = 0;
      _totalVueltosEntregados = 0.0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final List<Widget> pages = [
      PedidoPage(
        productos: _productos,
        onRegistrarCobro: _registrarCobro,
      ),
      MenuPage(
        productos: _productos,
        onActualizarPrecio: _actualizarPrecioProducto,
      ),
      ResumenPage(
        totalVentasTurno: _totalVentasTurno,
        cantidadPedidos: _cantidadPedidos,
        totalVueltosEntregados: _totalVueltosEntregados,
        onReiniciarTurno: _reiniciarTurno,
      ),
    ];

    const List<String> titulos = [
      'Café Express — Pedido',
      'Café Express — Menú',
      'Café Express — Resumen',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titulos[_selectedIndex]),
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        selectedItemColor: const Color(0xFFFF6D00),
        unselectedItemColor: Colors.grey,
        backgroundColor: const Color(0xFF1A1A1A),
        onTap: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.point_of_sale),
            label: 'Pedido',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.coffee),
            label: 'Menú',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart),
            label: 'Resumen',
          ),
        ],
      ),
    );
  }
}