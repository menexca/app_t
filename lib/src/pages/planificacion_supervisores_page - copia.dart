import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import 'dart:convert'; // Para decodificar JSON
import 'package:http/http.dart' as http; // Para realizar solicitudes HTTP
import 'class/usuario.dart';
import 'class/cliente.dart';
import '../pages/clientes_page_pedido.dart';
import 'drawer_widget.dart';
import '../pages/planificacion_supervisores_nuevo_page.dart';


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
  CalendarFormat _calendarFormat = CalendarFormat.month;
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

  /// Método para obtener datos de la API
  Future<void> _fetchPlanificaciones(DateTime fecha) async {
    if (_planificaciones[fecha] != null) {
      // Ya tenemos los datos para esta fecha, no hacemos la consulta
      return;
    }

    final String formattedDate = '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}';
    final String endpoint = 'https://nodejs-mysql-railway-t-production.up.railway.app/clientes-planificaciones?fecha=$formattedDate';

    try {
      final response = await http.get(Uri.parse(endpoint));

      if (response.statusCode == 200) {
        final data = json.decode(response.body) as List<dynamic>;

        setState(() {
          // Guardamos los datos en el mapa local, usando la fecha como clave
          _planificaciones[fecha] = data.cast<Map<String, dynamic>>();
        });
      } else {
        print('Error al obtener planificaciones: ${response.statusCode}');
      }
    } catch (e) {
      print('Error: $e');
    }
  }

  Future<void> _seleccionarCliente() async {
    // Desenfoca el campo de texto al regresar
    FocusScope.of(context).unfocus();

    final Cliente clienteSeleccionado = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ClientesPage(codigoVendedor: widget.selectedUsuario.codigoVendedor)),
    );

    if (clienteSeleccionado != null) {
      // Verifica si el artículo ya está en la lista
      bool clienteYaEnLista = _clientes.any((cliente) => cliente.codigoCliente == clienteSeleccionado.codigoCliente);

      if (clienteYaEnLista) {
        // Muestra un aviso de que el producto ya está en la lista
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Aviso'),
              content: Text('"${clienteSeleccionado.nombre}" ya está en la lista'),
              actions: [
                TextButton(
                  child: Text('OK',
                    style: TextStyle(color: Colors.red),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    setState(() {
                    });
                  },
                ),
              ],
            );
          },
        );
      } 
      else {
        final String mensajeCreacion = await Navigator.push(
          context,
          MaterialPageRoute(builder: (context) => ClienteSeleccionadoPage(codigoCliente: clienteSeleccionado.codigoCliente, codigoVendedor:widget.selectedUsuario.codigoVendedor, fechaPlanificacion: _selectedDay ?? DateTime.now(), nombreVendedor: widget.selectedUsuario.nombreCompleto)),
        );

        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text(mensajeCreacion),
              //content: Text('"${clienteSeleccionado.nombre}" ya está en la lista'),
              actions: [
                TextButton(
                  child: Text('OK',
                    style: TextStyle(color: Colors.red),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    setState(() {
                    });
                  },
                ),
              ],
            );
          },
        );

        
        setState(() {

        });
      }
    }    
  }

  

  @override
  Widget build(BuildContext context) {
    // Ordenar las planificaciones cronológicamente
    final sortedPlanificaciones = _planificaciones[_selectedDay!]!
    ..sort((a, b) {
      final fechaA = DateTime.parse(a['FechaPlanificacion']);
      final fechaB = DateTime.parse(b['FechaPlanificacion']);
      return fechaA.compareTo(fechaB); // Orden ascendente
    });

    final groupedPlanificaciones = <String, List<Map<String, dynamic>>>{};
    for (var plan in _planificaciones[_selectedDay!]!) {
      final vendedor = plan['NombreVendedor'];
      if (!groupedPlanificaciones.containsKey(vendedor)) {
        groupedPlanificaciones[vendedor] = [];
      }
      groupedPlanificaciones[vendedor]!.add(plan);
    }

    return Scaffold(
      body: Column(
        children: [
          TableCalendar(
            locale: 'es_ES', // Configuración para español
            firstDay: DateTime(2025),
            lastDay: DateTime(2040),
            focusedDay: _focusedDay,
            selectedDayPredicate: (day) => isSameDay(_selectedDay, day),
            onDaySelected: (selectedDay, focusedDay) {
              setState(() {
                _selectedDay = selectedDay;
                _focusedDay = focusedDay;
              });
              // Carga las planificaciones para el día seleccionado
              _fetchPlanificaciones(selectedDay);
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            eventLoader: (day) => _planificaciones[day] ?? [],
            //calendarFormat: CalendarFormat.month,
            calendarFormat: _calendarFormat, // Variable que controla el formato actual
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format; // Actualiza el formato al seleccionado
              });
            },
            availableCalendarFormats: const {
              CalendarFormat.week: 'Semana',  // Opciones personalizadas
              CalendarFormat.month: 'Mes',
            },
            calendarStyle: CalendarStyle(
              markerDecoration: BoxDecoration(
                color: Colors.red,
                shape: BoxShape.circle,
              ),
            ),
            headerStyle: HeaderStyle(
              titleTextFormatter: (date, locale) {
                return '${mesesConMayusculas[date.month]} ${date.year}';
              },
              formatButtonVisible: true, // Oculta el botón de formato si no lo necesitas
              titleCentered: true, // Centra el título
              titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _selectedDay != null &&
                    (_planificaciones[_selectedDay!] ?? []).isNotEmpty
                ? ListView(
                    children: groupedPlanificaciones.entries.map((entry) {
                      final vendedor = entry.key;
                      final planificaciones = entry.value;

                      // Inicializar el estado de expansión si no existe
                      _expandedPanels.putIfAbsent(vendedor, () => false);

                      return Card(
                        margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 2),
                        child: ExpansionPanelList(
                          elevation: 1,
                          expandedHeaderPadding: EdgeInsets.zero,
                          expansionCallback: (index, isExpanded) {
                            setState(() {
                              _expandedPanels[vendedor] = !isExpanded;
                            });
                          },
                          children: [
                            ExpansionPanel(
                              isExpanded: _expandedPanels[vendedor]!,
                              headerBuilder: (context, isExpanded) {
                                return ListTile(
                                  title: Text(
                                    vendedor,
                                    style: TextStyle(fontWeight: FontWeight.bold),
                                  ),
                                  subtitle: Text(
                                    '${planificaciones.length} clientes planificados',
                                  ),
                                );
                              },
                              body: ListView.builder(
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: planificaciones.length,
                                itemBuilder: (context, index) {
                                  final planificacion = planificaciones[index];
                                  final fechaPlanificacion =
                                      DateTime.parse(planificacion['FechaPlanificacion']);
                                  final horaPlanificacion =
                                      '${fechaPlanificacion.hour % 12 == 0 ? 12 : fechaPlanificacion.hour % 12}:${fechaPlanificacion.minute.toString().padLeft(2, '0')} ${fechaPlanificacion.hour >= 12 ? 'PM' : 'AM'}';

                                  return Card(
                                    margin:
                                        const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
                                            crossAxisAlignment: CrossAxisAlignment.start,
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
                                              Text(
                                                horaPlanificacion,
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.blueAccent,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 5),

                                          // Información básica
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Vendedor: ${planificacion['NombreVendedor']}',
                                                style: const TextStyle(
                                                    fontSize: 14, color: Colors.black54),
                                              ),
                                              Text(
                                                'Descuento: ${planificacion['UltimoDescuento']}%',
                                                style: const TextStyle(
                                                    fontSize: 14, color: Colors.black54),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 5),

                                          // Información de crédito
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Text(
                                                'Días de crédito: ${planificacion['UltimoDiasCredito']} días',
                                                style: const TextStyle(
                                                    fontSize: 14, color: Colors.black54),
                                              ),
                                              Text(
                                                'Frecuencia de venta: ${planificacion['FrecuenciaVenta']} días',
                                                style: const TextStyle(
                                                    fontSize: 14, color: Colors.black54),
                                              ),
                                            ],
                                          ),
                                          const SizedBox(height: 10),

                                          // Información adicional (Propuesta)
                                          Divider(color: Colors.grey.shade300),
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
                                                    '- Descuento: ${planificacion['DescuentoPropuesta']}%',
                                                    style: const TextStyle(
                                                        fontSize: 14, color: Colors.black54),
                                                  ),
                                                  Text(
                                                    '- Crédito: ${planificacion['DiasCreditoPropuesta']} días',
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
                                        ],
                                      ),
                                    ),
                                  );
                                },
                              ),
                            ),
                          ],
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
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 10.0), // Ajusta el valor para moverlo hacia arriba
        child: GestureDetector(
          onTap: () {
            _seleccionarCliente();
          },
          child: Container(
            width: 60,
            height: 60,
            decoration: BoxDecoration(
              color: Colors.black, // Fondo negro
              borderRadius: BorderRadius.circular(15), // Bordes redondeados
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
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerDocked, // Centrado abajo
    );
  }
}
