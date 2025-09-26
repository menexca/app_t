import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:convert'; // Para decodificar JSON
import 'package:http/http.dart' as http; // Para realizar solicitudes HTTP
import 'class/usuario.dart';
import 'class/cliente.dart';
import '../pages/clientes_page_pedido.dart';
import 'drawer_widget.dart';
import '../pages/planificacion_supervisores_nuevo_page.dart';
import '../pages/planificacion_supervisores_resultados.dart';
import 'package:intl/intl.dart';
import 'package:geolocator/geolocator.dart';
import '../pages/google_maps.dart';
import '../pages/g_OpenStreetMap.dart';
import 'package:flutter/foundation.dart'; // Importar para usar kIsWeb


class PlanificacionSupervisorPage extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    final selectedUsuario = ModalRoute.of(context)?.settings.arguments as Usuario;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xCCE30613), // Cambia el color de la AppBar
        title: Text('Planificaciones Supervisores'),
        centerTitle: true,
        //elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(15),
          ),
        ),
      ),
      drawer: DrawerWidget(selectedUsuario: selectedUsuario),
      body: PlanificacionSupervisorList(selectedUsuario: selectedUsuario),
    );
  }
}

class PlanificacionSupervisorList extends StatefulWidget {
  final Usuario selectedUsuario;

  PlanificacionSupervisorList({required this.selectedUsuario});  

  @override
  _PlanificacionSupervisorPageSList createState() => _PlanificacionSupervisorPageSList();
}

class _PlanificacionSupervisorPageSList extends State<PlanificacionSupervisorList> {
  DateTime _focusedDay = DateTime.now();
  DateTime? _selectedDay;
  Map<DateTime, List<Map<String, dynamic>>> _planificaciones = {};
  CalendarFormat _calendarFormat = CalendarFormat.week;
  List<Cliente> _clientes = [];

  final Map<int, String> mesesConMayusculas = {
    1: 'Enero',
    2: 'Febrero',
    3: 'Marzo',
    4: 'Abril',
    5: 'Mayo',
    6: 'Junio',
    7: 'Julio',
    8: 'Agosto',
    9: 'Septiembre',
    10: 'Octubre',
    11: 'Noviembre',
    12: 'Diciembre',
  };

  // Mapa para controlar los paneles expandidos
  Map<String, bool> _expandedPanels = {};

  NumberFormat formatter = NumberFormat.currency(
    decimalDigits: 2,
    symbol: '\$ ', // Símbolo de la moneda
  );

  @override
  void initState() {
    super.initState();
    // Cargar los datos del mes inicial
    _fetchPlanificaciones(DateTime.now());
  }

