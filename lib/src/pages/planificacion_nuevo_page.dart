import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:flutter_datetime_picker/flutter_datetime_picker.dart'; // Importa el paquete
import 'class/pedidoclass.dart'; // Importa la clase Pedido desde el archivo pedidoclass.dart
import 'package:expandable_text/expandable_text.dart';
import 'class/usuario.dart'; // Importa la clase Usuario desde el archivo pedidoclass.dart
import 'class/cliente.dart'; // Importa la clase Usuario desde el archivo pedidoclass.dart
import '../pages/clientes_page_pedido.dart';
import 'database_local.dart';


class NuevaPlanificacionPage extends StatelessWidget {
  final Usuario usuarioSelected;

  NuevaPlanificacionPage({required this.usuarioSelected});  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xCCE30613), // Cambia el color de la AppBarbackgroundColor: Color(0xCCE30613), // Cambia el color de la AppBar
        title: Text(
          'Crear Nueva Planificación'
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(15),
          ),
        ),
      ),
      body: NuevaPlanificacionList(usuarioSelected: usuarioSelected),
    );
  }
}

class NuevaPlanificacionList extends StatefulWidget {
  final Usuario usuarioSelected;

  NuevaPlanificacionList({required this.usuarioSelected});
  @override
  _NuevaPlanificacionListState createState() => _NuevaPlanificacionListState();
}

class _NuevaPlanificacionListState extends State<NuevaPlanificacionList> {
  //List<dynamic> _pedidosRenglones = [];
  TextEditingController _dateController = TextEditingController();
  TextEditingController _comentarioController = TextEditingController();
  final FocusNode _comentarioFocusNode = FocusNode(); // FocusNode para el campo de texto
  List<Cliente> _clientes = [];
  final ScrollController _scrollController = ScrollController(); // ScrollController para el ListView
  List<Map<String, dynamic>> renglonesLista = [];
  DatabaseHelper _databaseHelper = DatabaseHelper();

  @override
  void initState() {
    super.initState();
    //_dateController.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
    _comentarioController.text = '';
  }

