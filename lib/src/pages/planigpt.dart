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
        backgroundColor: Color(0xCCE30613),
        title: Text('Planificaciones Supervisores'),
        centerTitle: true,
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

  @override
  Widget build(BuildContext context) {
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
              // Carga las planificaciones para el día seleccionado
              _fetchPlanificaciones(selectedDay);
            },
            onPageChanged: (focusedDay) {
              _focusedDay = focusedDay;
            },
            calendarFormat: _calendarFormat,
            onFormatChanged: (format) {
              setState(() {
                _calendarFormat = format;
              });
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
              formatButtonVisible: true,
              titleCentered: true,
              titleTextStyle: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
          ),
          const SizedBox(height: 10),
          Expanded(
            child: _selectedDay != null &&
                    (_planificaciones[_selectedDay!] ?? []).isNotEmpty
                ? ListView.builder(
                    itemCount: _planificaciones[_selectedDay!]!.length,
                    itemBuilder: (context, index) {
                      final planificacion = _planificaciones[_selectedDay!]![index];
                      return ListTile(
                        title: Text('Supervisor: ${planificacion['supervisor']}'),
                        subtitle: Text('Clientes: ${planificacion['clientes']}'),
                      );
                    },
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
    );
  }
}
