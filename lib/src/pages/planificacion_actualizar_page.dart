import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:flutter_datetime_picker/flutter_datetime_picker.dart'; // Importa el paquete
import 'package:torescacentro/src/pages/class/planificacion.dart';
import 'package:torescacentro/src/pages/class/planificacionRenglones.dart';
import 'class/pedidoclass.dart'; // Importa la clase Pedido desde el archivo pedidoclass.dart
import 'package:expandable_text/expandable_text.dart';
import 'class/usuario.dart'; // Importa la clase Usuario desde el archivo pedidoclass.dart
import 'class/cliente.dart'; // Importa la clase Usuario desde el archivo pedidoclass.dart
import '../pages/clientes_page_pedido.dart';
import 'database_local.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';


class ActPlanificacionPage extends StatelessWidget {
  final Usuario usuarioSelected;
  final Planificacion planificacionSelect;

  ActPlanificacionPage({required this.usuarioSelected, required this.planificacionSelect});  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xCCE30613), // Cambia el color de la AppBarbackgroundColor: Color(0xCCE30613), // Cambia el color de la AppBar
        title: Text(
          'Planificación Check'
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(15),
          ),
        ),
      ),
      body: ActPlanificacionList(usuarioSelected: usuarioSelected, planificacionSelect: planificacionSelect),
    );
  }
}

class ActPlanificacionList extends StatefulWidget {
  final Usuario usuarioSelected;
  final Planificacion planificacionSelect;

  ActPlanificacionList({required this.usuarioSelected, required this.planificacionSelect});
  @override
  _ActPlanificacionListState createState() => _ActPlanificacionListState();
}

class _ActPlanificacionListState extends State<ActPlanificacionList> {
  //List<dynamic> _pedidosRenglones = [];
  List<PlanificacionRenglon> _planificacionesRenglones = [];
  TextEditingController _dateController = TextEditingController();
  TextEditingController _comentarioController = TextEditingController();
  final FocusNode _comentarioFocusNode = FocusNode(); // FocusNode para el campo de texto
  List<Cliente> _clientes = [];
  final ScrollController _scrollController = ScrollController(); // ScrollController para el ListView
  double _scrollPosition = 0.0;
  bool _isFixedRowVisible = true;
  