  @override
  void dispose() {
    _dateController.dispose();
    _scrollController.dispose();
    super.dispose();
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
        /*
        Cliente cliente = Cliente(
          codigoCliente: clienteSeleccionado.codigoCliente,
          nombre: clienteSeleccionado.nombre,
          nombreBusqueda: clienteSeleccionado.nombreBusqueda,
          razonSocial: clienteSeleccionado.razonSocial,
          direccion: clienteSeleccionado.direccion,
          diasVisita: clienteSeleccionado.diasVisita,
          telefonos: clienteSeleccionado.telefonos,
          limiteCredito: clienteSeleccionado.limiteCredito,
          saldoMonedaTotal: clienteSeleccionado.saldoMonedaTotal,
          saldoMonedaVencido: clienteSeleccionado.saldoMonedaVencido,
          ultimoPago: clienteSeleccionado.ultimoPago,
          proximoVencer: clienteSeleccionado.proximoVencer,
          estatus: clienteSeleccionado.estatus,
        );
        */

        setState(() {
          _clientes.add(clienteSeleccionado);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            _scrollController.animateTo(
              _scrollController.position.maxScrollExtent,
              duration: Duration(milliseconds: 300),
              curve: Curves.easeOut,
            );
          });
        });

        // Desplaza la lista al final después de agregar un cliente
        WidgetsBinding.instance.addPostFrameCallback((_) {
          _scrollController.animateTo(
            _scrollController.position.maxScrollExtent,
            duration: Duration(milliseconds: 300),
            curve: Curves.easeOut,
          );
        });
      }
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

  void llamarLimpiarPedido() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Cancelar envío'),
          content: Text('¿Estás seguro de que deseas cancelar la planificación?'),
          actions: [
            TextButton(
              child: Text('No',
                style: TextStyle(color: Colors.red),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                });
              },
            ),
            TextButton(
              child: Text('Si',
                style: TextStyle(color: Colors.red),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  limpiarPedido();
                });
              },
            ),
          ],
        );
      },
    );
  }

  Future<void> enviarPlanificacion() async {
    /*
    setState(() {
      _isSending = true; // Cambia el estado a "enviando"
    });
    */

    if (_dateController.text=='') {
      showDialog(
        context: context,
        barrierDismissible: false, // Evitar que el usuario cierre el diálogo haciendo clic fuera de él
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Fecha'),
            content: Text('Seleccione una fecha por favor'),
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
      return;
    }

    if (_clientes.length == 0) {
      showDialog(
        context: context,
        barrierDismissible: false, // Evitar que el usuario cierre el diálogo haciendo clic fuera de él
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Clientes'),
            content: Text('No ha seleccionado ningun cliente'),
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
      return;
    }

    // Enviar el grupo de renglones
    bool hayInternet = await _databaseHelper.checkInternetConnectivity();
    // String numeroPedidoApiOrEsp;

    if (hayInternet) {

      //final numeroPedido = "AS-"+await _fetchContador();
      final numeroPlanificacion = '${formatDate(_dateController)}-${widget.usuarioSelected.codigoVendedor}';
      //final numeroPlanificacion = '${DateTime.parse(_dateController.text)} - ${widget.usuarioSelected.codigoVendedor}';
      //print(' -${_dateController.text}a -- -- - - --' );
      
      int indice = 1;
      for (Cliente cliente in _clientes) {
        final planificacionRenglon = {
          'numero': numeroPlanificacion,
          'codigoCliente': cliente.codigoCliente,
          'indice': indice,
        };

        renglonesLista.add(planificacionRenglon);
        indice++;
      }

      final planificacion = {
        'numero': numeroPlanificacion,
        'fecha': formatDate2(_dateController),
        'vendedor': widget.usuarioSelected.codigoVendedor,
        'comentario': _comentarioController.text,
        'usuario': widget.usuarioSelected.usuario,
        'renglones': renglonesLista,
      };
      
      try {
        final response = await http.post(
          Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/CrearPlanificacion'),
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
                title: Text('Planificaciçon'),
                content: Text('Se ha creado correctamente: ${numeroPedidoEnviado}'),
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
          if (response.statusCode == 409) {
            // Error al enviar el pedido
            showDialog(
              context: context,
              barrierDismissible: false, // Evitar que el usuario cierre el diálogo haciendo clic fuera de él
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text('Error'),
                  content: Text('La planificación para el dia ${_dateController.text} ya existe'),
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
        }
      } catch (e) {
        final numeroPedido = "ESP-${await DatabaseHelper().getContadores('ESP')}";
        await DatabaseHelper().updateContador('ESP');

        print('entro a guardar');

        /*
        showDialog(
          context: context,
          barrierDismissible: false, // Evitar que el usuario cierre el diálogo haciendo clic fuera de él
          builder: (BuildContext context) {
            return AlertDialog(
              //title: Text('Sin Conexión'),
              title: Text(operacion == 'ENVIAR' ? 'Sin Conexión' : 'Guardado'),
              content: Text('El pedido: $numeroPedido, se ha guardado en espera'),
              actions: [
                TextButton(
                  child: Text('OK',
                    style: TextStyle(color: Colors.red),
                  ),
                  onPressed: () {
                    Navigator.of(context).pop();
                    setState(() {
                      _isSending = false; // Cambia el estado a "no enviando"
                    });
                  },
                ),
              ],
            );
          },
        );
        */
      }
    } 

    //limpiarPedido();
  }

  Widget _buildNuevaPlanificacionList() {
    return Scaffold(
      body: Stack(
        children: [
          SingleChildScrollView(
            controller: _scrollController, // Asigna el ScrollController al ListView
            child: Column(
              children: [
                Padding(
                  padding: EdgeInsets.only(left: 16, top: 2, right: 16, bottom: 2),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            flex: 12,
                            child: Text(
                              'Fecha: ',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                              textAlign: TextAlign.left,
                            ),
                          ),
                          Expanded(
                            flex: 5,
                            child: TextFormField(
                              controller: _dateController,
                              decoration: InputDecoration(
                                hintText: 'Seleccionar',
                                hintStyle: TextStyle(
                                  color: Colors.redAccent,
                                  fontSize: 16,
                                ),
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                              ),
                              style: TextStyle(
                                color: Colors.black,
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.right,
                              readOnly: true,
                              onTap: () => _selectDate(context),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 2,
                            child: Text(
                              'Vendedor:  ',
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Expanded(
                            flex: 6,
                            child: Text(
                              widget.usuarioSelected.nombreCompleto,
                              style: TextStyle(
                                fontSize: 16,
                              ),
                              textAlign: TextAlign.right,
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 6),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Descripción: ',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          Expanded(
                            child: TextField(
                              controller: _comentarioController,
                              focusNode: _comentarioFocusNode,
                              decoration: InputDecoration(
                                filled: true,
                                fillColor: Colors.grey[150],
                                enabledBorder: InputBorder.none,
                                focusedBorder: InputBorder.none,
                                counterText: '',
                                isDense: true,
                              ),
                              maxLength: 500,
                              maxLines: null,
                              textAlign: TextAlign.right,
                              style: TextStyle(
                                fontSize: 16.0,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            flex: 7,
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
                        ],
                      ),
                      SizedBox(
                        height: 4,
                      ),
                      Divider(height: 1, color: Colors.black),
                    ],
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
                    itemCount: _clientes.length,
                    itemBuilder: (BuildContext context, int index) {
                      final cliente = _clientes[index];
                      return Padding(
                        padding: const EdgeInsets.only(top: 0.0, bottom: .0, left: 0, right: 0),
                        child: Column(
                          children: [
                            Dismissible(
                              key: Key(cliente.codigoCliente.toString()),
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
                              child: ListTile(
                                title: Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      flex: 7,
                                      child: ExpandableText(
                                        cliente.nombre,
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
                                        '${formatter.format(cliente.saldoMonedaTotal)}',
                                        style: TextStyle(
                                          fontSize: 14,
                                        ),
                                        textAlign: TextAlign.right,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        '${formatter.format(cliente.saldoMonedaVencido)}',
                                        style: TextStyle(
                                          fontSize: 14,
                                        ),
                                        textAlign: TextAlign.right,
                                      ),
                                    ),
                                    Expanded(
                                      flex: 3,
                                      child: Text(
                                        '${cliente.proximoVencer}',
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: cliente.proximoVencer < 0
                                            ? Colors.red
                                            : cliente.proximoVencer <= 7
                                              ? Color(0xFFFFA500)
                                              : Colors.green,
                                        ),
                                        textAlign: TextAlign.center,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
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
          /*
          Positioned(
            bottom: 40, // Ajusta según tus necesidades
            //left: 20, // Ajusta según tus necesidades
            right: 20, // Ajusta según tus necesidades
            child: Container(
                height: 40,
                child: FloatingActionButton(
                onPressed: () => _seleccionarCliente(),
                child: Icon(Icons.add),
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
          */
        ],
      ),
      bottomNavigationBar: BottomAppBar(
        //color: Color.fromARGB(66, 243, 33, 33), // Cambia el color según tus necesidades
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
              SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    flex: 7,
                    child: Text(
                      'Cantidad: ${_clientes.length}',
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
                        '${formatter.format(_calcularTotalSaldo())}',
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
                        '${formatter.format(_calcularTotalVencido())}',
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
                        //'${formatter.format(_calcularPromDias())}',
                        //'Prom.\n${_calcularPromDias().toStringAsFixed(0)}',
                        '${_calcularPromSaldoVencido().toStringAsFixed(2)} %',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),
                  ),
                ],
              ),
              SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      primary: Colors.red, // Establece el color de fondo del botón
                    ),
                    onPressed: llamarLimpiarPedido,
                    child: Text('Cancelar'),
                  ),
                  ElevatedButton(
                    //onPressed: _submitPedido('ENVIAR'),
                    onPressed: () => enviarPlanificacion(),
                    style: ButtonStyle(
                      backgroundColor: MaterialStateProperty.all<Color>(Colors.black), // Cambia el color de fondo
                    ),
                    child: Text(' Guardar '),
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
                ],
              ),
              SizedBox(height: 12),
            ],
          ),
        ),
      ),
     
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _buildNuevaPlanificacionList(),
    );
  }
}
