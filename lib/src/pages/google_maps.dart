import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:intl/intl.dart';

class MapaClientes extends StatefulWidget {
  final List<dynamic> planificacionesOrdenadas;

  MapaClientes({required this.planificacionesOrdenadas});

  @override
  _MapaClientesState createState() => _MapaClientesState();
}

class _MapaClientesState extends State<MapaClientes> {
  late GoogleMapController mapController;
  late LatLng _centroMapa; // Ubicación inicial del mapa
  Set<Marker> _marcadores = {}; // Conjunto de marcadores
  late List<dynamic> ubicaciones;
  late List<LatLng> rutaCoordenadas;

  NumberFormat formatter = NumberFormat.currency(
    decimalDigits: 2,
    symbol: '\$ ', // Símbolo de la moneda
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
    final primerCliente = ubicaciones[0];
    _centroMapa = LatLng(double.parse(primerCliente['Latitud']), double.parse(primerCliente['Longitud']));
    _agregarMarcadores(); // Agregar marcadores al iniciar
  }

  // Método para agregar marcadores
  void _agregarMarcadores() {
    
      
    for (var i = 0; i < ubicaciones.length; i++) {
      final planificacion = ubicaciones[i];
      final latitud = double.parse(planificacion['Latitud']);
      final longitud = double.parse(planificacion['Longitud']);
      final nombre = planificacion['Nombre'] as String; // Obtener nombre
      //final latitud = planificacion['Latitud'] as double; // Obtener latitud
      //final longitud = planificacion['Longitud'] as double; // Obtener longitud
      double ventaTorescaPedido = (double.tryParse(planificacion['VentaTorescaPedido']) ?? 0.0);
      double ventaGrupoPedido = (double.tryParse(planificacion['VentaGrupoPedido']) ?? 0.0);
      //final fechaPlanificacion = DateTime.parse(planificacion['FechaPlanificacion']);
      // Formatea la hora en el formato hh:mm AM/PM
      //String horaFormateada = DateFormat('hh:mm a').format(fechaPlanificacion);
      double ventaTotal = ventaTorescaPedido + ventaGrupoPedido;

      // Determinar el color según la venta
      BitmapDescriptor markerColor;
      if (ventaTotal == 0) {
        markerColor = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueRed); // Rojo: Ventas bajas
      } else {
        markerColor = BitmapDescriptor.defaultMarkerWithHue(BitmapDescriptor.hueGreen); // Verde: Ventas altas
      }
      final marker = Marker(
        markerId: MarkerId('cliente_$i'),
        position: LatLng(latitud, longitud),
        infoWindow: InfoWindow(
          title: '${i + 1} - $nombre', // Nombre del cliente
          snippet: '${planificacion['HoraUbicacion']} Venta: ${formatter.format((ventaTorescaPedido+ventaGrupoPedido))}',
        ),
        icon: markerColor, // Marcador predeterminado
      );
      _marcadores.add(marker);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xCCE30613), // Cambia el color de la AppBar
        title: Text('Mapa de Clientes'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(15),
          ),
        ),
      ),
      body: GoogleMap(
        //mapType: MapType.hybrid,
        onMapCreated: (GoogleMapController controller) {
          mapController = controller;
        },
        initialCameraPosition: CameraPosition(
          target: _centroMapa, // Centrar el mapa en la ubicación del primer cliente
          zoom: 14, // Nivel de zoom inicial
        ),
        markers: _marcadores,
        polylines: {
          Polyline(
            polylineId: PolylineId('ruta'),
            points: rutaCoordenadas,
            color: Colors.blue,
            width: 5,
          ),
        },
      ),
    );
  }
}