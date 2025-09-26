import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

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

  @override
  void initState() {
    super.initState();
    ubicaciones = widget.planificacionesOrdenadas
      .where((plan) => plan['Latitud'] != null && plan['Longitud'] != null)
      .toList();
    // Centrar el mapa en la ubicación del primer cliente
    final primerCliente = ubicaciones[0];
    _centroMapa = LatLng(primerCliente['Latitud'] as double, primerCliente['Longitud'] as double);
    _agregarMarcadores(); // Agregar marcadores al iniciar
  }

  // Método para agregar marcadores
  void _agregarMarcadores() {
    
      
    for (var i = 0; i < ubicaciones.length; i++) {
      final planificacion = ubicaciones[i];
      final latitud = planificacion['Latitud'] as double; // Obtener latitud
      final longitud = planificacion['Longitud'] as double; // Obtener longitud
      final nombre = planificacion['Nombre'] as String; // Obtener nombre

      final marker = Marker(
        markerId: MarkerId('cliente_$i'),
        position: LatLng(latitud, longitud),
        infoWindow: InfoWindow(
          title: nombre, // Nombre del cliente
          snippet: 'Ubicación del cliente',
        ),
        icon: BitmapDescriptor.defaultMarker, // Marcador predeterminado
      );
      _marcadores.add(marker);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Mapa de Clientes'),
      ),
      body: GoogleMap(
        onMapCreated: (GoogleMapController controller) {
          mapController = controller;
        },
        initialCameraPosition: CameraPosition(
          target: _centroMapa, // Centrar el mapa en la ubicación del primer cliente
          zoom: 12, // Nivel de zoom inicial
        ),
        markers: _marcadores,
      ),
    );
  }
}