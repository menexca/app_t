import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';

import 'pedidos_renglon_page.dart';
import 'class/usuario.dart'; // Importa la clase Usuario desde el archivo usuario.dart
import 'drawer_widget.dart'; // Importa el archivo drawer_widget.dart
import 'class/planificacion.dart'; // Importa la clase Planificacion desde el archivo planificacion.dart
import 'package:expandable_text/expandable_text.dart';
import 'pdf.dart';
import 'planificacion_nuevo_page.dart';
import 'planificacion_actualizar_page.dart';


class PlanificacionPage extends StatelessWidget {

  @override
  Widget build(BuildContext context) {
    final selectedUsuario = ModalRoute.of(context)?.settings.arguments as Usuario;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xCCE30613), // Cambia el color de la AppBar
        title: Text('Planificaciones'),
        //elevation: 4,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(15),
          ),
        ),
      ),
      drawer: DrawerWidget(selectedUsuario: selectedUsuario), // Utiliza el DrawerWidget aquí
      body: PlanificacionList(selectedUsuario: selectedUsuario)
    );
  }
}


class PlanificacionList extends StatefulWidget {
  final Usuario selectedUsuario;

  PlanificacionList({required this.selectedUsuario});
  
  @override
  _PlanificacionListState createState() => _PlanificacionListState();
}

class _PlanificacionListState extends State<PlanificacionList> {
  List<Planificacion> _planificaciones = [];
  List<Planificacion> _searchedPlanificaciones = [];
  TextEditingController _searchController = TextEditingController();
  ScrollController _scrollController = ScrollController();
  int _loadedPlanificacionesCount = 10;
  String _selectedFecha = '7 Dias';

  @override
  void initState() {
    super.initState();
    _fetchPlanificaciones(widget.selectedUsuario.codigoVendedor);
    _scrollController.addListener(_scrollListener);
  }