  /// Método para obtener datos de la API
  Future<void> _fetchPlanificaciones(DateTime fecha, {bool forzarActualizacion = false}) async {
    if (!forzarActualizacion && _planificaciones[fecha] != null) {
      // Ya tenemos los datos para esta fecha y no forzamos la actualización
      return;
    }

    // Si forzamos la actualización, eliminamos la fecha del mapa
    if (forzarActualizacion) {
      setState(() {
        _planificaciones.remove(fecha);
      });
    }

    final String formattedDate = '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}';


    String endpoint = 'https://nodejs-mysql-railway-t-production.up.railway.app/clientes-planificaciones?fecha=$formattedDate';

    final codigoVendedor = widget.selectedUsuario.codigoVendedor;

    if (widget.selectedUsuario.rol=='Vendedor') {
      endpoint = 'https://nodejs-mysql-railway-t-production.up.railway.app/clientes-planificacionesVendedor/$codigoVendedor?fecha=$formattedDate';
      
    } else {
      if (widget.selectedUsuario.rol=='Supervisor') {
        endpoint = 'https://nodejs-mysql-railway-t-production.up.railway.app/clientes-planificacionesSupervisor/$codigoVendedor?fecha=$formattedDate?codigoVendedor=$codigoVendedor';
      } else {
        endpoint = 'https://nodejs-mysql-railway-t-production.up.railway.app/clientes-planificaciones?fecha=$formattedDate';
      }
    }

    try {
      final response = await http.get(Uri.parse(endpoint));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List<dynamic>;

        setState(() {
          // Agrupa las planificaciones por día
          final Map<DateTime, List<Map<String, dynamic>>> nuevasPlanificaciones = {};
          for (var plan in data) {
            final fechaPlan = DateTime.parse(plan['FechaPlanificacion']);
            if (!nuevasPlanificaciones.containsKey(fechaPlan)) {
              nuevasPlanificaciones[fechaPlan] = [];
            }
            nuevasPlanificaciones[fechaPlan]!.add(plan);
          }

          // Actualiza el mapa local de planificaciones
          _planificaciones.addAll(nuevasPlanificaciones);
        });
      } else {
        print('Error al obtener planificaciones: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  bool existePlanificacion(DateTime fecha, String codigoCliente) {
    // Verificar si la clave para la fecha existe en el mapa
    if (!_planificaciones.containsKey(fecha)) {
      return false; // No hay planificaciones para esta fecha
    }

    // Iterar sobre las planificaciones para la fecha dada
    for (var plan in _planificaciones[fecha]!) {
      if (plan['CodigoCliente'] == codigoCliente) {
        return true; // Existe una planificación con el códigoCliente
      }
    }

    return false; // No existe planificación con la fecha y el códigoCliente
  }


  Future<void> _seleccionarCliente() async {
    // Desenfoca el campo de texto al regresar
    FocusScope.of(context).unfocus();

    final Cliente clienteSeleccionado = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ClientesPage(codigoVendedor: widget.selectedUsuario.codigoVendedor)),
    );

    if (clienteSeleccionado != null) {
      // Verifica si el cliente ya se planificó ese día
      bool clienteYaEnLista = existePlanificacion(_selectedDay ?? DateTime.now(), clienteSeleccionado.codigoCliente);

      if (clienteYaEnLista) {
        // Muestra un aviso de que el cliente ya está en la lista
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Aviso'),
              content: Text('"${clienteSeleccionado.nombre}" ya está en la lista'),
              actions: [
                TextButton(
                  child: Text('OK', style: TextStyle(color: Colors.red)),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      } else {
        // Navega a la página de cliente seleccionado
        final String mensajeCreacion = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ClienteSeleccionadoPage(
              codigoCliente: clienteSeleccionado.codigoCliente,
              codigoVendedor: widget.selectedUsuario.codigoVendedor,
              fechaPlanificacion: _selectedDay ?? DateTime.now(),
              nombreVendedor: widget.selectedUsuario.nombreCompleto,
            ),
          ),
        );

        // Actualizar las planificaciones tras crear una nueva (forzando la actualización)
        await _fetchPlanificaciones(_selectedDay ?? DateTime.now(), forzarActualizacion: true);

        // Muestra un diálogo con el mensaje de creación
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(mensajeCreacion),
              actions: [
                TextButton(
                  child: Text('OK', style: TextStyle(color: Colors.red)),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );

        // Actualiza la UI para reflejar los nuevos datos
        setState(() {});
      }
    }
  }

  // Función para formatear solo la hora y minutos
  String _formatHoraMinutos(String fecha) {
    DateTime dateTime = DateTime.parse(fecha);
    return DateFormat('HH:mm').format(dateTime);
  }

  // Función para formatear día, hora y minutos
  String _formatDiaHoraMinutos(String fecha) {
    DateTime dateTime = DateTime.parse(fecha);
    return DateFormat('EEEE HH:mm', 'es').format(dateTime); // 'es' para español
  }

  // Función para formatear día, hora y minutos
  String _formatDia(String fecha) {
    DateTime dateTime = DateTime.parse(fecha);
    return DateFormat('EEEE DD/MM', 'es').format(dateTime); // 'es' para español
  }

  void _seleccionarFecha() {
    print("Seleccionando fecha...");
  }

  void _mostrarUbicacion() {
    print("Mostrando ubicación...");
  }

  void _agregarObservacion() {
    print("Agregando observación...");
  }

  Future<void> actualizarFechaPlanificacion({
    required String fechaPlanificacion,
    required String vendedor,
    required String codigoCliente,
    required String fechaPlanificacionAnterior,
  }) async {
    final url = Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/clientes-planificaciones/CambiarFecha');
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode({
      'fechaPlanificacion': fechaPlanificacion,
      'vendedor': vendedor,
      'codigoCliente': codigoCliente,
      'fechaPlanificacionAnterior': fechaPlanificacionAnterior,
    });
    
    try {
      final response = await http.put(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        print('Fecha actualizada correctamente');

        // Actualizar las planificaciones tras crear una nueva (forzando la actualización)
        await _fetchPlanificaciones(_selectedDay ?? DateTime.now(), forzarActualizacion: true);
        
      } else {
        print('Error al actualizar la fecha: ${response.statusCode}');
        print('Respuesta: ${response.body}');
      }
    } catch (e) {
      print('Excepción al realizar la solicitud: $e');
    }
  }

  Future<DateTime?> _mostrarDialogoFecha(BuildContext context, {DateTime? fechaInicial}) async {
    DateTime? nuevaFecha;

    // Usar la fecha inicial proporcionada o DateTime.now() si no se proporciona
    final fechaInicialSeleccionada = fechaInicial ?? DateTime.now();

    // Mostrar el selector de fecha
    final DateTime? fechaSeleccionada = await showDatePicker(
      context: context,
      initialDate: fechaInicialSeleccionada, // Fecha inicial (puede ser personalizada)
      firstDate: DateTime(2000), // Fecha mínima seleccionable
      lastDate: DateTime(2100), // Fecha máxima seleccionable
    );

    if (fechaSeleccionada != null) {
      nuevaFecha = fechaSeleccionada;
    }

    return nuevaFecha;
  }


  Future<void> enviarUbicacion({
    required double latitud,
    required double longitud,
    required String fechaUbicacion,
    required String vendedor,
    required String codigoCliente,
    required String fechaPlanificacion,
  }) async {
    final url = Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/clientes-planificaciones/EnviarUbicacion');
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode({
      'latitud': latitud,
      'longitud': longitud,
      'fechaUbicacion': fechaUbicacion,
      'vendedor': vendedor,
      'codigoCliente': codigoCliente,
      'fechaPlanificacion': fechaPlanificacion,
    });

    try {
      final response = await http.put(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        print('Ubicación enviada correctamente');
        // Actualizar las planificaciones tras crear una nueva (forzando la actualización)
        await _fetchPlanificaciones(_selectedDay ?? DateTime.now(), forzarActualizacion: true);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Ubicación enviada correctamente')),
        );
      } else {
        print('Error al enviar la ubicación: ${response.statusCode}');
        print('Respuesta: ${response.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al enviar la ubicación: ${response.body}')),
        );
      }
    } catch (e) {
      print('Excepción al realizar la solicitud: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<Position?> obtenerUbicacion() async {
    bool servicioHabilitado = await Geolocator.isLocationServiceEnabled();
    if (!servicioHabilitado) {
      print('El servicio de ubicación está deshabilitado');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('El servicio de ubicación está deshabilitado')),
      );
      return null;
    }

    LocationPermission permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
      if (permiso == LocationPermission.denied) {
        print('Permiso de ubicación denegado');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Permiso de ubicación denegado')),
        );
        return null;
      }
    }

    if (permiso == LocationPermission.deniedForever) {
      print('Permiso de ubicación denegado permanentemente');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Permiso de ubicación denegado permanentemente')),
      );
      return null;
    }

    return await Geolocator.getCurrentPosition();
  }

  String formatearFecha(DateTime fecha) {
    final DateFormat formatter = DateFormat('yyyy-MM-dd HH:mm:ss');
    return formatter.format(fecha);
  }


  Future<void> enviarObservacion({
    required String observacion,
    required String vendedor,
    required String codigoCliente,
    required String fechaPlanificacion,
  }) async {
    final url = Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/clientes-planificaciones/EnviarComentario');
    final headers = {'Content-Type': 'application/json'};
    final body = jsonEncode({
      'observacion': observacion,
      'vendedor': vendedor,
      'codigoCliente': codigoCliente,
      'fechaPlanificacion': fechaPlanificacion,
    });

    try {
      final response = await http.put(url, headers: headers, body: body);

      if (response.statusCode == 200) {
        // Actualizar las planificaciones tras crear una nueva (forzando la actualización)
        await _fetchPlanificaciones(_selectedDay ?? DateTime.now(), forzarActualizacion: true);

        print('Observación enviada correctamente');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Observación enviada correctamente')),
        );
      } else {
        print('Error al enviar la observación: ${response.statusCode}');
        print('Respuesta: ${response.body}');
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error al enviar la observación: ${response.body}')),
        );
      }
    } catch (e) {
      print('Excepción al realizar la solicitud: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  Future<String?> _mostrarDialogoObservacion(BuildContext context) async {
    String? observacion;

    await showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Ingresar observación'),
          content: TextField(
            decoration: InputDecoration(hintText: 'Escribe tu observación aquí'),
            onChanged: (value) {
              observacion = value;
            },
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                if (observacion != null && observacion!.isNotEmpty) {
                  Navigator.pop(context);
                }
              },
              child: Text('Enviar'),
            ),
          ],
        );
      },
    );
    /*
    // Condición para agregar el nombre del gerente
    if (widget.selectedUsuario.rol == 'Gerente' && observacion != null) {
      observacion = '${widget.selectedUsuario.nombreCompleto}: $observacion';
    }
    */
    observacion = '${widget.selectedUsuario.nombreCompleto}: $observacion';

    return observacion;
  }
  

  @override
  Widget build(BuildContext context) {
    final groupedPlanificaciones = <String, List<Map<String, dynamic>>>{};

    // Verificar si _selectedDay y planificaciones no son nulos
    if (_selectedDay != null && _planificaciones[_selectedDay!] != null) {
      for (var plan in _planificaciones[_selectedDay!]!) {
        final vendedor = plan['NombreVendedor'];
        if (!groupedPlanificaciones.containsKey(vendedor)) {
          groupedPlanificaciones[vendedor] = [];
        }
        groupedPlanificaciones[vendedor]!.add(plan);
      }
    }

    return Scaffold(
      body: Column(
        children: [
          TableCalendar(
            locale: 'es_ES',
            firstDay: DateTime(2025),
            lastDay: DateTime(2040),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
              //_fetchPlanificaciones(selectedDay);
            },
            onPageChanged: (focusedDay) {
              setState(() {
                _focusedDay = focusedDay;
              });
              // Cargar planificaciones del mes actual
              _fetchPlanificaciones(focusedDay);
            },
            eventLoader: (day) => _planificaciones[day] ?? [],
            calendarFormat: _calendarFormat,
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
            },
            availableCalendarFormats: const {
              CalendarFormat.week: 'Semana',
              CalendarFormat.month: 'Mes',
            },
            calendarStyle: CalendarStyle(
              markerDecoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
            ),
            headerStyle: HeaderStyle(
              titleTextFormatter: (date, locale) =>
                  '${mesesConMayusculas[date.month]} ${date.year}',
              formatButtonVisible: true,
              titleCentered: true,
              titleTextStyle:
                  TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _selectedDay != null &&
                    (_planificaciones[_selectedDay!] ?? []).isNotEmpty
                ? ListView(
                    padding: EdgeInsets.only(bottom: 62), // Espacio al final
                    children: groupedPlanificaciones.entries.map((entry) {
                      final vendedor = entry.key;
                      final planificaciones = entry.value;

                      // Ordenar las planificaciones antes de mostrarlas
                      final planificacionesOrdenadas = List.from(planificaciones)
                      ..sort((a, b) {
                        // Calcular venta total para cada cliente
                        double ventaTotalA = (double.tryParse(a['VentaTorescaPedido']) ?? 0.0) +
                            (double.tryParse(a['VentaGrupoPedido']) ?? 0.0);
                        double ventaTotalB = (double.tryParse(b['VentaTorescaPedido']) ?? 0.0) +
                            (double.tryParse(b['VentaGrupoPedido']) ?? 0.0);

                        // Obtener cobranza para cada cliente
                        int cobranzaA = a['Cobranza'] ?? 0;
                        int cobranzaB = b['Cobranza'] ?? 0;

                        // Verificar si el cliente tiene venta y cobranza
                        bool tieneVentaYCobranzaA = ventaTotalA > 0 && cobranzaA > 0;
                        bool tieneVentaYCobranzaB = ventaTotalB > 0 && cobranzaB > 0;

                        // Prioridad 1: Clientes con venta y cobranza
                        if (tieneVentaYCobranzaA != tieneVentaYCobranzaB) {
                          return tieneVentaYCobranzaB ? 1 : -1;
                        }

                        // Prioridad 2: Clientes que más vendieron
                        if (ventaTotalA != ventaTotalB) {
                          return ventaTotalB.compareTo(ventaTotalA);
                        }

                        // Prioridad 3: Clientes que más cobraron
                        if (cobranzaA != cobranzaB) {
                          return cobranzaB.compareTo(cobranzaA);
                        }

                        // Prioridad 4: Ordenar por nombre del cliente
                        return (a['Nombre'] ?? '').compareTo(b['Nombre'] ?? '');
                      });

                      int countVentas = planificacionesOrdenadas.where((planificacion) {
                        double ventaToresca = double.tryParse(planificacion['VentaTorescaPedido']) ?? 0.0;
                        double ventaGrupo = double.tryParse(planificacion['VentaGrupoPedido']) ?? 0.0;
                        return (ventaToresca + ventaGrupo) > 0.0; // La condición que deseas
                      }).length;

                      int countCobranza = planificacionesOrdenadas.where((planificacion) {
                        int cobranza = planificacion['Cobranza'] ?? 0;
                        return (cobranza) > 0; // La condición que deseas
                      }).length;

                      double sumaToresca = 0.0;
                      double sumaGrupo = 0.0;

                      double sumaDescuento = 0.0;
                      int totalDescuentos = 0;
                      double sumaDiasCredito = 0.0;
                      int totalDiasCredito = 0;

                      int totalClientes = 0;

                      int visitados = 0;

                      for (var planificacion in planificacionesOrdenadas) {
                        // Intentamos convertir 'DescuentoPedido' a double o usamos 0.0 si es null o no válido
                        double ventaTorescaPedido = (double.tryParse(planificacion['VentaTorescaPedido']) ?? 0.0);
                        double ventaGrupoPedido = (double.tryParse(planificacion['VentaGrupoPedido']) ?? 0.0);
                        double descuento = (double.tryParse(planificacion['DescuentoPedido']) ?? 0.0);
                        int diascredito = (int.tryParse(planificacion['DiasCreditoPedido']) ?? 0);

                        if (descuento > 0) { // Contamos solo los descuentos válidos
                          sumaDescuento += descuento;
                          totalDescuentos++;
                        }

                        if (diascredito > 0) { // Contamos solo los descuentos válidos
                          sumaDiasCredito += diascredito;
                          totalDiasCredito++;
                        }

                        sumaToresca += ventaTorescaPedido;
                        sumaGrupo += ventaGrupoPedido;

                        int cobranza = planificacion['Cobranza'] ?? 0;

                        if (((planificacion['TieneUbicacion'] ?? 'NO')) == 'SI') {
                          visitados++;
                        }

                        if (ventaTorescaPedido > 0 || ventaGrupoPedido > 0 || cobranza > 0 || ((planificacion['TieneUbicacion'] ?? 'NO')) == 'SI') { // Contamos solo los descuentos válidos
                          totalClientes++;
                        }

                      }

                      // Calculamos el promedio
                      double promedioDescuento = totalDescuentos > 0 ? sumaDescuento / totalDescuentos : 0.0;
                      double promedioDiasCredito = totalDiasCredito > 0 ? sumaDiasCredito / totalDiasCredito : 0.0;

                      

                      

                      _expandedPanels.putIfAbsent(vendedor, () => false);
                      
                      return Card(
                        margin: const EdgeInsets.only (top: 2, bottom: 2, left: 4, right: 4),
                        child: Theme(
                          data: Theme.of(context).copyWith(
                            //dividerColor: Colors.transparent, // Opcional: Ocultar la línea divisoria
                            expansionTileTheme: const ExpansionTileThemeData(
                              iconColor: Colors.black, // Cambiar el color del icono (opcional)
                              collapsedIconColor: Colors.grey, // Cambiar color cuando está colapsado (opcional)
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.only (left: 0, top: 3, bottom: 3), //EdgeInsets.all(4),
                            child: ExpansionPanelList(
                              elevation: 0,
                              expandedHeaderPadding: EdgeInsets.only (bottom: 8,),
                              expansionCallback: (index, isExpanded) {
                                setState(() {
                                  _expandedPanels[vendedor] = !isExpanded;
                                });
                              },
                              children: [
                                ExpansionPanel(
                                  isExpanded: _expandedPanels[vendedor]!,
                                  //canTapOnHeader: true, // Permite que el encabezado sea interactivo
                                  headerBuilder: (context, isExpanded) {
                                    return Transform.translate(
                                      offset: Offset(10, 0), // Ajusta este valor si es necesario
                                        child: Container(
                                        //padding: EdgeInsets.all(8), // Espaciado interno
                                        decoration: BoxDecoration(
                                          color: Colors.grey[300], // Color de fondo del encabezado
                                          borderRadius: BorderRadius.only(
                                            topLeft: Radius.circular(15), 
                                            topRight: Radius.circular(45),
                                            bottomLeft: Radius.circular(15), 
                                            bottomRight: Radius.circular(45),
                                          ), // Bordes redondeados opcionales
                                        ),
                                        child:ListTile(
                                          title: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              Text(
                                                '${vendedor}',
                                                style: TextStyle(
                                                  fontSize: 18, // Tamaño de fuente deseado
                                                  fontWeight: FontWeight.bold,
                                                ),
                                                textAlign: TextAlign.left,
                                              ),

                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.end,
                                                children:[
                                                  Container(
                                                    width: 35,
                                                    child: TextButton(
                                                      onPressed: () {
                                                        if (visitados == 0) {
                                                          showDialog(
                                                            context: context,
                                                            builder: (BuildContext context) {
                                                              return AlertDialog(
                                                                title: Text("Sin datos"),
                                                                content: Text("No hay datos para mostrar en el mapa."),
                                                                actions: [
                                                                  TextButton(
                                                                    onPressed: () {
                                                                      Navigator.of(context).pop();
                                                                    },
                                                                    child: Text("Aceptar"),
                                                                  ),
                                                                ],
                                                              );
                                                            },
                                                          );
                                                        } else {
                                                          Navigator.push(
                                                            context,
                                                            MaterialPageRoute(
                                                              builder: (context) => kIsWeb
                                                                  ? MapaClientesOPS(planificacionesOrdenadas: planificacionesOrdenadas) // Si es Web
                                                                  : MapaClientes(planificacionesOrdenadas: planificacionesOrdenadas), // Si es Android
                                                            ),
                                                          );
                                                        }
                                                      },
                                                      child: Icon(Icons.map),
                                                    ),
                                                  ),
                                                  /*
                                                  SizedBox(
                                                    width: 15,
                                                  ),
                                                  */
                                                  Container(
                                                    width: 110,
                                                    child: TextButton(
                                                      onPressed: () {
                                                        Navigator.push(
                                                          context, 
                                                          MaterialPageRoute(
                                                            builder: (context) => PlanificacionesResultado(
                                                              codigoVendedor: widget.selectedUsuario.codigoVendedor,
                                                              nombreVendedor: vendedor,
                                                              planificaciones: planificacionesOrdenadas,
                                                              
                                                          )),
                                                        );
                                                      },
                                                      child: Text(
                                                        'Ver resultados',
                                                        style: TextStyle(color: Colors.blue),
                                                        textAlign: TextAlign.right,
                                                      ),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ), 

                                          subtitle: Column(
                                            children:[
                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Expanded(
                                                    flex: 3,
                                                    child: 
                                                    Column(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          'Clientes:',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                          textAlign: TextAlign.left,
                                                        ),
                                                        SizedBox(height: 4),
                                                        Text(
                                                          '• Ventas:',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                          textAlign: TextAlign.left,
                                                        ),
                                                        //SizedBox(height: 1),
                                                        Text(
                                                          '• Cobranzas:',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                          textAlign: TextAlign.left,
                                                        ),
                                                        //SizedBox(height: 1),
                                                        Text(
                                                          '• Visitados:',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                          textAlign: TextAlign.left,
                                                        ),

                                                        Text(
                                                          '• Totales:',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                          textAlign: TextAlign.left,
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                    flex: 1,
                                                    child:
                                                    Column(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      crossAxisAlignment: CrossAxisAlignment.end,
                                                      children: [
                                                        Text(
                                                          '${planificaciones.length}',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                          ),
                                                        ),
                                                        SizedBox(height: 4),
                                                        Text(
                                                          '${countVentas}',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                          ),
                                                        ),
                                                        //SizedBox(height: 1),
                                                        Text(
                                                          '${countCobranza}',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                          ),
                                                        ),
                                                        //SizedBox(height: 1),
                                                        Text(
                                                          '${visitados}',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                          ),
                                                        ),

                                                        Text(
                                                          '${totalClientes}',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  SizedBox(
                                                    width: 4,
                                                  ),
                                                  Expanded(
                                                    flex: 1,
                                                    child:
                                                    Column(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                      children: [
                                                        Text(
                                                          '',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                          ),
                                                        ),
                                                        SizedBox(height: 4),
                                                        Icon(
                                                          Icons.arrow_forward, // Icono de flecha hacia adelante
                                                          size: 18,
                                                          color: Color.fromARGB(206, 0, 0, 0),
                                                        ),
                                                        SizedBox(height: 1),
                                                        Icon(
                                                          Icons.arrow_forward, // Icono de flecha hacia adelante
                                                          size: 18,
                                                          color: Color.fromARGB(206, 0, 0, 0),
                                                        ),
                                                        SizedBox(height: 1),
                                                        Icon(
                                                          Icons.arrow_forward, // Icono de flecha hacia adelante
                                                          size: 18,
                                                          color: Color.fromARGB(206, 0, 0, 0),
                                                        ),
                                                        Text(
                                                          '',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                    flex: 1,
                                                    child:
                                                    Row(
                                                      children: [
                                                        Container(
                                                          //color: Colors.amber,
                                                          //width: 60,
                                                          child: 
                                                          Column(
                                                            mainAxisAlignment: MainAxisAlignment.start,
                                                            crossAxisAlignment: CrossAxisAlignment.center,
                                                            children: [
                                                              Text(
                                                                '',
                                                                style: TextStyle(
                                                                  fontSize: 16,
                                                                ),
                                                              ),
                                                              SizedBox(height: 4),
                                                              Text(
                                                                '${(countVentas*100/planificaciones.length).toStringAsFixed(0)}%',
                                                                style: TextStyle(
                                                                  fontSize: 16,
                                                                ),
                                                                textAlign: TextAlign.right,
                                                              ),
                                                              //SizedBox(height: 2),
                                                              Text(
                                                                '${(countCobranza*100/planificaciones.length).toStringAsFixed(0)}%',
                                                                style: TextStyle(
                                                                  fontSize: 16,
                                                                ),
                                                                textAlign: TextAlign.right,
                                                              ),
                                                              Text(
                                                                '${(visitados*100/planificaciones.length).toStringAsFixed(0)}%',
                                                                style: TextStyle(
                                                                  fontSize: 16,
                                                                ),
                                                                textAlign: TextAlign.right,
                                                              ),
                                                              //SizedBox(height: 2),
                                                              Text(
                                                                //'${(order.atendidos*100/order.cantidadClientes).toStringAsFixed(0)}%',
                                                                '',
                                                                style: TextStyle(
                                                                  fontSize: 16,
                                                                ),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                  Expanded(
                                                    flex: 3,
                                                    child:
                                                    Column(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                      children: [
                                                        Text(
                                                          'Efectividad',
                                                          style: TextStyle(
                                                            fontSize: 18,
                                                            fontWeight: FontWeight.bold,
                                                            color: Colors.black87,
                                                          ),
                                                        ),
                                                        SizedBox(height: 12),
                                                        Text(
                                                          '${(totalClientes*100/planificaciones.length).toStringAsFixed(0)}%',
                                                          style: TextStyle(
                                                            fontSize: 25,
                                                          ),
                                                          textAlign: TextAlign.center,
                                                        ),
                                                        
                                                      ],
                                                    ),
                                                  ),

                                                  /*
                                                  Text(
                                                    '${planificaciones.length} clientes planificados',
                                                  ),
                                                  */
                                                  // Agregar botón para ver resultados
                                                  
                                                ],
                                              ),
                                              /*
                                              SizedBox(
                                                height: 5,
                                              ),
                                              */
                                              Divider(
                                                height: 6,
                                                color: Colors.grey,
                                              ),

                                              Row(
                                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                crossAxisAlignment: CrossAxisAlignment.center,
                                                children: [
                                                  Container(
                                                    
                                                    child:
                                                    Column(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Text(
                                                          'Venta Toresca:',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                          textAlign: TextAlign.left,
                                                        ),
                                                        SizedBox(height: 2),
                                                        Text(
                                                          'Venta Grupo:',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                          textAlign: TextAlign.left,
                                                        ),
                                                        Divider(
                                                          height: 2,
                                                          color: Colors.grey,
                                                        ),
                                                        Text(
                                                          'Total Venta:',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                          textAlign: TextAlign.left,
                                                        ),
                                                      ],
                                                    ),
                                                  ),

                                                  

                                                  Container(
                                                    child:
                                                    Column(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      crossAxisAlignment: CrossAxisAlignment.end,
                                                      children: [
                                                        Text(
                                                          '${formatter.format(sumaToresca)}',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            //fontWeight: FontWeight.bold,
                                                          ),
                                                          textAlign: TextAlign.right,
                                                        ),
                                                        SizedBox(height: 2),
                                                        Text(
                                                          '${formatter.format(sumaGrupo)}',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            //fontWeight: FontWeight.bold,
                                                          ),
                                                          textAlign: TextAlign.right,
                                                        ),
                                                        Divider(
                                                          height: 2,
                                                          color: Colors.grey,
                                                        ),
                                                        Text(
                                                          '${formatter.format((sumaToresca+sumaGrupo))}',
                                                          style: TextStyle(
                                                            fontSize: 16,
                                                            //fontWeight: FontWeight.bold,
                                                          ),
                                                          textAlign: TextAlign.right,
                                                        ),
                                                      ],
                                                    ),
                                                  ),

                                                  SizedBox(
                                                    width: 5,
                                                  ),

                                                  Container(
                                                    child:
                                                    Column(
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        Row(
                                                          mainAxisAlignment: MainAxisAlignment.end,
                                                          children: [
                                                            Text("Prom. \nDescuento: ", style: TextStyle(fontWeight: FontWeight.bold)),
                                                            SizedBox(
                                                              width: 2,
                                                            ),
                                                            Text("${promedioDescuento.toStringAsFixed(2)}", style: TextStyle(fontSize: 16)),
                                                          ],
                                                        ),
                                                        SizedBox(
                                                          height: 4,
                                                        ),
                                                        Row(
                                                          mainAxisAlignment: MainAxisAlignment.end,
                                                          children: [
                                                            Text("Prom. \nDías Crédito: ", style: TextStyle(fontWeight: FontWeight.bold)),
                                                            SizedBox(
                                                              width: 2,
                                                            ),
                                                            Text("${promedioDiasCredito.toStringAsFixed(0)}", style: TextStyle(fontSize: 16)),
                                                          ],
                                                        ),
                                                      ],
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              SizedBox(
                                                height: 6,
                                              ),
                                            ]
                                          ),
                                        ),
                                      ),
                                    );
                                  },
                                  body:  Column(
                                    children: [
                                      ListView.builder(
                                        shrinkWrap: true,
                                        physics: NeverScrollableScrollPhysics(),
                                        itemCount: planificacionesOrdenadas.length,
                                        itemBuilder: (context, index) {
                                          final planificacion = planificacionesOrdenadas[index];
                                          final fechaPlanificacion =
                                              DateTime.parse(planificacion['FechaPlanificacion']);
                                          final horaPlanificacion =
                                              '${fechaPlanificacion.hour % 12 == 0 ? 12 : fechaPlanificacion.hour % 12}:${fechaPlanificacion.minute.toString().padLeft(2, '0')} ${fechaPlanificacion.hour >= 12 ? 'PM' : 'AM'}';

                                          List<dynamic> listaPlanificacionUnica = [planificacion];


                                          // Convertir los valores a números
                                          final pagoBolivares = double.tryParse(planificacion['PagoBolivares'].toString()) ?? 0.0;
                                          final pagoDolares = double.tryParse(planificacion['PagoDolares'].toString()) ?? 0.0;

                                          // Cálculo del total
                                          final totalPagos = pagoBolivares + pagoDolares;

                                          // Cálculo del porcentaje de bolívares
                                          final porcentajeBolivares = totalPagos > 0
                                              ? (pagoBolivares / totalPagos) * 100
                                              : 0.0; // Evita división por cero

                                          // Cálculo del porcentaje de bolívares
                                          final porcentajeDolares = totalPagos > 0
                                              ? (pagoDolares / totalPagos) * 100
                                              : 0.0; // Evita división por cero

                                          return Card(
                                            color: Colors.blue[50],
                                            margin:
                                                const EdgeInsets.only (left: 14, right: 13, top: 5, bottom: 5),
                                            elevation: 3,
                                            shape: RoundedRectangleBorder(
                                                borderRadius: BorderRadius.circular(10)),
                                            child: Padding(
                                              padding: const EdgeInsets.all(15),
                                              child: Column(
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  // Hora de la planificación
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                    children: [
                                                      Expanded(
                                                        child: Text(
                                                          planificacion['Nombre'],
                                                          style: const TextStyle(
                                                            fontSize: 18,
                                                            fontWeight: FontWeight.bold,
                                                            color: Colors.black87,
                                                          ),
                                                        ),
                                                      ),
                                                      Transform.translate(
                                                        offset: Offset(0, -1), // Ajusta este valor si es necesario
                                                        child: PopupMenuButton<String>(
                                                          onSelected: (String result) async {
                                                            switch (result) {
                                                              case 'Fecha':
                                                                //final nuevaFecha = await _mostrarDialogoFecha(context);
                                                                final nuevaFecha = await _mostrarDialogoFecha(context, fechaInicial: DateTime.parse(planificacion['FechaPlanificacion']));
                                                                print(nuevaFecha);
                                                                if (nuevaFecha != null) {

                                                                  print(planificacion['FechaPlanificacion']);
                                                                  print('llamar api');
                                                                  // Llamar a la función para enviar los datos a la API
                                                                  await actualizarFechaPlanificacion(
                                                                    fechaPlanificacion: DateFormat('yyyy-MM-dd HH:mm:ss').format(nuevaFecha),
                                                                    vendedor: planificacion['Vendedor'], // Asegúrate de que este campo exista
                                                                    codigoCliente: planificacion['CodigoCliente'], // Asegúrate de que este campo exista
                                                                    fechaPlanificacionAnterior: DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.parse(planificacion['FechaPlanificacion'])),
                                                                  );
                                                                }
                                                                break;
                                                              case 'Ubicación':
                                                                final Position? ubicacion = await obtenerUbicacion();
                                                                if (ubicacion != null) {
                                                                  final fechaActual = DateTime.now().toIso8601String();
                                                                  await enviarUbicacion(
                                                                    latitud: ubicacion.latitude,
                                                                    longitud: ubicacion.longitude,
                                                                    fechaUbicacion: DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.parse(fechaActual)),
                                                                    vendedor: widget.selectedUsuario.codigoVendedor,
                                                                    codigoCliente: planificacion['CodigoCliente'], // Asegúrate de que este campo exista
                                                                    fechaPlanificacion: DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.parse(planificacion['FechaPlanificacion'])),
                                                                  );
                                                                }
                                                                break;
                                                              case 'Observación':
                                                                final String? observacion = await _mostrarDialogoObservacion(context);
                                                                if (observacion != null) {
                                                                  await enviarObservacion(
                                                                    observacion: observacion,
                                                                    vendedor: widget.selectedUsuario.codigoVendedor,
                                                                    codigoCliente: planificacion['CodigoCliente'], // Asegúrate de que este campo exista
                                                                    fechaPlanificacion: DateFormat('yyyy-MM-dd HH:mm:ss').format(DateTime.parse(planificacion['FechaPlanificacion'])),
                                                                  );
                                                                }
                                                                break;
                                                            }
                                                          },
                                                          itemBuilder: (BuildContext context) {
                                                            // Condición para mostrar las opciones
                                                            if (widget.selectedUsuario.codigoVendedor == planificacion['Vendedor']) {
                                                              // Mostrar todas las opciones
                                                              return [
                                                                PopupMenuItem<String>(
                                                                  value: 'Fecha',
                                                                  child: Text('Fecha'),
                                                                ),
                                                                PopupMenuItem<String>(
                                                                  value: 'Ubicación',
                                                                  child: Text('Ubicación'),
                                                                ),
                                                                PopupMenuItem<String>(
                                                                  value: 'Observación',
                                                                  child: Text('Observación'),
                                                                ),
                                                              ];
                                                            } else {
                                                              // Mostrar solo la opción de Observación
                                                              return [
                                                                PopupMenuItem<String>(
                                                                  value: 'Observación',
                                                                  child: Text('Observación'),
                                                                ),
                                                              ];
                                                            }
                                                          },
                                                          icon: Icon(Icons.edit_document, size: 24),
                                                        ),
                                                      ),
                                                      SizedBox(
                                                        width: 5,
                                                      ),
                                                      Icon(
                                                        Icons.shopping_cart,
                                                        color: ((double.tryParse(planificacion['VentaTorescaPedido']) ?? 0.0) +
                                                                    (double.tryParse(planificacion['VentaGrupoPedido']) ?? 0.0)) >
                                                                0
                                                            ? Colors.green
                                                            : Colors.red,
                                                      ),
                                                      Icon(
                                                        Icons.monetization_on,
                                                        color: ((planificacion['Cobranza'] ?? 0)) == 1
                                                            ? Colors.green
                                                            : Colors.red,
                                                      ),
                                                      Container(
                                                        width: 30,
                                                        child: TextButton(
                                                          onPressed: () {
                                                            if (((planificacion['TieneUbicacion'] ?? 'NO')) == 'NO') {
                                                              showDialog(
                                                                context: context,
                                                                builder: (BuildContext context) {
                                                                  return AlertDialog(
                                                                    title: Text("Sin datos"),
                                                                    content: Text("No tiene ubicación registrada"),
                                                                    actions: [
                                                                      TextButton(
                                                                        onPressed: () {
                                                                          Navigator.of(context).pop();
                                                                        },
                                                                        child: Text("Aceptar"),
                                                                      ),
                                                                    ],
                                                                  );
                                                                },
                                                              );
                                                            } else {
                                                              Navigator.push(
                                                                context,
                                                                MaterialPageRoute(
                                                                  builder: (context) => kIsWeb
                                                                      ? MapaClientesOPS(planificacionesOrdenadas: listaPlanificacionUnica) // Si es Web
                                                                      : MapaClientes(planificacionesOrdenadas: listaPlanificacionUnica), // Si es Android
                                                                ),
                                                              );
                                                            }
                                                          },
                                                          child: Icon(
                                                            Icons.location_on_rounded,
                                                            color: ((planificacion['TieneUbicacion'] ?? 'NO')) == 'SI'
                                                                ? Colors.green
                                                                : Colors.red,
                                                          ),
                                                        ),
                                                      ),
                                                      
                                                    ],
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Row(
                                                    children: [
                                                      if (planificacion['FechaPlanificacionAnterior'] == null) 
                                                        SizedBox.shrink()
                                                      else 
                                                        RichText(
                                                          text: TextSpan(
                                                            style: TextStyle(fontSize: 16, color: Colors.black),
                                                            children: [
                                                              TextSpan(text: 'Desde el '),
                                                              TextSpan(
                                                                text: _formatDia(planificacion['FechaPlanificacionAnterior']), 
                                                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                                                              ),
                                                              TextSpan(text: ' se cambió a '),
                                                              TextSpan(
                                                                //text: _formatHoraMinutos(planificacion['FechaPlanificacion']), 
                                                                text: 'hoy ',
                                                                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                                                              ),
                                                            ],
                                                          ),
                                                        ),
                                                    ],
                                                  ),

                                                  const SizedBox(height: 2),
                                                  // Información básica
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Text(
                                                        'Descuento:   ${planificacion['DescuentoPromedio']}%',
                                                        style: const TextStyle(
                                                            fontSize: 14, color: Colors.black54),
                                                      ),
                                                      Text(
                                                        'Frecuencia de venta: ${planificacion['FrecuenciaVenta']}',
                                                        style: const TextStyle(
                                                            fontSize: 14, color: Colors.black54),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 2),

                                                  // Información de crédito
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Text(
                                                        'Días de crédito:   ${planificacion['DiasCreditoPromedio']}',
                                                        style: const TextStyle(
                                                            fontSize: 14, color: Colors.black54),
                                                      ),
                                                      Text(
                                                        'Bolívares: ${porcentajeBolivares.toStringAsFixed(2)}%',
                                                        style: const TextStyle(
                                                            fontSize: 14, color: Colors.black54),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 2),

                                                  // Información de crédito
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Text(
                                                        'Días de pago: ${planificacion['DiasPagoTyGPromedio']}',
                                                        style: const TextStyle(
                                                            fontSize: 14, color: Colors.black54),
                                                      ),
                                                      Text(
                                                        'Dólares: ${porcentajeDolares.toStringAsFixed(2)}%',
                                                        style: const TextStyle(
                                                            fontSize: 14, color: Colors.black54),
                                                      ),
                                                    ],
                                                  ),
                                                  const SizedBox(height: 4),

                                                  // Información adicional (Propuesta)
                                                  Divider(color: Colors.grey.shade500),
                                                  
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    crossAxisAlignment: CrossAxisAlignment.center,
                                                    children: [
                                                      Container(
                                                        
                                                        child:
                                                        Column(
                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Text(
                                                              'Venta Toresca:',
                                                              style: TextStyle(
                                                                fontSize: 14,
                                                                //color: Colors.black54,
                                                                fontWeight: FontWeight.bold,
                                                              ),
                                                              textAlign: TextAlign.left,
                                                            ),
                                                            SizedBox(height: 2),
                                                            Text(
                                                              'Venta Grupo:',
                                                              style: TextStyle(
                                                                fontSize: 14,
                                                                fontWeight: FontWeight.bold,
                                                              ),
                                                              textAlign: TextAlign.left,
                                                            ),
                                                            Divider(
                                                              height: 2,
                                                              color: Colors.grey.shade500
                                                            ),
                                                            Text(
                                                              'Total Venta:',
                                                              style: TextStyle(
                                                                fontSize: 14,
                                                                fontWeight: FontWeight.bold,
                                                              ),
                                                              textAlign: TextAlign.left,
                                                            ),
                                                          ],
                                                        ),
                                                      ),

                                                      

                                                      Container(
                                                        child:
                                                        Column(
                                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                          crossAxisAlignment: CrossAxisAlignment.end,
                                                          children: [
                                                            Text(
                                                              '${formatter.format(double.parse(planificacion['VentaTorescaPedido']))}',
                                                              style: TextStyle(
                                                                fontSize: 14,
                                                                //fontWeight: FontWeight.bold,
                                                              ),
                                                              textAlign: TextAlign.right,
                                                            ),
                                                            SizedBox(height: 2),
                                                            Text(
                                                              '${formatter.format(double.parse(planificacion['VentaGrupoPedido']))}',
                                                              style: TextStyle(
                                                                fontSize: 14,
                                                                //fontWeight: FontWeight.bold,
                                                              ),
                                                              textAlign: TextAlign.right,
                                                            ),
                                                            Divider(
                                                              height: 2,
                                                              color: Colors.grey,
                                                            ),
                                                            Text(
                                                              '${formatter.format(double.parse(planificacion['VentaTorescaPedido'])+double.parse(planificacion['VentaGrupoPedido']))}',
                                                              style: TextStyle(
                                                                fontSize: 14,
                                                                //fontWeight: FontWeight.bold,
                                                              ),
                                                              textAlign: TextAlign.right,
                                                            ),
                                                          ],
                                                        ),
                                                      ),

                                                      SizedBox(
                                                        width: 5,
                                                      ),

                                                      Container(
                                                        child:
                                                        Column(
                                                          crossAxisAlignment: CrossAxisAlignment.start,
                                                          children: [
                                                            Row(
                                                              mainAxisAlignment: MainAxisAlignment.end,
                                                              children: [
                                                                Text(
                                                                  "Descuento: ", 
                                                                  style: TextStyle(
                                                                    fontWeight: FontWeight.bold,
                                                                    fontSize: 14,
                                                                  )
                                                                ),
                                                                SizedBox(
                                                                  width: 10,
                                                                ),
                                                                Text(
                                                                  "${double.parse(planificacion['DescuentoPedido']).toStringAsFixed(2)}%",
                                                                  style: TextStyle(
                                                                    fontSize: 14
                                                                  )
                                                                ),
                                                              ],
                                                            ),
                                                            SizedBox(
                                                              height: 4,
                                                            ),
                                                            Row(
                                                              mainAxisAlignment: MainAxisAlignment.end,
                                                              children: [
                                                                Text(
                                                                  "Días Crédito: ", 
                                                                  style: TextStyle(
                                                                    fontWeight: FontWeight.bold,
                                                                    fontSize: 14,
                                                                  )
                                                                ),
                                                                SizedBox(
                                                                  width: 10,
                                                                ),
                                                                Text(
                                                                  "${double.parse(planificacion['DiasCreditoPedido']).toStringAsFixed(0)}",
                                                                  style: TextStyle(
                                                                    fontSize: 14
                                                                  )
                                                                ),
                                                              ],
                                                            ),
                                                          ],
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                  Divider(color: Colors.grey.shade500),
                                                  /*
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    children: [
                                                      Column(
                                                        crossAxisAlignment: CrossAxisAlignment.start,
                                                        children: [
                                                          const Text(
                                                            'Propuesta:',
                                                            style: TextStyle(
                                                                fontSize: 14,
                                                                fontWeight: FontWeight.bold),
                                                          ),
                                                          Text(
                                                            '- Descuento:   ${planificacion['DescuentoPropuesta']}%',
                                                            style: const TextStyle(
                                                                fontSize: 14, color: Colors.black54),
                                                          ),
                                                          Text(
                                                            '- Días de Crédito: ${planificacion['DiasCreditoPropuesta']}',
                                                            style: const TextStyle(
                                                                fontSize: 14, color: Colors.black54),
                                                          ),
                                                        ],
                                                      ),
                                                      Column(
                                                        crossAxisAlignment: CrossAxisAlignment.end,
                                                        children: [
                                                          const Text(
                                                            'Pagos Propuesta:',
                                                            style: TextStyle(
                                                                fontSize: 14,
                                                                fontWeight: FontWeight.bold),
                                                          ),
                                                          Text(
                                                            'Bolívares: ${planificacion['PorcentajeBolivaresPropuesta']}%',
                                                            style: const TextStyle(
                                                                fontSize: 14, color: Colors.black54),
                                                          ),
                                                          Text(
                                                            'Dólares: ${planificacion['PorcentajeDolaresPropuesta']}%',
                                                            style: const TextStyle(
                                                                fontSize: 14, color: Colors.black54),
                                                          ),
                                                        ],
                                                      ),
                                                    ],
                                                  ),
                                                  */
                                                  /*
                                                  SizedBox(
                                                    height: 4,
                                                  ),
                                                  */
                                                  Row(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Text(
                                                        'Observación: ',
                                                        style: TextStyle(
                                                          fontSize: 14,
                                                          fontWeight: FontWeight.bold),
                                                      ),

                                                      Expanded(
                                                        child: Text(
                                                          planificacion['Observacion'] ?? '',
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            //fontWeight: FontWeight.bold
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
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  )
                : Center(
                    child: Text(
                      _selectedDay != null
                          ? 'Sin planificaciones para este día'
                          : 'Selecciona un día para ver planificaciones',
                    ),
                  ),
          ),
          
          
        ],
      ),
            
      floatingActionButton: GestureDetector(
        onTap: () {
          _seleccionarCliente();
          setState(() {});
        },
        child: Container(
          width: 60,
          height: 60,
          decoration: BoxDecoration(
            color: Colors.black, // Fondo negro
            borderRadius: BorderRadius.circular(15), // Bordes redondeados
            boxShadow: [
              BoxShadow(
                color: Colors.black26,
                blurRadius: 8,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Center(
            child: Text(
              '+',
              style: TextStyle(
                color: Colors.white, // Texto blanco
                fontSize: 36,
                fontWeight: FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      
    );
  }

}