  List<Map<String, dynamic>> renglonesLista = [];
  DatabaseHelper _databaseHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    //_dateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
    _comentarioController.text = '';
    _fetchPlanificacionRenglon(widget.planificacionSelect.numero);
    _scrollController.addListener(_onScroll);

  }

  @override
  void dispose() {
    _dateController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<bool> _requestLocationPermission() async {
    var status = await Permission.location.status;
    if (status.isDenied || status.isRestricted) {
      status = await Permission.location.request();
    }
    return status.isGranted;  
  }

  void _onScroll() {
    setState(() {
      _scrollPosition = _scrollController.position.pixels;
      _isFixedRowVisible = _scrollPosition > 70;
    });
  }

  Future<void> _guardarLocation(PlanificacionRenglon plani) async {
    bool hayInternet = await _databaseHelper.checkInternetConnectivity();

    Position? position;
    if (await _requestLocationPermission()) {
      try {
        position = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
        print('latitud: ${position.latitude}, longitud: ${position.longitude}');
      } catch (e) {
        print('Error al obtener la ubicación: $e');
        // Manejar el error de ubicación
      }
    } else {
      print('Permisos de ubicación denegados');
      // Manejar el caso en que los permisos fueron denegados
    }

    if (hayInternet) {  
      final planificacionRenglon = {
        'numero': widget.planificacionSelect.numero,
        'codigoCliente': plani.codigoCliente,
        'latitud': position?.latitude,
        'longitud': position?.longitude,
      };
      
      try {
        final response = await http.put(
          Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/PlanificacionesRenglonesUbicacion/${widget.planificacionSelect.numero}'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode(planificacionRenglon),
        ).timeout(Duration(seconds: 60));

        renglonesLista.clear();          

        final numeroPedidoEnviado;
        // Verifica si la respuesta no es nula antes de acceder a su cuerpo
        if (response != null) {
          final jsonResponse = json.decode(response.body);

          // Accede al valor nuevoContador de la respuesta JSON
          numeroPedidoEnviado = jsonResponse['numero'];

        } else {
          numeroPedidoEnviado = '';
        }

        if (response != null && response.statusCode == 200) {
          // Pedido enviado exitosamente  
          showDialog(
            context: context,
            barrierDismissible: false, // Evitar que el usuario cierre el diálogo haciendo clic fuera de él
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Exito'),
                content: Text('Ubicación Enviada'),
                actions: [
                  TextButton(
                    child: Text('OK',
                      style: TextStyle(color: Colors.red),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      setState(() {
                        _guardarComentarios();
                        _planificacionesRenglones.firstWhere((element) => element.codigoCliente == plani.codigoCliente).tieneUbicacion='SI';
                        /*
                        _planificacionesRenglones.clear();
                        _fetchPlanificacionRenglon(widget.planificacionSelect.numero);
                        */
                      });
                    },
                  ),
                ],
              );
            },
          );
        } 
        else {
          // Error al enviar el pedido
          showDialog(
            context: context,
            barrierDismissible: false, // Evitar que el usuario cierre el diálogo haciendo clic fuera de él
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Error'),
                content: Text('Ocurrió un error al enviar la ubicacion'),
                actions: [
                  TextButton(
                    child: Text('OK',
                      style: TextStyle(color: Colors.red),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      /*
                      setState(() {
                        _isSending = false; // Cambia el estado a "no enviando"
                      });
                      */
                    },
                  ),
                ],
              );
            },
          );
        }
      } catch (e) {

      }
    } 

    //limpiarPedido();
  }

  Future<void> _fetchPlanificacionRenglon(String numeroPlanificacion) async {
    List<PlanificacionRenglon> planificacionRenglonList = [];
    final response = await http.get(
      Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/PlanificacionesRenglones/$numeroPlanificacion')
    );
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      for (var planificacionData in data) {
        //print(vendedorData);
        PlanificacionRenglon plani = PlanificacionRenglon(
          numero: planificacionData['Numero'].toString(),
          codigoCliente: planificacionData['CodigoCliente'].toString(),
          nombreCliente: planificacionData['NombreCliente'].toString(),
          direccion: planificacionData['Direccion'].toString(),
          telefonos: planificacionData['Telefonos'].toString(),
          saldo: double.parse(planificacionData['SaldoMonedaTotal'].toString()), 
          vencido: double.parse(planificacionData['SaldoMonedaVencido'].toString()), 
          proximoVencer: int.parse(planificacionData['ProximoVencer'].toString()),
          promedioDiasPagoT: int.parse(planificacionData['PromedioDiasPagoT'].toString()),
          promedioDiasPagoG: int.parse(planificacionData['PromedioDiasPagoG'].toString()),
          promedioDiasPagoTyG: int.parse(planificacionData['PromedioDiasPagoTyG'].toString()),
          proximoVencerT: int.parse(planificacionData['ProximoVencerT'].toString()),
          proximoVencerG: int.parse(planificacionData['ProximoVencerG'].toString()),
          proximoVencerTyG: int.parse(planificacionData['ProximoVencerTyG'].toString()),
          saldoMonedaTotalT: double.parse(planificacionData['SaldoMonedaTotalT'].toString()),
          saldoMonedaTotalG: double.parse(planificacionData['SaldoMonedaTotalG'].toString()),
          saldoMonedaTotalTyG: double.parse(planificacionData['SaldoMonedaTotalTyG'].toString()),
          saldoMonedaVencidoT: double.parse(planificacionData['SaldoMonedaVencidoT'].toString()),
          saldoMonedaVencidoG: double.parse(planificacionData['SaldoMonedaVencidoG'].toString()),
          saldoMonedaVencidoTyG: double.parse(planificacionData['SaldoMonedaVencidoTyG'].toString()),

          estatus: planificacionData['Estatus'].toString(),
          ultimoPago: planificacionData['UltimoPago'].toString(),
          ultimoPedido: planificacionData['UltimoPedido'].toString(),
          ultimaCompra: planificacionData['UltimaCompra'].toString(),
          ultimaVisita: planificacionData['UltimaVisita'].toString(),
          comentario: planificacionData['Comentario'].toString(),
          indice: int.parse(planificacionData['Indice'].toString()),
          venta: int.parse(planificacionData['Venta'].toString()),
          cobranza: int.parse(planificacionData['Cobranza'].toString()),
          tieneUbicacion: planificacionData['TieneUbicacion'].toString(),
        );

        print('creado vend sync: ${plani.numero} - ${plani.nombreCliente}');
        // Guardar el vendedor en la base de datos
        //await insertVendedor(plani);      
        plani.comentarioCausaController.text=plani.comentario;    
        planificacionRenglonList.add(plani);
      }
      
      setState(() {
        _planificacionesRenglones = planificacionRenglonList;
      });
    } else {
      throw Exception('Failed to fetch Pedido Renglon');
    }
  }

  void _selectDate(BuildContext context) {
    DatePicker.showDatePicker(
      context,
      showTitleActions: true,
      minTime: DateTime(2024, 5,01 ),
      maxTime: DateTime(2030, 12, 31),
      onConfirm: (date) {
        //_dateController.text = DateFormat('dd/MM/yyyy').format(date);
        setState(() {
          _dateController.text = DateFormat('dd/MM/yyyy').format(date);
        });
      },
      currentTime: DateTime.now(),
      locale: LocaleType.es,
      theme: DatePickerTheme(
        //backgroundColor: Colors.white,
        //headerColor: Colors.red,
        /*
        itemStyle: TextStyle(
          color: Colors.red,
          fontWeight: FontWeight.bold,
          fontSize: 18,
        ),
        */
        doneStyle: TextStyle(color: Color(0xCCE30613), fontSize: 16),
        //cancelStyle: TextStyle(color: Colors.red, fontSize: 16),
      ),
    );
  }

  String formatDate(TextEditingController controller) {
    try {
      DateFormat inputFormat = DateFormat('dd/MM/yyyy'); // Formato de entrada
      DateFormat outputFormat = DateFormat('yyyyMMdd'); // Formato de salida
      DateTime date = inputFormat.parse(controller.text);
      String formattedDate = outputFormat.format(date);
      return formattedDate;
    } catch (e) {
      // Maneja el error si la fecha no es válida o no se puede convertir
      return 'Invalid date';
    }
  }

  String formatDate2(TextEditingController controller) {
    try {
      DateFormat inputFormat = DateFormat('dd/MM/yyyy'); // Formato de entrada
      DateFormat outputFormat = DateFormat('yyyy-MM-dd'); // Formato de salida
      DateTime date = inputFormat.parse(controller.text);
      String formattedDate = outputFormat.format(date);
      return formattedDate;
    } catch (e) {
      // Maneja el error si la fecha no es válida o no se puede convertir
      return 'Invalid date';
    }
  }

  /*
  Future<void> _guardarComentarios() async {
    
  }
  */

  Future<void> _seleccionarCliente() async {
    // Desenfoca el campo de texto al regresar
    FocusScope.of(context).unfocus();

    final Cliente clienteSeleccionado = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ClientesPage(codigoVendedor: widget.usuarioSelected.codigoVendedor)),
    );

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _scrollController.animateTo(
        _scrollController.position.maxScrollExtent,
        duration: Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });

    

    if (clienteSeleccionado != null) {
      // Verifica si el artículo ya está en la lista
      bool clienteYaEnLista = _planificacionesRenglones.any((cliente) => cliente.codigoCliente == clienteSeleccionado.codigoCliente);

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
        PlanificacionRenglon plani = PlanificacionRenglon(
          numero: widget.planificacionSelect.numero,
          codigoCliente: clienteSeleccionado.codigoCliente,
          nombreCliente: clienteSeleccionado.nombre,
          direccion: clienteSeleccionado.direccion,
          telefonos: clienteSeleccionado.telefonos,
          saldo: clienteSeleccionado.saldoMonedaTotal, 
          vencido: clienteSeleccionado.saldoMonedaVencido, 
          proximoVencer: clienteSeleccionado.proximoVencer,
          promedioDiasPagoT: clienteSeleccionado.promedioDiasPagoT,
          promedioDiasPagoG: clienteSeleccionado.promedioDiasPagoG,
          promedioDiasPagoTyG: clienteSeleccionado.promedioDiasPagoTyG,
          proximoVencerT: clienteSeleccionado.proximoVencerT,
          proximoVencerG: clienteSeleccionado.proximoVencerG,
          proximoVencerTyG: clienteSeleccionado.proximoVencerTyG,
          saldoMonedaTotalT: clienteSeleccionado.saldoMonedaTotalT,
          saldoMonedaTotalG: clienteSeleccionado.saldoMonedaTotalG,
          saldoMonedaTotalTyG: clienteSeleccionado.saldoMonedaTotalTyG,
          saldoMonedaVencidoT: clienteSeleccionado.saldoMonedaVencidoT,
          saldoMonedaVencidoG: clienteSeleccionado.saldoMonedaVencidoG,
          saldoMonedaVencidoTyG: clienteSeleccionado.saldoMonedaVencidoTyG,

          estatus: clienteSeleccionado.estatus,
          ultimoPago: clienteSeleccionado.ultimoPago.toString(),
          ultimoPedido: clienteSeleccionado.ultimoPedido.toString(),
          ultimaCompra: clienteSeleccionado.ultimaCompra.toString(),
          ultimaVisita: clienteSeleccionado.ultimaVisita.toString(),
          comentario: '',
          indice: _planificacionesRenglones.last.indice+1,
          venta: 0,
          cobranza: 0,
          tieneUbicacion: 'NO',
        );

        final planificacionRenglon = {
          'numero': plani.numero,
          'codigoCliente': plani.codigoCliente,
          'indice': plani.indice,
        };

        try {
          final response = await http.post(
            Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/AgregarPlanificacionRenglon'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(planificacionRenglon),
          ).timeout(Duration(seconds: 60));    

          final numeroPedidoEnviado;
          // Verifica si la respuesta no es nula antes de acceder a su cuerpo
          if (response != null) {
            final jsonResponse = json.decode(response.body);

            // Accede al valor nuevoContador de la respuesta JSON
            numeroPedidoEnviado = jsonResponse['numero'];

          } else {
            numeroPedidoEnviado = '';
          }

          if (response != null && response.statusCode == 200) {
            // Pedido enviado exitosamente  
            showDialog(
              context: context,
              barrierDismissible: false, // Evitar que el usuario cierre el diálogo haciendo clic fuera de él
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text('Exito'),
                  content: Text('Se ha agregado correctamente: ${plani.nombreCliente}'),
                  actions: [
                    TextButton(
                      child: Text('OK',
                        style: TextStyle(color: Colors.red),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        setState(() {
                          _planificacionesRenglones.add(plani);
                          WidgetsBinding.instance.addPostFrameCallback((_) {
                            _scrollController.animateTo(
                              _scrollController.position.maxScrollExtent,
                              duration: Duration(milliseconds: 300),
                              curve: Curves.easeOut,
                            );
                          });
                        });
                      },
                    ),
                  ],
                );
              },
            );
          } 
          else {
            showDialog(
              context: context,
              barrierDismissible: false, // Evitar que el usuario cierre el diálogo haciendo clic fuera de él
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text('Error'),
                  content: Text('Ocurrió un error al agregar el cliente'),
                  actions: [
                    TextButton(
                      child: Text('OK',
                        style: TextStyle(color: Colors.red),
                      ),
                      onPressed: () {
                        Navigator.of(context).pop();
                        /*
                        setState(() {
                          _isSending = false; // Cambia el estado a "no enviando"
                        });
                        */
                      },
                    ),
                  ],
                );
              },
            );
          }
        } catch (e) {
        }
      }
      /*
      // Desplaza la lista al final después de agregar un cliente
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
      */
    }    
  }
  

  double _calcularTotalSaldo() {
    double totalSaldo = 0;
    for (Cliente cliente in _clientes) {
      totalSaldo += cliente.saldoMonedaTotal;
    }
    
    return totalSaldo;
  }

  double _calcularTotalVencido() {
    double totalVencido = 0;
    for (Cliente cliente in _clientes) {
      totalVencido += cliente.saldoMonedaVencido;
    }
    
    return totalVencido;
  }

  double _calcularPromDias() {
    double totalSaldo = 0;
    for (Cliente cliente in _clientes) {
      totalSaldo += cliente.proximoVencer;
    }
    
    return totalSaldo/_clientes.length;
  }

  double _calcularPromSaldoVencido() {
    double totalSaldo = 0;
    double totalVencido = 0;
    for (Cliente cliente in _clientes) {
      totalSaldo += cliente.saldoMonedaTotal;
      totalVencido += cliente.saldoMonedaVencido;
    }

    if (totalSaldo == 0){
      return 0;
    } else {
      return totalVencido*100/totalSaldo;
    }
  }

  NumberFormat formatter = NumberFormat.currency(
    decimalDigits: 2,
    symbol: '', // Símbolo de la moneda
  );

  void limpiarPedido() {
    setState(() {
      _clientes.clear();
      _comentarioController.text = '';
      _dateController.text = '';
    });  
  }

  Future<void> _guardarComentarios() async {
    
    // Enviar el grupo de renglones
    bool hayInternet = await _databaseHelper.checkInternetConnectivity();
    // String numeroPedidoApiOrEsp;

    if (hayInternet) {  
      
      for (PlanificacionRenglon plani in _planificacionesRenglones) {
        final planificacionRenglon = {
          'codigoCliente': plani.codigoCliente,
          'comentario': plani.comentarioCausaController.text,
        };

        renglonesLista.add(planificacionRenglon);
        
      }

      final planificacion = {
        'numero': widget.planificacionSelect.numero,
        'renglones': renglonesLista,
      };
      
      try {
        final response = await http.put(
          Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/PlanificacionesRenglones/${widget.planificacionSelect.numero}'),
          headers: {'Content-Type': 'application/json'},
          body: json.encode(planificacion),
        ).timeout(Duration(seconds: 60));

        renglonesLista.clear();          

        final numeroPedidoEnviado;
        // Verifica si la respuesta no es nula antes de acceder a su cuerpo
        if (response != null) {
          final jsonResponse = json.decode(response.body);

          // Accede al valor nuevoContador de la respuesta JSON
          numeroPedidoEnviado = jsonResponse['numero'];

        } else {
          numeroPedidoEnviado = '';
        }

        if (response != null && response.statusCode == 200) {
          // Pedido enviado exitosamente  
          showDialog(
            context: context,
            barrierDismissible: false, // Evitar que el usuario cierre el diálogo haciendo clic fuera de él
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Exito'),
                content: Text('Comentarios Actualizados'),
                actions: [
                  TextButton(
                    child: Text('OK',
                      style: TextStyle(color: Colors.red),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      setState(() {
                        limpiarPedido();
                      });
                      /*
                      setState(() {
                        _isSending = false; // Cambia el estado a "no enviando"
                      });
                      */
                    },
                  ),
                ],
              );
            },
          );
        } 
        else {
          // Error al enviar el pedido
          showDialog(
            context: context,
            barrierDismissible: false, // Evitar que el usuario cierre el diálogo haciendo clic fuera de él
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Error'),
                content: Text('Ocurrió un error al crear la planificación'),
                actions: [
                  TextButton(
                    child: Text('OK',
                      style: TextStyle(color: Colors.red),
                    ),
                    onPressed: () {
                      Navigator.of(context).pop();
                      /*
                      setState(() {
                        _isSending = false; // Cambia el estado a "no enviando"
                      });
                      */
                    },
                  ),
                ],
              );
            },
          );
        }
      } catch (e) {

      }
    } 

    //limpiarPedido();
  }

  Widget _buildActPlanificacionList() {
    return Scaffold(
      
      /*
      appBar: AppBar(
        title: Text('Fixed Row Example'),
      ),
      */

      body: Stack(
        children: [
          
          if (_isFixedRowVisible)
          Container(
            height: 50.0, // Ajusta este valor según el tamaño de la fila fija
            color: Colors.grey[200],
            padding: EdgeInsets.only(left: 16, top: 2, right: 16, bottom: 2),
            child: 
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(
                  width: 4,
                ),
                Expanded(
                  flex: 9,
                  child: Text(
                    'Nombre',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                    ),
                    textAlign: TextAlign.left,
                    overflow: TextOverflow.clip,
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Container(
                    child: Text(
                      'Saldo',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Container(
                    child: Text(
                      'Vencido',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ),
                ),
                Expanded(
                  flex: 3,
                  child: Container(
                    child: Text(
                      'Próximo\nVencer',
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
                SizedBox(
                  width: 4,
                ),
                Divider(height: 1, color: Colors.black),
              ],
            ),
          ),
          Padding(
            //padding: EdgeInsets.only(top: 52, bottom: 2),
            padding: EdgeInsets.only(top: _isFixedRowVisible ? 52.0 : 0.0),
            child:
            SingleChildScrollView(
              controller: _scrollController, // Asigna el ScrollController al ListView
              child: Column(
                children: [
                  Container(
                    //color: Colors.grey[200],
                    child: Padding(
                      padding: EdgeInsets.only(left: 16, top: 2, right: 16, bottom: 2),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.start,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                flex: 12,
                                child: Text(
                                  'Fecha: ',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.left,
                                ),
                              ),
                              Expanded(
                                flex: 5,
                                child: Text(
                                  '${DateFormat('dd/MM/yyyy').format(DateTime.parse(widget.planificacionSelect.fecha))}',
                                  style: TextStyle(
                                    fontSize: 15,
                                    //fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 2),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                flex: 2,
                                child: Text(
                                  'Vendedor:  ',
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 6,
                                child: Text(
                                  widget.planificacionSelect.nombreVendedor,
                                  style: TextStyle(
                                    fontSize: 15,
                                  ),
                                  textAlign: TextAlign.right,
                                ),
                              ),
                            ],
                          ),
                          SizedBox(height: 2),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Expanded(
                                flex: 1,
                                child: Text(
                                  'Descripción:',
                                  style: TextStyle(
                                    fontSize: 15,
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
                                      '${widget.planificacionSelect.comentario}',
                                      style: TextStyle(
                                        fontSize: 15,
                                      ),
                                      textAlign: TextAlign.end,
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
                          SizedBox(height: 10),
                          if (!_isFixedRowVisible)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              SizedBox(
                                width: 4,
                              ),
                              Expanded(
                                flex: 9,
                                child: Text(
                                  'Nombre',
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.left,
                                  overflow: TextOverflow.clip,
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Container(
                                  child: Text(
                                    'Saldo',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.right,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Container(
                                  child: Text(
                                    'Vencido',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.right,
                                  ),
                                ),
                              ),
                              Expanded(
                                flex: 3,
                                child: Container(
                                  child: Text(
                                    'Próximo\nVencer',
                                    style: TextStyle(
                                      fontSize: 13,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                              SizedBox(
                                width: 4,
                              ),
                            ],
                          ),
                          SizedBox(
                            height: 4,
                          ),
                          Divider(height: 1, color: Colors.black),
                        ],
                      ),
                    ),
                  ),
                  Container(
                    /*
                    constraints: BoxConstraints(
                      minHeight: 200, // Altura mínima ajustable
                      //maxHeight: MediaQuery.of(context).size.height - 400, // Altura máxima ajustable
                    ),
                    */
                    //height: MediaQuery.of(context).size.height -400, // Ajusta este valor según sea necesario
                    

                    child: ListView.builder(
                      shrinkWrap: true,
                      physics: NeverScrollableScrollPhysics(),
                      itemCount: _planificacionesRenglones.length,
                      itemBuilder: (BuildContext context, int index) {
                        final clientePlanificado = _planificacionesRenglones[index];

                        return GestureDetector(
                          onTap: () {
                            setState(() {
                              for (PlanificacionRenglon planificacionesRenglones in _planificacionesRenglones){
                                planificacionesRenglones.visibilidadBoton=false;
                              }
                              clientePlanificado.visibilidadBoton=true;
                            });
                          },
                          child: Padding(
                          //return Padding(
                            padding: const EdgeInsets.only(top: 0.0, bottom: .0, left: 0, right: 0),
                            child: Column(
                              children: [
                                /*
                                Dismissible(
                                  key: Key(clientePlanificado.codigoCliente.toString()),
                                  direction: DismissDirection.endToStart,
                                  background: Container(
                                    alignment: Alignment.centerRight,
                                    color: Color.fromARGB(255, 235, 89, 78),
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 8),
                                      child: Icon(
                                        Icons.delete,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                  onDismissed: (direction) {
                                    setState(() {
                                      _clientes.removeAt(index);
                                    });
                                  },
                                */
                                  //child: ListTile(
                                ListTile(                                  
                                  title: 
                                  clientePlanificado.visibilidadBoton
                                  ?
                                  Card(
                                    //color: Color(0xCCE30613),
                                    elevation: 8.0, // Elevación del Card
                                    child: Padding(
                                      padding: EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                flex: 8,
                                                child: ExpandableText(
                                                  clientePlanificado.nombreCliente,
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  maxLines: 3, // Número de líneas a mostrar inicialmente
                                                  expandText: 'Ver más', // Texto del botón para expandir
                                                  collapseText: 'Ver menos', // Texto del botón para colapsar (opcional)
                                                  linkColor: Color(0xCCE30613), //Colors.red,
                                                  collapseOnTextTap: true,
                                                  expandOnTextTap: true,
                                                  
                                                ),
                                              ),
                                              Expanded(
                                                flex: 3,
                                                child: Text(
                                                  //'${clienteLista.estatus}',
                                                  //clienteLista.estatus == 'A' ? 'ACTIVO ' : 'VENCIDO ',
                                                  clientePlanificado.estatus == 'S'
                                                    ? 'VENCIDO'
                                                    : clientePlanificado.proximoVencerTyG <= 7  && clientePlanificado.saldoMonedaTotalTyG>0
                                                      ? 'POR VENCERSE'
                                                      : 'ACTIVO',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    //fontWeight: FontWeight.bold,
                                                    color: clientePlanificado.estatus == 'S'
                                                          ? Colors.red
                                                          : clientePlanificado.proximoVencerTyG <= 7  && clientePlanificado.saldoMonedaTotalTyG>0
                                                            ? Color(0xFFFFA500)
                                                            : Colors.green,
                                                  ),
                                                  textAlign: TextAlign.end,
                                                ),
                                              ),
                                            ]
                                          ),
                                          
                                          SizedBox(height: 4),
                                          
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Expanded(
                                                flex: 3,
                                                child: Text(
                                                  'Dirección: ',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    //fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 10,
                                                child: ExpandableText(
                                                  clientePlanificado.direccion,
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    //fontWeight: FontWeight.bold,
                                                  ),
                                                  maxLines: 2, // Número de líneas a mostrar inicialmente
                                                  expandText: 'Ver más', // Texto del botón para expandir
                                                  collapseText: 'Ver menos', // Texto del botón para colapsar (opcional)
                                                  linkColor: Color(0xCCE30613), //Colors.red,
                                                  collapseOnTextTap: true,
                                                  expandOnTextTap: true,
                                                  
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 4),
                                          Row(children: [
                                              Expanded(
                                                flex: 3,
                                                child: Text(
                                                  'Teléfono(s): ',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    //fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 10,
                                                child: Text(
                                                  '${clientePlanificado.telefonos}',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 6),
                                          Text(
                                                      //'Nombrsse',
                                                      ' ',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                      textAlign: TextAlign.left,
                                                      overflow: TextOverflow.clip,
                                                    ),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                flex: 9,
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Text(
                                                      //'Nombrsse',
                                                      'Toresca: ',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                      textAlign: TextAlign.left,
                                                      overflow: TextOverflow.clip,
                                                    ),
                                                    Icon(
                                                      Icons.arrow_forward, // Icono de flecha hacia adelante
                                                      size: 18,
                                                      color: Color.fromARGB(206, 0, 0, 0),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                flex: 3,
                                                child: Container(
                                                  child: Text(
                                                    //'${clientePlanificado.saldo}',
                                                    '${formatter.format(clientePlanificado.saldoMonedaTotalT)}',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      //fontWeight: FontWeight.bold,
                                                    ),
                                                    textAlign: TextAlign.right,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 3,
                                                child: Container(
                                                  child: Text(
                                                    //'${clientePlanificado.vencido}',
                                                    '${formatter.format(clientePlanificado.saldoMonedaVencidoT)}',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      //fontWeight: FontWeight.bold,
                                                    ),
                                                    textAlign: TextAlign.right,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 3,
                                                child: Container(
                                                  child: Text(
                                                    '    ${clientePlanificado.proximoVencerT}',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.bold,
                                                      color: clientePlanificado.proximoVencerT < 0
                                                        ? Colors.red
                                                        : clientePlanificado.proximoVencerT <= 7 && clientePlanificado.saldoMonedaTotalT>0
                                                          ? Color(0xFFFFA500)
                                                          : Colors.green,
                                                    ),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(
                                            height: 3,
                                          ),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                flex: 9,
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Text(
                                                      //'Nombrsse',
                                                      'Grupo: ',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                      textAlign: TextAlign.left,
                                                      overflow: TextOverflow.clip,
                                                    ),
                                                    Icon(
                                                      Icons.arrow_forward, // Icono de flecha hacia adelante
                                                      size: 18,
                                                      color: Color.fromARGB(206, 0, 0, 0),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                flex: 3,
                                                child: Container(
                                                  child: Text(
                                                    //'${clientePlanificado.saldo}',
                                                    '${formatter.format(clientePlanificado.saldoMonedaTotalG)}',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      //fontWeight: FontWeight.bold,
                                                    ),
                                                    textAlign: TextAlign.right,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 3,
                                                child: Container(
                                                  child: Text(
                                                    //'${clientePlanificado.vencido}',
                                                    '${formatter.format(clientePlanificado.saldoMonedaVencidoG)}',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      //fontWeight: FontWeight.bold,
                                                    ),
                                                    textAlign: TextAlign.right,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 3,
                                                child: Container(
                                                  child: Text(
                                                    '    ${clientePlanificado.proximoVencerG}',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.bold,
                                                      color: clientePlanificado.proximoVencerG < 0
                                                        ? Colors.red
                                                        : clientePlanificado.proximoVencerG <= 7 && clientePlanificado.saldoMonedaTotalG>0
                                                          ? Color(0xFFFFA500)
                                                          : Colors.green,
                                                    ),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          Divider(
                                            height: 4,
                                            color: Colors.grey,
                                          ),
                                          /*
                                          SizedBox(
                                            height: 3,
                                          ),
                                          */
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                flex: 9,
                                                child: Row(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Text(
                                                      //'Nombrsse',
                                                      'Total: ',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                      textAlign: TextAlign.left,
                                                      overflow: TextOverflow.clip,
                                                    ),
                                                    Icon(
                                                      Icons.arrow_forward, // Icono de flecha hacia adelante
                                                      size: 18,
                                                      color: Color.fromARGB(206, 0, 0, 0),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                flex: 3,
                                                child: Container(
                                                  child: Text(
                                                    //'${clientePlanificado.saldo}',
                                                    '${formatter.format(clientePlanificado.saldoMonedaTotalTyG)}',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      //fontWeight: FontWeight.bold,
                                                    ),
                                                    textAlign: TextAlign.right,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 3,
                                                child: Container(
                                                  child: Text(
                                                    //'${clientePlanificado.vencido}',
                                                    '${formatter.format(clientePlanificado.saldoMonedaVencidoTyG)}',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      //fontWeight: FontWeight.bold,
                                                    ),
                                                    textAlign: TextAlign.right,
                                                  ),
                                                ),
                                              ),
                                              Expanded(
                                                flex: 3,
                                                child: Container(
                                                  child: Text(
                                                    '    ${clientePlanificado.proximoVencerTyG}',
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.bold,
                                                      color: clientePlanificado.proximoVencerTyG < 0
                                                        ? Colors.red
                                                        : clientePlanificado.proximoVencerTyG <= 7 && clientePlanificado.saldoMonedaTotalTyG>0
                                                          ? Color(0xFFFFA500)
                                                          : Colors.green,
                                                    ),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 10),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            crossAxisAlignment: CrossAxisAlignment.center,
                                            children: [
                                              Expanded(
                                                flex: 1,
                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Text(
                                                      //'Nombrsse',
                                                      'Ultimo Pago',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                      textAlign: TextAlign.center,
                                                      overflow: TextOverflow.clip,
                                                    ),
                                                    Text(
                                                      //'Nombrsse',
                                                      '${DateFormat('dd/MM/yyyy').format(DateTime.parse(clientePlanificado.ultimoPago))}',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        //fontWeight: FontWeight.bold,
                                                      ),
                                                      textAlign: TextAlign.center,
                                                      overflow: TextOverflow.clip,
                                                    ),
                                                    SizedBox(
                                                      height: 6,
                                                    ),
                                                    clientePlanificado.cobranza==1
                                                    ?
                                                    Icon(
                                                      Icons.check_circle,
                                                      color: Colors.green,
                                                      size: 35.0,
                                                    )
                                                    :
                                                    Icon(
                                                      Icons.cancel,
                                                      color: Colors.red,
                                                      size: 35.0,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                flex: 1,
                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Text(
                                                      //'Nombrsse',
                                                      'Ultimo Pedido',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                      textAlign: TextAlign.center,
                                                      overflow: TextOverflow.clip,
                                                    ),
                                                    Text(
                                                      //'Nombrsse',
                                                      '${DateFormat('dd/MM/yyyy').format(DateTime.parse(clientePlanificado.ultimoPedido))}',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        //fontWeight: FontWeight.bold,
                                                      ),
                                                      textAlign: TextAlign.center,
                                                      overflow: TextOverflow.clip,
                                                    ),
                                                    SizedBox(
                                                      height: 6,
                                                    ),
                                                    clientePlanificado.venta==1
                                                    ?
                                                    Icon(
                                                      Icons.check_circle,
                                                      color: Colors.green,
                                                      size: 35.0,
                                                    )
                                                    :
                                                    Icon(
                                                      Icons.cancel,
                                                      color: Colors.red,
                                                      size: 35.0,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              Expanded(
                                                flex: 1,
                                                child: Column(
                                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                  children: [
                                                    Text(
                                                      //'Nombrsse',
                                                      'Ultima Visita',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                      textAlign: TextAlign.center,
                                                      overflow: TextOverflow.clip,
                                                    ),
                                                    Text(
                                                      //'Nombrsse',
                                                      clientePlanificado.cobranza==1
                                                      ?
                                                        '${DateFormat('dd/MM/yyyy').format(DateTime.parse(clientePlanificado.ultimoPago))}'
                                                      :
                                                        clientePlanificado.venta==1           
                                                        ?
                                                          '${DateFormat('dd/MM/yyyy').format(DateTime.parse(clientePlanificado.ultimoPedido))}'
                                                        :
                                                          '${DateFormat('dd/MM/yyyy').format(DateTime.parse(clientePlanificado.ultimaVisita))}',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        //fontWeight: FontWeight.bold,
                                                      ),
                                                      textAlign: TextAlign.center,
                                                      overflow: TextOverflow.clip,
                                                    ),
                                                    SizedBox(
                                                      height: 6,
                                                    ),
                                                    clientePlanificado.cobranza==1 || clientePlanificado.venta==1
                                                    ?
                                                    Icon(
                                                      Icons.check_circle,
                                                      color: Colors.green,
                                                      size: 35.0,
                                                    )
                                                    :
                                                    Icon(
                                                      Icons.cancel,
                                                      color: Colors.red,
                                                      size: 35.0,
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 4),
                                          Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              Expanded(
                                                flex: 5,
                                                child: 
                                                Container(
                                                  decoration: BoxDecoration(
                                                    color: Colors.white, // Fondo blanco
                                                    borderRadius: BorderRadius.circular(8.0),
                                                    border: Border.all(
                                                      color: Color.fromARGB(131, 227, 6, 21), // Color del borde rojo
                                                      width: 1.0,
                                                    ),
                                                  ),
                                                  padding: EdgeInsets.symmetric(vertical: 3, horizontal: 6),
                                                  child:
                                                  //widget.usuarioSelected.rol=='Vendedor'
                                                  widget.usuarioSelected.codigoVendedor==widget.planificacionSelect.vendedor
                                                  //widget.usuarioSelected.rol=='Gerente'
                                                  ?
                                                  TextField(
                                                    controller: clientePlanificado.comentarioCausaController,
                                                    decoration: InputDecoration(
                                                      labelText: 'Comentario',
                                                      labelStyle: TextStyle(
                                                        color: Colors.grey, 
                                                        fontSize: 13,
                                                      ),
                                                      border: InputBorder.none, // Elimina el borde por defecto del TextField
                                                      focusedBorder: InputBorder.none,
                                                      counterText: '', // Oculta el contador de caracteres
                                                      /*
                                                      UnderlineInputBorder(
                                                        //borderRadius: BorderRadius.circular(8.0),
                                                        borderSide: BorderSide(color: Color(0xCCE30613)),
                                                      ),
                                                      */
                                                    ),
                                                    maxLength: 2000,
                                                    maxLines: null,
                                                  )
                                                  :
                                                  Row(
                                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      /*
                                                      SizedBox(
                                                        width: 6,
                                                      ),
                                                      */    
                                                      Expanded(
                                                        flex: 4,
                                                        child: Text(
                                                          'Comentario: ',
                                                          style: TextStyle(
                                                            fontSize: 13,
                                                            fontWeight: FontWeight.bold,
                                                          ),
                                                        ),
                                                      ),
                                                      Expanded(
                                                        flex: 10,
                                                        child: ExpandableText(
                                                          clientePlanificado.comentario,
                                                          style: TextStyle(
                                                            fontSize: 13,
                                                            //fontWeight: FontWeight.bold,
                                                          ),
                                                          maxLines: 2, // Número de líneas a mostrar inicialmente
                                                          expandText: 'Ver más', // Texto del botón para expandir
                                                          collapseText: 'Ver menos', // Texto del botón para colapsar (opcional)
                                                          linkColor: Color(0xCCE30613), //Colors.red,
                                                          collapseOnTextTap: true,
                                                          expandOnTextTap: true,
                                                        ),
                                                      ),
                                                    ],
                                                  ),                                         
                                                ),
                                              ),
                                              SizedBox(width: 6),
                                              Expanded(
                                                flex: 1,
                                                child: 
                                                Column(
                                                  mainAxisAlignment: MainAxisAlignment.center,
                                                  crossAxisAlignment: CrossAxisAlignment.center,
                                                  children: [
                                                    widget.usuarioSelected.codigoVendedor==widget.planificacionSelect.vendedor
                                                    //widget.usuarioSelected.rol=='Gerente'
                                                    ?
                                                    Container(
                                                      height: 38,
                                                      child: 
                                                      
                                                      clientePlanificado.tieneUbicacion=='NO'
                                                      ?
                                                      FloatingActionButton(
                                                        onPressed: () => _guardarLocation(clientePlanificado),
                                                        child: Icon(
                                                          Icons.share_location_rounded,
                                                          color: Colors.black, 
                                                          size: 35, 
                                                        ),
                                                        backgroundColor: Colors.white,
                                                      )
                                                      :
                                                      Icon(
                                                        Icons.location_on_rounded,
                                                        color: Colors.green,
                                                        size: 35.0,
                                                      ),

                                                    )
                                                    :
                                                    Container(
                                                      height: 38,
                                                      child: 
                                                      
                                                      clientePlanificado.tieneUbicacion=='NO'
                                                      ?
                                                      Icon(
                                                        Icons.wrong_location_rounded,
                                                        color: Colors.red,
                                                        size: 35.0,
                                                      )
                                                      :
                                                      Icon(
                                                        Icons.location_on_rounded,
                                                        color: Colors.green,
                                                        size: 35.0,
                                                      ),

                                                    ),
                                                    SizedBox(
                                                      height: 4,
                                                    ),
                                                    Text(
                                                      'GPS',
                                                      style: TextStyle(
                                                        fontSize: 14,
                                                        fontWeight: FontWeight.bold,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                          SizedBox(height: 6),
                                        ],
                                      ),
                                    ),
                                  )
                                  :
                                  Column(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        children: [
                                          SizedBox(
                                            width: 4,
                                          ),
                                          Expanded(
                                            flex: 9,
                                            child: ExpandableText(
                                              clientePlanificado.nombreCliente,
                                              style: TextStyle(
                                                fontSize: 14,
                                              ),
                                              maxLines: 3, // Número de líneas a mostrar inicialmente
                                              expandText: 'Ver más', // Texto del botón para expandir
                                              collapseText: 'Ver menos', // Texto del botón para colapsar (opcional)
                                              linkColor: Color(0xCCE30613), //Colors.red,
                                              collapseOnTextTap: true,
                                              expandOnTextTap: true,
                                              
                                            ),
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: Text(
                                              '${formatter.format(clientePlanificado.saldoMonedaTotalTyG)}',
                                              style: TextStyle(
                                                fontSize: 14,
                                              ),
                                              textAlign: TextAlign.right,
                                            ),
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: Text(
                                              '${formatter.format(clientePlanificado.saldoMonedaVencidoTyG)}',
                                              style: TextStyle(
                                                fontSize: 14,
                                              ),
                                              textAlign: TextAlign.right,
                                            ),
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: Text(
                                              '${clientePlanificado.proximoVencerTyG}',
                                              style: TextStyle(
                                                fontSize: 14,
                                                color: clientePlanificado.proximoVencerTyG < 0
                                                  ? Colors.red
                                                  : clientePlanificado.proximoVencerTyG <= 7  && clientePlanificado.saldoMonedaTotalTyG>0
                                                    ? Color(0xFFFFA500)
                                                    : Colors.green,
                                              ),
                                              textAlign: TextAlign.center,
                                            ),
                                          ),  
                                          SizedBox(
                                            width: 4,
                                          ),                                    
                                        ],
                                      ),
                                      SizedBox(
                                        height: 6,
                                      ),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Expanded(
                                            flex: 1,
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  //'Nombrsse',
                                                  'Ultimo Pago',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                  overflow: TextOverflow.clip,
                                                ),
                                                Text(
                                                  //'Nombrsse',
                                                  '${DateFormat('dd/MM/yyyy').format(DateTime.parse(clientePlanificado.ultimoPago))}',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    //fontWeight: FontWeight.bold,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                  overflow: TextOverflow.clip,
                                                ),
                                                SizedBox(
                                                  height: 6,
                                                ),
                                                clientePlanificado.cobranza==1
                                                ?
                                                Icon(
                                                  Icons.check_circle,
                                                  color: Colors.green,
                                                  size: 20.0,
                                                )
                                                :
                                                Icon(
                                                  Icons.cancel,
                                                  color: Colors.red,
                                                  size: 20.0,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            flex: 1,
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  //'Nombrsse',
                                                  'Ultimo Pedido',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                  overflow: TextOverflow.clip,
                                                ),
                                                Text(
                                                  //'Nombrsse',
                                                  '${DateFormat('dd/MM/yyyy').format(DateTime.parse(clientePlanificado.ultimoPedido))}',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    //fontWeight: FontWeight.bold,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                  overflow: TextOverflow.clip,
                                                ),
                                                SizedBox(
                                                  height: 6,
                                                ),
                                                clientePlanificado.venta==1
                                                ?
                                                Icon(
                                                  Icons.check_circle,
                                                  color: Colors.green,
                                                  size: 20.0,
                                                )
                                                :
                                                Icon(
                                                  Icons.cancel,
                                                  color: Colors.red,
                                                  size: 20.0,
                                                ),
                                              ],
                                            ),
                                          ),
                                          Expanded(
                                            flex: 1,
                                            child: Column(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              children: [
                                                Text(
                                                  //'Nombrsse',
                                                  'Ultima Visita',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                  overflow: TextOverflow.clip,
                                                ),
                                                Text(
                                                  //'Nombrsse',
                                                  clientePlanificado.cobranza==1
                                                  ?
                                                    '${DateFormat('dd/MM/yyyy').format(DateTime.parse(clientePlanificado.ultimoPago))}'
                                                  :
                                                    clientePlanificado.venta==1           
                                                    ?
                                                      '${DateFormat('dd/MM/yyyy').format(DateTime.parse(clientePlanificado.ultimoPedido))}'
                                                    :
                                                      '${DateFormat('dd/MM/yyyy').format(DateTime.parse(clientePlanificado.ultimaVisita))}',
                                                  style: TextStyle(
                                                    fontSize: 14,
                                                    //fontWeight: FontWeight.bold,
                                                  ),
                                                  textAlign: TextAlign.center,
                                                  overflow: TextOverflow.clip,
                                                ),
                                                SizedBox(
                                                  height: 6,
                                                ),
                                                clientePlanificado.cobranza==1 || clientePlanificado.venta==1
                                                ?
                                                Icon(
                                                  Icons.check_circle,
                                                  color: Colors.green,
                                                  size: 20.0,
                                                )
                                                :
                                                Icon(
                                                  Icons.cancel,
                                                  color: Colors.red,
                                                  size: 20.0,
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                      SizedBox(
                                        height: 4,
                                      ),
                                      Row(
                                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          SizedBox(
                                            width: 6,
                                          ),    
                                          Expanded(
                                            flex: 4,
                                            child: Text(
                                              'Comentario: ',
                                              style: TextStyle(
                                                fontSize: 13,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                          ),
                                          Expanded(
                                            flex: 10,
                                            child: ExpandableText(
                                              clientePlanificado.comentario,
                                              style: TextStyle(
                                                fontSize: 13,
                                                //fontWeight: FontWeight.bold,
                                              ),
                                              maxLines: 2, // Número de líneas a mostrar inicialmente
                                              expandText: 'Ver más', // Texto del botón para expandir
                                              collapseText: 'Ver menos', // Texto del botón para colapsar (opcional)
                                              linkColor: Color(0xCCE30613), //Colors.red,
                                              collapseOnTextTap: true,
                                              expandOnTextTap: true,
                                            ),
                                          ),
                                          Expanded(
                                            flex: 3,
                                            child: Row(
                                              children: [
                                                Text(
                                                  'GPS: ',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                                clientePlanificado.tieneUbicacion=='NO'
                                                ?
                                                Icon(
                                                  Icons.wrong_location_rounded,
                                                  color: Colors.red,
                                                  size: 20,
                                                )
                                                :
                                                Icon(
                                                  Icons.location_on_rounded,
                                                  color: Colors.green,
                                                  size: 20,
                                                ),
                                              ]                                       
                                            ),
                                          ),
                                          SizedBox(
                                            width: 4,
                                          ),    
                                        ],
                                      ),
                                      SizedBox(
                                        height: 6,
                                      ),
                                    ],
                                  ),
                                  subtitle: Divider(
                                    height: 4,
                                    color: Colors.grey,
                                  ),
                                ),
                                
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                  
                  Container(
                    height: 40,
                    child: FloatingActionButton(
                      onPressed: () => _seleccionarCliente(),
                      child: Icon(Icons.add),
                      backgroundColor: Colors.black,
                    ),
                  ),
                  SizedBox(
                    height: 8,    
                  ),
                  
                ],
              ),
            ),
          ),
          Positioned(
            bottom: 8, // Ajusta según tus necesidades
            //left: 20, // Ajusta según tus necesidades
            right: 0, // Ajusta según tus necesidades
            child: Container(
                height: 40,
                child: FloatingActionButton(
                onPressed: () => _guardarComentarios(),
                child: Icon(Icons.save),
                backgroundColor: Colors.black,
              ),
            ),
            /*
            ElevatedButton(
              onPressed: _seleccionarCliente,
              style: ButtonStyle(
                backgroundColor: MaterialStateProperty.all<Color>(Colors.black),
              ),
              child: Text('Agregar Cliente'),
            ),
            */
          ),
          
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        //color: Color.fromARGB(66, 243, 33, 33), // Cambia el color según tus necesidades
        color: Colors.grey[200],
        elevation: 4,
        child: Padding(
          //padding: const EdgeInsets.all(16.0),
          padding: const EdgeInsets.only(top: 0.0, bottom: .0, left: 16.0, right: 16.0),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Divider(
                height: 2,
                color: Colors.black,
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
                          '${widget.planificacionSelect.cantidadClientes}',
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '${widget.planificacionSelect.ventas}',
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        //SizedBox(height: 1),
                        Text(
                          '${widget.planificacionSelect.cobranzas}',
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        //SizedBox(height: 1),
                        Text(
                          '${widget.planificacionSelect.atendidos}',
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),

                        Text(
                          '${widget.planificacionSelect.totales}',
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
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '',
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 4),
                        Text(
                          '${(widget.planificacionSelect.ventas*100/widget.planificacionSelect.cantidadClientes).toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.right,
                        ),
                        //SizedBox(height: 2),
                        Text(
                          '${(widget.planificacionSelect.cobranzas*100/widget.planificacionSelect.cantidadClientes).toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 16,
                          ),
                          textAlign: TextAlign.right,
                        ),
                        Text(
                          '${(widget.planificacionSelect.atendidos*100/widget.planificacionSelect.cantidadClientes).toStringAsFixed(0)}%',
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
                          '${(widget.planificacionSelect.totales*100/widget.planificacionSelect.cantidadClientes).toStringAsFixed(0)}%',
                          style: TextStyle(
                            fontSize: 25,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              widget.planificacionSelect.indicadorEfectividad == 0
                                ? Icons.drag_handle
                                : widget.planificacionSelect.indicadorEfectividad > 0
                                  ? Icons.arrow_drop_up_rounded
                                  : Icons.arrow_drop_down_rounded,

                              color: widget.planificacionSelect.indicadorEfectividad == 0
                                ? Colors.grey
                                : widget.planificacionSelect.indicadorEfectividad > 0
                                  ? Colors.green
                                  : Colors.red,
                              size: 30,
                              //size: 18,
                              
                            ),
                            Text(
                              '${widget.planificacionSelect.indicadorEfectividad>0 ? '+' : ''}${(widget.planificacionSelect.indicadorEfectividad).toStringAsFixed(0)}%',
                              style: TextStyle(
                                fontSize: 13,
                                color: widget.planificacionSelect.indicadorEfectividad == 0
                                  ? Colors.grey
                                  : widget.planificacionSelect.indicadorEfectividad > 0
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
              SizedBox(height: 10),
            ],
          ),
        ),
      ),
     
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildActPlanificacionList(),
    );
  }
}
