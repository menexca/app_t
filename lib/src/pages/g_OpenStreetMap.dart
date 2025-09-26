import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:intl/intl.dart';

class MapaClientesOPS extends StatefulWidget {
  final List<dynamic> planificacionesOrdenadas;

  MapaClientesOPS({required this.planificacionesOrdenadas});

  @override
  _MapaClientesState createState() => _MapaClientesState();
}

class _MapaClientesState extends State<MapaClientesOPS> {
  late LatLng _centroMapa; // Ubicación inicial del mapa
  late List<dynamic> ubicaciones;
  late List<LatLng> rutaCoordenadas;
  late List<Marker> _marcadores;

  NumberFormat formatter = NumberFormat.currency(
    decimalDigits: 2,
    symbol: '\$ ',
  );

  @override
  void initState() {
    super.initState();
    ubicaciones = widget.planificacionesOrdenadas
        .where((plan) => plan['Latitud'] != null && plan['Longitud'] != null)
        .toList();

    ubicaciones.sort((a, b) => DateTime.parse(a['FechaUbicacion'])
        .compareTo(DateTime.parse(b['FechaUbicacion'])));

    rutaCoordenadas = ubicaciones.map<LatLng>((ubicacion) {
      return LatLng(
        double.parse(ubicacion['Latitud']),
        double.parse(ubicacion['Longitud']),
      );
    }).toList();

    // Centrar el mapa en la ubicación del primer cliente
    final primerCliente = ubicaciones.first;
    _centroMapa = LatLng(
        double.parse(primerCliente['Latitud']),
        double.parse(primerCliente['Longitud']));

    _marcadores = _agregarMarcadores(); // Generar los marcadores
  }

  /*
  // Método para generar marcadores
  List<Marker> _agregarMarcadores() {
    return ubicaciones.asMap().entries.map((entry) {
      final int index = entry.key;
      final planificacion = entry.value;
      final double latitud = double.parse(planificacion['Latitud']);
      final double longitud = double.parse(planificacion['Longitud']);
      final String nombre = planificacion['Nombre'];
      final double ventaTorescaPedido =
          double.tryParse(planificacion['VentaTorescaPedido']) ?? 0.0;
      final double ventaGrupoPedido =
          double.tryParse(planificacion['VentaGrupoPedido']) ?? 0.0;

      return Marker(
        point: LatLng(latitud, longitud), // Usar 'point:' en lugar de 'position:'
        width: 40.0,
        height: 40.0,
        builder: (ctx) => GestureDetector(
          onTap: () => _mostrarInfo(context, nombre, '${index + 1} - $nombre\n${planificacion['HoraUbicacion']}\nVenta: ${formatter.format(ventaTorescaPedido + ventaGrupoPedido)}'),
          child: Tooltip(
            message:
                '${index + 1} - $nombre\n${planificacion['HoraUbicacion']}\nVenta: ${formatter.format(ventaTorescaPedido + ventaGrupoPedido)}',
            child: Icon(Icons.location_pin, color: Colors.red, size: 40),
          ),
        ),
      );
    }).toList();
  }
  */
  List<Marker> _agregarMarcadores() {
    return ubicaciones.asMap().entries.map((entry) {
      final int index = entry.key;
      final planificacion = entry.value;
      final double latitud = double.parse(planificacion['Latitud']);
      final double longitud = double.parse(planificacion['Longitud']);
      final String nombre = planificacion['Nombre'];
      final double ventaTorescaPedido =
          double.tryParse(planificacion['VentaTorescaPedido']) ?? 0.0;
      final double ventaGrupoPedido =
          double.tryParse(planificacion['VentaGrupoPedido']) ?? 0.0;
      final double ventaTotal = ventaTorescaPedido + ventaGrupoPedido;

      /*
      // Función para determinar el color del marcador según la venta total
      Color _getMarkerColor(double venta) {
        if (venta > 1000) return Colors.green;
        if (venta > 500) return Colors.orange;
        return Colors.red;
      }
      */

      return Marker(
        point: LatLng(latitud, longitud),
        width: 50.0,
        height: 50.0,
        builder: (ctx) => Tooltip(
          message:
              '${index + 1} - $nombre\nHora: ${planificacion['HoraUbicacion']}\nVenta: ${formatter.format(ventaTotal)}',
          child: GestureDetector(
            onTap: () => _mostrarInfo(ctx, nombre, '${index + 1}', 
                'Hora: ${planificacion['HoraUbicacion']}\nVenta: ${formatter.format(ventaTotal)}'),
            child: Column(
              children: [
                Icon(
                  Icons.location_pin,
                  color: _getMarkerColor(ventaTotal),
                  size: 40,
                ),
                Text(
                  '${index + 1}', // Número del cliente
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
        ),
      );
    }).toList();
  }


  void _mostrarInfo(BuildContext context, String nombre, String inde, String planificacion) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('$inde - $nombre'),
          content: Text(
              '${planificacion}'
          ),
          actions: [
            TextButton(
              child: Text("Cerrar"),
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        );
      },
    );
  }

  
  // Función para determinar el color del marcador según la venta total
  Color _getMarkerColor(double ventaTotal) {
    if (ventaTotal > 0) return Colors.green;
    //if (ventaTotal > 500) return Colors.orange;
    return Colors.red;
  }
  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xCCE30613),
        title: Text('Mapa de Clientes'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(15),
          ),
        ),
      ),
      body: FlutterMap(
        options: MapOptions(
          center: _centroMapa,
          zoom: 14.0,
        ),
        children: [
          TileLayer(
            urlTemplate:
                "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
            subdomains: ['a', 'b', 'c'],
          ),
          PolylineLayer(
            polylines: [
              Polyline(
                points: rutaCoordenadas,
                color: Colors.blue,
                strokeWidth: 5,
              ),
            ],
          ),
          MarkerLayer(markers: _marcadores),
        ],
      ),
    );
  }
}