  Future<void> _fetchPlanificaciones(String codigoVendedor) async {

    _planificaciones.clear();
    _searchedPlanificaciones.clear();

    DateTime today = DateTime.now();
    
    DateTime fechaModificada;
  
    switch (_selectedFecha) {
      case '7 Dias':
        fechaModificada = today.subtract(Duration(days: 7));
        break;
      case '1 Mes':
        fechaModificada = today.subtract(Duration(days: 30));
        break;
      case '3 Meses':
        fechaModificada = today.subtract(Duration(days: 92));
        break;
      case 'Todos':
        fechaModificada = today; // No resta días
        break;
      default:
        fechaModificada = today; // Caso por defecto, no resta días
    }

    String fechaFormateada = DateFormat('yyyy-MM-dd 00:00:00').format(fechaModificada);

    final response;
    if (widget.selectedUsuario.rol=='Vendedor') {
      response = await http.get(
        Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/PlanificacionesVendedorFecha/$codigoVendedor/$fechaFormateada')
      );
      //print('https://nodejs-mysql-railway-t-production.up.railway.app/pedidos/PedidosVendedorFecha/$codigoVendedor/$fechaFormateada');
    } else {
      if (widget.selectedUsuario.rol=='Supervisor') {
        response = await http.get(
          Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/PlanificacionesSupervisorFecha/$codigoVendedor/$fechaFormateada')
        );
      } else {
        response = await http.get(
          Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/PlanificacionesFecha/$fechaFormateada')
        );
      }
    }

    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      setState(() {
        //_planificaciones = data;

        for (dynamic planificaciones in data) {
          Planificacion pedido = Planificacion(
            numero: planificaciones['Numero'].toString(),
            fecha: planificaciones['Fecha'].toString(),
            vendedor: planificaciones['Vendedor'].toString(),
            nombreVendedor: planificaciones['NombreVendedor'].toString(),
            comentario: planificaciones['Comentario'] ?? '',
            estado: planificaciones['Estado'].toString(),
            cantidadClientes: int.parse(planificaciones['CantidadClientes'].toString()),
            ventas: int.parse(planificaciones['Ventas'].toString()),
            cobranzas: int.parse(planificaciones['Cobranzas'].toString()),
            atendidos: int.parse(planificaciones['Atendidos'].toString()),
            totales: int.parse(planificaciones['Totales'].toString()),
            porcentajeEfectividad: int.parse(planificaciones['Porc'].toString()),
            indicadorEfectividad: int.parse(planificaciones['DiffPorc'].toString()),
          );
          _planificaciones.add(pedido);
        }

        if (_loadedPlanificacionesCount <= _planificaciones.length) { // Verifica el límite válido
          _searchedPlanificaciones = _planificaciones.sublist(0, _loadedPlanificacionesCount);
        } else {
          _searchedPlanificaciones = _planificaciones.sublist(0, _planificaciones.length);
        }
      });
    } else {
      throw Exception('Failed to fetch Pedidos');
    }
  }

  void _search(String query) {
    setState(() {
      _searchedPlanificaciones = _planificaciones
          .where((order) => order.nombreVendedor.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }

  void _scrollListener() {
    if (_scrollController.offset >=
            _scrollController.position.maxScrollExtent &&
        !_scrollController.position.outOfRange) {
      setState(() {
        if (_loadedPlanificacionesCount < _planificaciones.length) {
          _loadedPlanificacionesCount += 50;
          if (_loadedPlanificacionesCount > _planificaciones.length) {
            _loadedPlanificacionesCount = _planificaciones.length;
          }
          _searchedPlanificaciones = _planificaciones.sublist(0, _loadedPlanificacionesCount);
        }
      });
    }
  }

  Color _getColorForPercentage(double porcentajeFacturado) {
    if (porcentajeFacturado == 0) {
      return Colors.red; // Rojo para porcentaje 0
    } else if (porcentajeFacturado > 0 && porcentajeFacturado <= 20) {
      return Color(0xFFFFA500); // Amarillo para porcentaje entre 0 y 100
    } else if (porcentajeFacturado > 20 && porcentajeFacturado < 80) {
      return Colors.yellow; // Amarillo para porcentaje entre 0 y 100
    } else if (porcentajeFacturado >= 80 && porcentajeFacturado < 100) {
      return Color(0xFFBFFF00); // Amarillo para porcentaje entre 0 y 100
    } else {
      return Colors.green; // Verde para porcentaje igual o mayor a 100
    }
  }

  Widget _buildPlanificacionList() {
    return ListView.builder(
      controller: _scrollController,
      itemCount: _searchedPlanificaciones.length + 1,
      itemBuilder: (BuildContext context, int index) {
        if (index == _searchedPlanificaciones.length) {
          return Padding(
            padding: const EdgeInsets.all(8.0),
            child: Center(
              child: CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.red), // Cambia Colors.blue por el color que desees
              ),
            ),
          );
        }

        Planificacion order = _searchedPlanificaciones[index];

        return GestureDetector(
          onTap: () {
            setState(() {
              for (Planificacion planificaciones in _planificaciones){
                planificaciones.visibilidadBoton=false;
              }
              order.visibilidadBoton=true;
            });
          },
          child: ListTile(
            //title: Text(order['Nombre - ${widget.codigoVendedor}']),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${DateFormat('dd/MM/yyyy').format(DateTime.parse(order.fecha))}',
                      //'sddsds',
                      style: TextStyle(
                        fontSize: 18, // Tamaño de fuente deseado
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.left,
                    ),
                  ],
                ),
                Text(
                  '${order.nombreVendedor}',
                  style: TextStyle(
                    fontSize: 18, // Tamaño de fuente deseado
                    fontWeight: FontWeight.bold,
                  ),
                  textAlign: TextAlign.right,
                ),
              ],
            ), 
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: Text(
                        'Estado: ',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: Text(
                        '${order.estado}',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: order.estado == 'Pendiente'
                            ? Colors.red
                            : order.estado == 'En Proceso'
                              ? Color(0xFFFFA500)
                              : Colors.green,
                        ),
                        textAlign: TextAlign.right,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2),
                /*
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Vendedor:  ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Expanded(
                      child: Wrap(
                        children: [
                          Text(
                            '${order.nombreVendedor}',
                            style: TextStyle(
                              fontSize: 16,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Text(
                      '${order.porcentajeFacturado.toStringAsFixed(2)} %',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Icon(
                      Icons.sticky_note_2,
                      color: _getColorForPercentage(order.porcentajeFacturado),
                    ),
                  ],
                ),
                SizedBox(height: 2),
                */
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child: Text(
                        'Descripción:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: 
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [ 
                          ExpandableText(
                            '${order.comentario}',
                            style: TextStyle(
                              fontSize: 16,
                            ),
                            maxLines: 2, // Número de líneas a mostrar inicialmente
                            expandText: 'Ver más', // Texto del botón para expandir
                            collapseText: 'Ver menos', // Texto del botón para colapsar (opcional)
                            linkColor: Color(0xCCE30613), //Colors.red,
                            collapseOnTextTap: true,
                            expandOnTextTap: true,
                            
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 8),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      flex: 2,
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
                            '• Atendidos:',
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
                            '${order.cantidadClientes}',
                            style: TextStyle(
                              fontSize: 16,
                            ),
                          ),
                          SizedBox(height: 4),
                          Text(
                            '${order.ventas}',
                            style: TextStyle(
                              fontSize: 16,
                            ),
                          ),
                          //SizedBox(height: 1),
                          Text(
                            '${order.cobranzas}',
                            style: TextStyle(
                              fontSize: 16,
                            ),
                          ),
                          //SizedBox(height: 1),
                          Text(
                            '${order.atendidos}',
                            style: TextStyle(
                              fontSize: 16,
                            ),
                          ),

                          Text(
                            '${order.totales}',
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
                                  '${(order.ventas*100/order.cantidadClientes).toStringAsFixed(0)}%',
                                  style: TextStyle(
                                    fontSize: 16,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                                //SizedBox(height: 2),
                                Text(
                                  '${(order.cobranzas*100/order.cantidadClientes).toStringAsFixed(0)}%',
                                  style: TextStyle(
                                    fontSize: 16,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                                Text(
                                  '${(order.atendidos*100/order.cantidadClientes).toStringAsFixed(0)}%',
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
                      flex: 2,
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
                            '${(order.totales*100/order.cantidadClientes).toStringAsFixed(0)}%',
                            style: TextStyle(
                              fontSize: 25,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(
                                order.indicadorEfectividad == 0
                                  ? Icons.drag_handle
                                  : order.indicadorEfectividad > 0
                                    ? Icons.arrow_drop_up_rounded
                                    : Icons.arrow_drop_down_rounded,

                                color: order.indicadorEfectividad == 0
                                  ? Colors.grey
                                  : order.indicadorEfectividad > 0
                                    ? Colors.green
                                    : Colors.red,
                                size: 30,
                                //size: 18,
                                
                              ),
                              Text(
                                '${order.indicadorEfectividad>0 ? '+' : ''}${(order.indicadorEfectividad).toStringAsFixed(0)}%',
                                style: TextStyle(
                                  fontSize: 13,
                                  color: order.indicadorEfectividad == 0
                                    ? Colors.grey
                                    : order.indicadorEfectividad > 0
                                      ? Colors.green
                                      : Colors.red,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              SizedBox(
                                width: 14,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 9),
                order.visibilidadBoton
                ?
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TextButton(
                      style: TextButton.styleFrom(
                        backgroundColor: Colors.black,
                        primary: Colors.white, // Color del texto
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8.0), // Ajusta el valor para hacer el botón más ovalado
                        ),
                      ),
                      onPressed: () {
                        
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => ActPlanificacionPage(usuarioSelected: widget.selectedUsuario, planificacionSelect: order,),
                          ),
                        );
                        
                      },
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Actualizar',
                            style: TextStyle(
                              fontSize: 16,
                              //fontWeight: FontWeight.bold,
                              //color: Colors.black,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          SizedBox(
                            width: 6,
                          ),
                          Icon(
                            Icons.border_color,
                            //color: Colors.black,
                            size: 17,
                          ),
                        ],  
                      ),
                    ),
                  ],
                )
                :
                SizedBox(height: 1),
                SizedBox(height: 10),
                Divider(
                  height: 1,
                  color: Colors.black,
                ),
                SizedBox(height: 6),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(8.0),
            child: 
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(  // Asegúrate de que el TextField está envuelto en Expanded
                  child: TextField(
                    controller: _searchController,
                    onChanged: _search,
                    decoration: InputDecoration(
                      labelText: 'Buscar por Vendedor',
                      labelStyle: TextStyle(
                        color: Colors.grey, 
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Color(0xCCE30613)), // Cambia el color del borde cuando está seleccionado
                      ),
                    ),
                  ),
                ),
                Container(
                  width: 90,
                  child: DropdownButtonFormField<String>(                    
                    value: _selectedFecha,
                    items: ['7 Dias', '1 Mes', '3 Meses', 'Todos'].map((fecha) {
                      return DropdownMenuItem<String>(
                        value: fecha,
                        child: Text(fecha),
                      );
                    }).toList(),
                    onChanged: (newValue) {
                      setState(() async {
                        _selectedFecha = newValue!;
                        await _fetchPlanificaciones(widget.selectedUsuario.codigoVendedor);
                      });
                    },
                    decoration: InputDecoration(
                      labelText: 'Fecha',
                      labelStyle: TextStyle(
                        color: Colors.grey, 
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Color(0xCCE30613)), // Cambia el color del borde cuando está seleccionado
                      ),
                    ),                    
                  ),
                ), 
              ],
            ),
          ),
          Expanded(child: _buildPlanificacionList()),
        ],
      ),
      /*
      floatingActionButton: FloatingActionButton(
        onPressed: () => _fetchPlanificaciones(widget.selectedUsuario.codigoVendedor),
        child: Icon(Icons.refresh),
        backgroundColor: Colors.black, // Asigna el color al botón
      ),
      */
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          // Acción cuando se presiona el botón
          print('Botón Agregar presionado');
          
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => NuevaPlanificacionPage(usuarioSelected: widget.selectedUsuario),
            ),
          );
        },
        label: Container(
          //color: Colors.black,
          child: Text(
            'Nueva',
            style: TextStyle(
              color: Colors.white,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
            textAlign: TextAlign.center,
          ),
        ),
        icon: Icon(Icons.add),
        backgroundColor: Colors.black,
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
    );
  }
}
