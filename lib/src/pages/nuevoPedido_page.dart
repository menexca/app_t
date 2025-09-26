import 'dart:convert';
import 'package:intl/intl.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:torescacentro/src/pages/class/pedidoclass.dart';
import 'dart:math';
import '../pages/clientes_page_pedido.dart';
import '../pages/productos_page_pedido.dart';
import 'class/usuario.dart'; // Importa la clase Usuario desde el archivo usuario.dart
import 'drawer_widget.dart'; // Importa el archivo drawer_widget.dart
import 'class/cliente.dart'; // Importa la clase Cliente desde el archivo cliente.dart
import 'class/producto.dart'; // Importa la clase Producto desde el archivo producto.dart
import 'class/pedido.dart'; // Importa la clase Pedido desde el archivo pedido.dart
import 'class/pedidorenglon.dart'; // Importa la clase PedidoRenglon desde el archivo pedidorenglon.dart
//import 'class/pedidoclass.dart'; // Importa la clase Pedido desde el archivo pedidoclass.dart

import 'database_local.dart';
import 'package:connectivity/connectivity.dart';
import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:flutter/foundation.dart' show kIsWeb;


class NuevoPedidoPage extends StatelessWidget {
  final List<String> opciones = ['Inicio', 'Clientes', 'Productos', 'Nuevo Pedido','Lista De Pedidos','Pedidos En Espera']; // Opciones del menú

  @override
  Widget build(BuildContext context) {
    //final selectedUsuario = ModalRoute.of(context)?.settings.arguments as Usuario;

    final dynamic args = ModalRoute.of(context)?.settings.arguments;

    final Usuario selectedUsuario;
    final String numeroPedidoEspera;
    
    if (args is Map<String, dynamic>) {
      selectedUsuario = args['usuario'] as Usuario;
      numeroPedidoEspera = args['pedido'] as String;
      // Accede a otros argumentos según sea necesario

      print('es un mapa');
      // Resto del código...
    } else {
      // Manejar el caso donde los argumentos no son del tipo esperado

      selectedUsuario = args as Usuario;
      /*
      selectedUsuario = Usuario(
        usuario: 'noEncontrado',
        contrasena: 'noEncontrado',
        nombreCompleto: 'noEncontrado',
        correoElectronico: 'noEncontrado',
        fechaRegistro: DateTime.parse('2000-01-01 00:00:00'),
        ultimoInicioSesion: DateTime.parse('2000-01-01 00:00:00'),
        rol: 'noEncontrado',
        estatus: 0,
        codigoVendedor: 'noEncontrado',
        fechaNacimiento: DateTime.parse('2000-01-01 00:00:00'),
        direccion: 'noEncontrado',
        numeroTelefono: 'noEncontrado',
        cedula: 'noEncontrado',
      );
      */

      numeroPedidoEspera = '';

      print('Error: Los argumentos no son del tipo esperado.');
    }
    //final Map<String, dynamic> args = ModalRoute.of(context)?.settings.arguments as Map<String, dynamic>;

    print(numeroPedidoEspera);
    // Accede a otros argumentos según sea necesario

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xCCE30613), // Cambia el color de la AppBar
        title: Text('Nuevo Pedido'),
        actions: [
          IconButton(
            icon: Image.asset('assets/images/ic_launcher.png'),
            onPressed: () {
              // Acción al presionar la imagen en la esquina derecha
            },
          ),
        ],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(15),
          ),
        ),
      ),      
      drawer: DrawerWidget(selectedUsuario: selectedUsuario), // Utiliza el DrawerWidget aquí
      body: NuevoPedidoSeccion(selectedUsuario: selectedUsuario, numeroPedidoEspera: numeroPedidoEspera)
    );
  }
}


class NuevoPedidoSeccion extends StatefulWidget {
  final Usuario selectedUsuario; // Agrega la variable selectedUsuario como parámetro
  final String numeroPedidoEspera;

  NuevoPedidoSeccion({required this.selectedUsuario, required this.numeroPedidoEspera}); // Constructor que recibe selectedUsuario

  @override
  _NuevoPedidoSeccionState createState() => _NuevoPedidoSeccionState();
}

class _NuevoPedidoSeccionState extends State<NuevoPedidoSeccion> {
  List<Articulo> _articulos = [];
  //Map<String, dynamic>? _clienteSeleccionado;
  Cliente? _clienteSeleccionado;
  bool _isSending = false; // Variable para controlar el estado de envío del pedido
  TextEditingController _comentarioController = TextEditingController();
  TextEditingController _diasCreditoController = TextEditingController();
  bool mostrarPrecioConIVA = true;
  DatabaseHelper _databaseHelper = DatabaseHelper();
  //List<TextEditingController> cantidadControllers = [];
  //List<TextEditingController> dsctoAdicControllers = [];
  TextEditingController descuentoController = TextEditingController();
  List<Map<String, dynamic>> renglonesLista = [];
  final ScrollController _scrollController = ScrollController(); // ScrollController para el ListView
  final FocusNode _comentarioFocusNode = FocusNode(); // FocusNode para el campo de texto
  final FocusNode _diasCreditoFocusNode = FocusNode(); // FocusNode para el campo de texto
  final FocusNode _descuentoFocusNode = FocusNode(); // FocusNode para el campo de texto
  

  @override
  void initState() {
    super.initState();
    _loadPedidoEsperadb(widget.numeroPedidoEspera);
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadPedidoEsperadb(String numeroPedido) async {
    bool hayPedidoEsperaTemp = await _databaseHelper.hayPedidosEsperaTemp();

    if (!numeroPedido.isEmpty) {
      PedidoEspera pedidoEspera = await _databaseHelper.getPedidosEspera(numeroPedido);
      List<PedidoRenglonEspera> pedidoRenglonEspera = await _databaseHelper.getPedidosRenglonesEspera(numeroPedido);
      Cliente clienteEspera = await _databaseHelper.getClienteEspecifico(pedidoEspera.codigoCliente);

      List<Articulo> articulos = [];

      for (PedidoRenglonEspera pedidoRenglon in pedidoRenglonEspera) {
        Articulo articulo = Articulo(
          codigoProducto: pedidoRenglon.codigoProducto,
          nombre: pedidoRenglon.nombreProducto,
          iva: pedidoRenglon.iva,
          cantidadxBulto: pedidoRenglon.cantidadxBulto,
          existencia: 9999999,
          pedidoVenta: 9999999,
          precioMoneda: pedidoRenglon.precioMoneda,
          precioMonedaA: pedidoRenglon.precioMoneda,
          precioMonedaB: pedidoRenglon.precioMoneda,
          precioMonedaC: pedidoRenglon.precioMoneda,
          precioMonedaD: pedidoRenglon.precioMoneda,
        );

        // Establecer el valor de cantidad según sea necesario
        articulo.cantidad = pedidoRenglon.cantidad;
        articulo.cantidadController.text = pedidoRenglon.cantidad.toStringAsFixed(0);
        articulo.totalRenglon = pedidoRenglon.totalRenglon;
        articulo.dsctoAdic = pedidoRenglon.dsctoAdic;
        articulo.dsctoAdicController.text = pedidoRenglon.dsctoAdic.toStringAsFixed(0);
        articulo.dsctoFinal = pedidoRenglon.descuento;
        articulo.almacen = pedidoRenglon.almacen;
        articulo.tarifa = pedidoRenglon.tarifa;
        articulo.totalRenglonWImp = pedidoRenglon.iva == 'A' ? roundDouble(pedidoRenglon.totalRenglon * 1.16,4) : pedidoRenglon.totalRenglon;

        articulos.add(articulo);
      }

      //double und;
      //double bto;

      setState(() {
        _articulos = articulos;
        _clienteSeleccionado = clienteEspera;
        _comentarioController.text = '';
        _comentarioController.text = pedidoEspera.comentario;
        descuentoController.text = pedidoEspera.descuentoGlobal.toStringAsFixed(0);
        Articulo._descuento = pedidoEspera.descuentoGlobal;
        _diasCreditoController.text = '';
        _diasCreditoController.text = '${pedidoEspera.diasCredito}';
      });

    } else if (hayPedidoEsperaTemp) {
      PedidoEspera pedidoEspera = await _databaseHelper.getPedidosEsperaTemp('TEMP');
      List<PedidoRenglonEspera> pedidoRenglonEspera = await _databaseHelper.getPedidosRenglonesEsperaTemp('TEMP');
      Cliente clienteEspera = await _databaseHelper.getClienteEspecifico(pedidoEspera.codigoCliente);

      List<Articulo> articulos = [];

      for (PedidoRenglonEspera pedidoRenglon in pedidoRenglonEspera) {
        Articulo articulo = Articulo(
          codigoProducto: pedidoRenglon.codigoProducto,
          nombre: pedidoRenglon.nombreProducto,
          iva: pedidoRenglon.iva,
          cantidadxBulto: pedidoRenglon.cantidadxBulto,
          existencia: 9999999,
          pedidoVenta: 9999999,
          precioMoneda: pedidoRenglon.precioMoneda,
          precioMonedaA: pedidoRenglon.precioMoneda,
          precioMonedaB: pedidoRenglon.precioMoneda,          
          precioMonedaC: pedidoRenglon.precioMoneda,
          precioMonedaD: pedidoRenglon.precioMoneda,
        );

        // Establecer el valor de cantidad según sea necesario
        articulo.cantidad = pedidoRenglon.cantidad;
        articulo.cantidadController.text = pedidoRenglon.cantidad.toStringAsFixed(0);
        articulo.totalRenglon = pedidoRenglon.totalRenglon;
        articulo.dsctoAdic = pedidoRenglon.dsctoAdic;
        articulo.dsctoAdicController.text = pedidoRenglon.dsctoAdic.toStringAsFixed(0);
        articulo.dsctoFinal = pedidoRenglon.descuento;
        articulo.almacen = pedidoRenglon.almacen;
        articulo.tarifa = pedidoRenglon.tarifa;
        articulo.totalRenglonWImp = pedidoRenglon.iva == 'A' ? roundDouble(pedidoRenglon.totalRenglon * 1.16,4) : pedidoRenglon.totalRenglon;

        articulos.add(articulo);
      }

      //double und;
      //double bto;

      setState(() {
        _articulos = articulos;
        _clienteSeleccionado = clienteEspera;
        _comentarioController.text = '';
        _comentarioController.text = pedidoEspera.comentario;
        descuentoController.text = pedidoEspera.descuentoGlobal.toStringAsFixed(0);
        Articulo._descuento = pedidoEspera.descuentoGlobal;
        _diasCreditoController.text = '';
        _diasCreditoController.text = '${pedidoEspera.diasCredito}';
      });
    }
  }

  void guardarPedidoTemp() async {
    
    final numeroPedido = 'TEMP';

    await _databaseHelper.eliminarPedidoTemp(numeroPedido);
    
    List<Articulo> listaArticulos = _articulos;

    for (Articulo articulo in listaArticulos) {
      PedidoRenglonEspera pedidoRenglonEspera = PedidoRenglonEspera(
        numeroCodigoProducto: '${numeroPedido}${articulo.codigoProducto}',
        numero: numeroPedido,
        almacen: articulo.almacen,
        cantidad: articulo.cantidad,
        precioMoneda: articulo.precioMoneda,
        totalRenglon: articulo.totalRenglon,
        indice: articulo.indice,
        tarifa: articulo.tarifa,
        codigoProducto: articulo.codigoProducto,
        nombreProducto: articulo.nombre,
        iva: articulo.iva,
        cantidadxBulto: articulo.cantidadxBulto,
        descuento: articulo.dsctoFinal,
        dsctoAdic: articulo.dsctoAdic,
      );
      //print(pedidoRenglonEspera);
      await _databaseHelper.insertPedidosRenglonesEsperaTemp(pedidoRenglonEspera);
      //print(response.statusCode);
    }

    PedidoEspera pedidoEspera = PedidoEspera(
      numero: numeroPedido,
      codigoCliente: _clienteSeleccionado!.codigoCliente,
      totalNeto: _calcularTotalNetoLista(listaArticulos),
      totalImpuesto: _calcularTotalImpuestoLista(listaArticulos),
      totalPedido: _calcularTotalPedidoLista(listaArticulos),
      vendedor: widget.selectedUsuario.codigoVendedor,
      comentario: _comentarioController.text,
      nombreCliente: _clienteSeleccionado!.nombre,
      fecha: DateTime.now(),
      nombreVendedor: widget.selectedUsuario.nombreCompleto,
      estatus: "ESP",
      items: listaArticulos.length,
      bultos: _calcularNumeroBultosLista(listaArticulos),
      rif: _clienteSeleccionado!.codigoCliente,
      //descuentoGlobal: double.parse(descuentoController.text),
      descuentoGlobal: descuentoController.text.isNotEmpty ? double.parse(descuentoController.text) : 0.0,
      diasCredito:  _diasCreditoController.text.isNotEmpty ? int.parse(_diasCreditoController.text) : 0,
      latitud: 6.0000,
      longitud: -60.0000,

    );
    
    await _databaseHelper.insertPedidosEsperaTemp(pedidoEspera);
  }


  double _calcularNumeroBultos() {
    double bultos = 0;
    for (Articulo articulo in _articulos) {
      bultos += roundDouble((articulo.cantidad/articulo.cantidadxBulto),2);
    }
    return bultos;
  }

  double _calcularTotalNeto() {
    double totalNeto = 0;
    for (Articulo articulo in _articulos) {
      totalNeto += articulo.totalRenglon;
    }
    totalNeto=roundDouble(totalNeto,2);
    return totalNeto;
  }

  double _calcularTotalImpuesto() {
    double totalBaseImponible = 0;
    double totalImpuesto = 0;
    for (Articulo articulo in _articulos) {
      if (articulo.iva=='A'){
        totalBaseImponible += articulo.totalRenglon;
      }
    }
    totalImpuesto=roundDouble(roundDouble(totalBaseImponible,2)*0.16,2);
    return totalImpuesto;
  }

  double _calcularTotalPedido() {
    double totalNeto = 0;
    double totalBaseImponible = 0;
    double totalImpuesto = 0;
    double totalPedido = 0;
    for (Articulo articulo in _articulos) {
      if (articulo.iva=='A'){
        totalBaseImponible += articulo.totalRenglon;
      }
      totalNeto += articulo.totalRenglon;
    }
    totalNeto=roundDouble(totalNeto,2);
    totalImpuesto=roundDouble(roundDouble(totalBaseImponible,2)*0.16,2);
    totalPedido=roundDouble(totalNeto+totalImpuesto,2);
    return totalPedido;
  }

  double _calcularNumeroBultosLista(List<Articulo> lista) {
    double bultos = 0;
    for (Articulo articulo in lista) {
      bultos += roundDouble((articulo.cantidad/articulo.cantidadxBulto),2);
    }
    return bultos;
  }

  double _calcularTotalNetoLista(List<Articulo> lista) {
    double totalNeto = 0;
    for (Articulo articulo in lista) {
      totalNeto += articulo.totalRenglon;
    }
    totalNeto=roundDouble(totalNeto,2);
    return totalNeto;
  }

  double _calcularTotalImpuestoLista(List<Articulo> lista) {
    double totalBaseImponible = 0;
    double totalImpuesto = 0;
    for (Articulo articulo in lista) {
      if (articulo.iva=='A'){
        totalBaseImponible += articulo.totalRenglon;
      }
    }
    totalImpuesto=roundDouble(roundDouble(totalBaseImponible,2)*0.16,2);
    return totalImpuesto;
  }

  double _calcularTotalPedidoLista(List<Articulo> lista) {
    double totalNeto = 0;
    double totalBaseImponible = 0;
    double totalImpuesto = 0;
    double totalPedido = 0;
    for (Articulo articulo in lista) {
      if (articulo.iva=='A'){
        totalBaseImponible += articulo.totalRenglon;
      }
      totalNeto += articulo.totalRenglon;
    }
    totalNeto=roundDouble(totalNeto,2);
    totalImpuesto=roundDouble(roundDouble(totalBaseImponible,2)*0.16,2);
    totalPedido=roundDouble(totalNeto+totalImpuesto,2);
    return totalPedido;
  }
  
  void _aplicarDescuento(double descuento) {
    Articulo._descuento = descuento;
    for (Articulo articulo in _articulos) {
      articulo.aplicarDescuento();
    }
    
    setState(() {
      guardarPedidoTemp();
    });
  }

  void _aplicarDescuentoGlobal(double descuento) {
    Articulo._descuento = descuento;
    for (Articulo articulo in _articulos) {
      articulo.aplicarDescuentoGlobal();
    }
    
    setState(() {
      guardarPedidoTemp();
    });
  }

  Future<void> _seleccionarCliente() async {
    final Cliente clienteSeleccionado = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => ClientesPage(codigoVendedor: widget.selectedUsuario.codigoVendedor)),
    );

    int proximoVencerReal = clienteSeleccionado.proximoVencerViewTFecha.difference(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)).inDays;

    if (clienteSeleccionado.estatus == 'S' ) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Aviso'),
            content: Text('El cliente esta vencido desde hace \n${proximoVencerReal} dias, Monto: ${clienteSeleccionado.saldoMonedaVencido} \$'),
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
      return; // Termina la función sin continuar con el envío del pedido
    }

    if (proximoVencerReal<=7) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Por Vencerse'),
            content: Text(
              proximoVencerReal == 0
                ? 'Hoy se vence el saldo del cliente, \n¡Enviar cobro para proceder a empacar!'
                : 'En ${proximoVencerReal} dias se vence el saldo del cliente, \n¡Enviar cobro para proceder a empacar!',
            ),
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
      //return; // Termina la función sin continuar con el envío del pedido
    }

    if (clienteSeleccionado != null) {
      setState(() async {
        _clienteSeleccionado = clienteSeleccionado;
        await actualizarTarifas(); // Llama a la función para actualizar las tarifas después de seleccionar un cliente
      });
    }
  }

  Future<void> actualizarTarifas() async {
    // Asegúrate de que _clienteSeleccionado no sea null antes de proceder
    if (_clienteSeleccionado != null) {
      // Itera sobre cada elemento de la lista _articulos y actualiza la tarifa
      _articulos.forEach((articulo) {
        articulo.tarifa = _clienteSeleccionado!.tarifa;
        articulo.cambiarTarifa();
      });

      setState(() {
        // Puedes colocar aquí cualquier otra actualización de estado que sea necesaria
      });

      // Si necesitas realizar alguna otra acción después de la actualización, colócala aquí
    }
  }
  
  Future<void> _ingresarArticulo() async {
    //FocusScope.of(context).unfocus();
    if (_clienteSeleccionado != null) {
      final Producto articuloIngresado = await Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => ProductosPage(selectedUsuario: widget.selectedUsuario, clienteTarifa: _clienteSeleccionado!.tarifa)),
      );

      WidgetsBinding.instance.addPostFrameCallback((_) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent - 180,
          duration: Duration(milliseconds: 200),
          curve: Curves.easeOut,
        );
      });

      if (articuloIngresado != null) {
        // Verifica si el artículo ya está en la lista
        bool articuloYaEnLista = _articulos.any((articulo) => articulo.codigoProducto == articuloIngresado.codigoProducto);
        int index = _articulos.indexWhere((articulo) => articulo.codigoProducto == articuloIngresado.codigoProducto);
      

        if (articuloYaEnLista) {
          //print(index);

          // Después de agregar el producto a la lista, enfoca el TextField de cantidad
          Future.delayed(Duration(milliseconds: 200), () {
            FocusScope.of(context).requestFocus(_articulos[index].cantidadFocusNode);
          });

          // Muestra un aviso de que el producto ya está en la lista
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Aviso'),
                content: Text('El producto "${articuloIngresado.codigoProducto}" ya está en la lista'),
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
        } 
        else {
          Articulo articulo = Articulo(
            codigoProducto: articuloIngresado.codigoProducto,
            nombre: articuloIngresado.nombre,
            iva: articuloIngresado.iva,
            cantidadxBulto: articuloIngresado.cantidadxBulto,
            existencia: articuloIngresado.existencia,
            pedidoVenta: articuloIngresado.pedidoVenta,
            precioMoneda: articuloIngresado.precioMoneda,
            precioMonedaA: articuloIngresado.precioMoneda,
            precioMonedaB: articuloIngresado.precioMonedaB,
            precioMonedaC: articuloIngresado.precioMonedaC,
            precioMonedaD: articuloIngresado.precioMonedaD,
          );
            articulo.tarifa=_clienteSeleccionado!.tarifa;
            articulo.cambiarTarifa();

          setState(() {
            _articulos.add(articulo);
            guardarPedidoTemp();
          });

          if (articuloIngresado.existencia <= 0) {
            showDialog(
              context: context,
              builder: (BuildContext context) {
                return AlertDialog(
                  title: Text('Aviso'),
                  content: Text('El producto "${articuloIngresado.codigoProducto}" no tiene existencia'),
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
            return; // Termina la función sin continuar con el envío del pedido
          }

          // Después de agregar el producto a la lista, enfoca el TextField de cantidad
          Future.delayed(Duration(milliseconds: 200), () {
            FocusScope.of(context).requestFocus(_articulos.last.cantidadFocusNode);
          });
        }
      }    
      else {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Aviso'),
              content: Text('Por Favor, Selecciona El Cliente.'),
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
      }
    }  
  }

  Future<String> _fetchContador() async {
    final responseContadorVer = await http.get(
      Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/ContadorPedidoVer')
    );

    final responseContador = await http.get(
      Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/ContadorPedido')
    );
    
    if (responseContadorVer.statusCode == 200) {
      final data = json.decode(responseContadorVer.body);
      final contador = data[0]["Numero"];
      return contador;
      
    } else {
      throw Exception('Failed to fetch Contador');
    }
  }

  void limpiarPedido() {
    setState(() {
      _articulos.clear();
      guardarPedidoTemp();
      _clienteSeleccionado = null;
      Articulo._contador = 1;
      _comentarioController.text = '';
      Articulo._descuento = 0;
      //_aplicarDescuento(0.0);
      descuentoController.clear();
      _diasCreditoController.text = '';
    });  
  }

  
  Future<void> borrarPedidoEspera(String numeroPedido) async {
    await _databaseHelper.eliminarPedido(numeroPedido);
  }

  void llamarLimpiarPedido() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text('Cancelar envío'),
          content: Text('¿Estás seguro de que deseas cancelar el pedido?'),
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
                setState(() async {
                  limpiarPedido();
                  await _databaseHelper.eliminarPedidoTemp('TEMP');
                });
              },
            ),
          ],
        );
      },
    );
  }

  Future<bool> _requestLocationPermission() async {
    var status = await Permission.location.status;
    if (status.isDenied || status.isRestricted) {
      status = await Permission.location.request();
    }
    return status.isGranted;  
  }

  Future<bool> verificarUbicacion() async {
    bool servicioHabilitado;
    LocationPermission permiso;

    // Verificar si los servicios de ubicación están habilitados
    servicioHabilitado = await Geolocator.isLocationServiceEnabled();
    if (!servicioHabilitado) {
      return false;
    }

    // Verificar si se tienen permisos de ubicación
    permiso = await Geolocator.checkPermission();
    if (permiso == LocationPermission.denied) {
      permiso = await Geolocator.requestPermission();
      if (permiso == LocationPermission.denied) {
        return false;
      }
    }

    if (permiso == LocationPermission.deniedForever) {
      return false;
    }

    // Intentar obtener la ubicación actual
    try {
      Position posicion = await Geolocator.getCurrentPosition(desiredAccuracy: LocationAccuracy.high);
      return posicion != null;
    } catch (e) {
      return false;
    }
  }

  void mostrarAlerta(BuildContext context, String titulo, String mensaje) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: Text(titulo),
          content: Text(mensaje),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              
              child: Text(
                'OK',
                style: TextStyle(color: Colors.red),
              ),
            ),
          ],
        );
      },
    );
  }

  Future<void> enviarPedido(String operacion) async {
    setState(() {
      _isSending = true; // Cambia el estado a "enviando"
    });

    bool ubicacionDisponible = true;

    if (!kIsWeb) {
      bool ubicacionDisponible = await verificarUbicacion();
    }
   

    if (!ubicacionDisponible) {
      // Mostrar alerta si la ubicación no está disponible
      mostrarAlerta(context, 'Ubicación no disponible', 'Por favor, activa el GPS para enviar el pedido.');
      setState(() {
        _isSending = false; // Cambia el estado a "no enviando"
      });
    }

    else {
      int grupo = 1;
      List<Articulo> grupoRenglones = [];

      Position? position;

      if (!kIsWeb) {
        // Lógica para la web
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
      }
      

      for (Articulo articulo in _articulos) {
        grupoRenglones.add(articulo);

        //print(pedidoRenglon);
        if (grupoRenglones.length == 28 || articulo == _articulos.last) {
          // Enviar el grupo de renglones
          bool hayInternet = await _databaseHelper.checkInternetConnectivity();
          String numeroPedidoApiOrEsp;

          if (hayInternet && operacion=='ENVIAR') {

            //final numeroPedido = "AS-"+await _fetchContador();
            final numeroPedido = "AS-";
            
            //inicio pedido completo
            
            int indice = 1;
            for (Articulo articulo in grupoRenglones) {
              final pedidoRenglon = {
                'numero': numeroPedido,
                'almacen': articulo.almacen,
                'cantidad': articulo.cantidad,
                'precioMoneda': articulo.precioMoneda,
                'totalRenglon': articulo.totalRenglon,
                'indice': indice,
                'tarifa': articulo.tarifa,
                'codigoProducto': articulo.codigoProducto,
                'descuento': articulo.dsctoFinal,
              };

              renglonesLista.add(pedidoRenglon);
              indice++;
            }

            print('latitud: ${position?.latitude}, longitud: ${position?.longitude}');
            final pedidocompleto = {
              'numero': numeroPedido,
              'codigoCliente': _clienteSeleccionado!.codigoCliente,
              'totalNeto': _calcularTotalNetoLista(grupoRenglones),
              'totalImpuesto': _calcularTotalImpuestoLista(grupoRenglones),
              'totalPedido': _calcularTotalPedidoLista(grupoRenglones),
              'vendedor': widget.selectedUsuario.codigoVendedor,
              'comentario': '${_comentarioController.text} / Días de Crédito: ${_diasCreditoController.text}',
              'renglones': renglonesLista,
              'latitud': position?.latitude,
              'longitud': position?.longitude,
              //'ubicacion':  print('latitud: ${position.latitude}, longitud: ${position.longitude}');
              'esEspera': 0,
            };
            
            try {
              final response = await http.post(
                Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/CrearPedido2'),
                headers: {'Content-Type': 'application/json'},
                body: json.encode(pedidocompleto),
              ).timeout(Duration(seconds: 60));

              renglonesLista.clear();          

              final numeroPedidoEnviado;
              // Verifica si la respuesta no es nula antes de acceder a su cuerpo
              if (response != null) {
                final jsonResponse = json.decode(response.body);

                // Accede al valor nuevoContador de la respuesta JSON
                numeroPedidoEnviado = jsonResponse['nuevoContador'];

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
                      title: Text('Pedido enviado'),
                      content: Text('El pedido se ha enviado correctamente: ${numeroPedidoEnviado}'),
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
              } 
              else {
                // Error al enviar el pedido
                showDialog(
                  context: context,
                  barrierDismissible: false, // Evitar que el usuario cierre el diálogo haciendo clic fuera de él
                  builder: (BuildContext context) {
                    return AlertDialog(
                      title: Text('Error'),
                      content: Text('Ocurrió un error al enviar el pedido: $numeroPedido'),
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
              }
            } catch (e) {
              final numeroPedido = "ESP-${await DatabaseHelper().getContadores('ESP')}";
              await DatabaseHelper().updateContador('ESP');

              print('entro a guardar');

              for (Articulo articulo in grupoRenglones) {
                PedidoRenglonEspera pedidoRenglonEspera = PedidoRenglonEspera(
                  numeroCodigoProducto: '${numeroPedido}${articulo.codigoProducto}',
                  numero: numeroPedido,
                  almacen: articulo.almacen,
                  cantidad: articulo.cantidad,
                  precioMoneda: articulo.precioMoneda,
                  totalRenglon: articulo.totalRenglon,
                  indice: articulo.indice,
                  tarifa: articulo.tarifa,
                  codigoProducto: articulo.codigoProducto,
                  nombreProducto: articulo.nombre,
                  iva: articulo.iva,
                  cantidadxBulto: articulo.cantidadxBulto,
                  descuento: articulo.dsctoFinal,
                  dsctoAdic: articulo.dsctoAdic,
                );
                //print(pedidoRenglonEspera);
                _databaseHelper.insertPedidosRenglonesEspera(pedidoRenglonEspera);
                //print(response.statusCode);
              }

              PedidoEspera pedidoEspera = PedidoEspera(
                numero: numeroPedido,
                codigoCliente: _clienteSeleccionado!.codigoCliente,
                totalNeto: _calcularTotalNetoLista(grupoRenglones),
                totalImpuesto: _calcularTotalImpuestoLista(grupoRenglones),
                totalPedido: _calcularTotalPedidoLista(grupoRenglones),
                vendedor: widget.selectedUsuario.codigoVendedor,
                comentario: _comentarioController.text,
                nombreCliente: _clienteSeleccionado!.nombre,
                fecha: DateTime.now(),
                nombreVendedor: widget.selectedUsuario.nombreCompleto,
                estatus: "ESP",
                items: grupoRenglones.length,
                bultos: _calcularNumeroBultosLista(grupoRenglones),
                rif: _clienteSeleccionado!.codigoCliente,
                //descuentoGlobal: double.parse(descuentoController.text),
                descuentoGlobal: descuentoController.text.isNotEmpty ? double.parse(descuentoController.text) : 0.0,
                diasCredito:  int.parse(_diasCreditoController.text),
                latitud: position?.latitude ?? 0.0,
                longitud: position?.longitude ?? 0.0,

              );
              
              _databaseHelper.insertPedidosEspera(pedidoEspera);
              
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
            }
          } 
          else {
            final numeroPedido = "ESP-${await DatabaseHelper().getContadores('ESP')}";
            await DatabaseHelper().updateContador('ESP');

            print('entro a guardar');

            for (Articulo articulo in grupoRenglones) {
              PedidoRenglonEspera pedidoRenglonEspera = PedidoRenglonEspera(
                numeroCodigoProducto: '${numeroPedido}${articulo.codigoProducto}',
                numero: numeroPedido,
                almacen: articulo.almacen,
                cantidad: articulo.cantidad,
                precioMoneda: articulo.precioMoneda,
                totalRenglon: articulo.totalRenglon,
                indice: articulo.indice,
                tarifa: articulo.tarifa,
                codigoProducto: articulo.codigoProducto,
                nombreProducto: articulo.nombre,
                iva: articulo.iva,
                cantidadxBulto: articulo.cantidadxBulto,
                descuento: articulo.dsctoFinal,
                dsctoAdic: articulo.dsctoAdic,
              );
              //print(pedidoRenglonEspera);
              _databaseHelper.insertPedidosRenglonesEspera(pedidoRenglonEspera);
              //print(response.statusCode);
            }

            PedidoEspera pedidoEspera = PedidoEspera(
              numero: numeroPedido,
              codigoCliente: _clienteSeleccionado!.codigoCliente,
              totalNeto: _calcularTotalNetoLista(grupoRenglones),
              totalImpuesto: _calcularTotalImpuestoLista(grupoRenglones),
              totalPedido: _calcularTotalPedidoLista(grupoRenglones),
              vendedor: widget.selectedUsuario.codigoVendedor,
              comentario: _comentarioController.text,
              nombreCliente: _clienteSeleccionado!.nombre,
              fecha: DateTime.now(),
              nombreVendedor: widget.selectedUsuario.nombreCompleto,
              estatus: "ESP",
              items: grupoRenglones.length,
              bultos: _calcularNumeroBultosLista(grupoRenglones),
              rif: _clienteSeleccionado!.codigoCliente,
              //descuentoGlobal: double.parse(descuentoController.text),
              descuentoGlobal: descuentoController.text.isNotEmpty ? double.parse(descuentoController.text) : 0.0,
              diasCredito:  int.parse(_diasCreditoController.text),
              latitud: position?.latitude ?? 0.0,
              longitud: position?.longitude ?? 0.0,

            );
            
            _databaseHelper.insertPedidosEspera(pedidoEspera);
            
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


          }


          //renglonesEnviados += grupoRenglones.length;
          grupoRenglones.clear();
          grupo++;
        }
      }

      limpiarPedido();
      borrarPedidoEspera(widget.numeroPedidoEspera);
      await _databaseHelper.eliminarPedidoTemp('TEMP');
    }
  }
    
  Future<void> _submitPedido(String operacion) async {
    if (_clienteSeleccionado == null) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Error'),
            content: Text('No se ha seleccionado un cliente.'),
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
      return; // Termina la función sin continuar con el envío del pedido
    }

    if (_articulos.isEmpty) {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Error'),
            content: Text('No se han agregado productos al pedido.'),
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
      return; // Termina la función sin continuar con el envío del pedido
    }

    for (Articulo articulo in _articulos) {
      if (articulo.cantidad<=0) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Error'),
              content: Text('Debe colocarle una cantidad mayor a 0 a ${articulo.nombre}'),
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
        return; // Termina la función sin continuar con el envío del pedido
      }
    }

    for (Articulo articulo in _articulos) {
      if (articulo.precioMoneda<=0) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Error'),
              content: Text('Error: ${articulo.nombre} tiene precio 0. Por favor, comuniquese con administración'),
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
        return; // Termina la función sin continuar con el envío del pedido
      }
    }

    for (Articulo articulo in _articulos) {
      if (articulo.cantidad<=0) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Error'),
              content: Text('Debe colocarle una cantidad mayor a 0 a ${articulo.nombre}'),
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
        return; // Termina la función sin continuar con el envío del pedido
      }
    }

    for (Articulo articulo in _articulos) {
      if (articulo.dsctoFinal >  37 ) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Error'),
              content: Text('El Descuento de "${articulo.nombre}" Sobrepasa El 37%'),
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
        return; // Termina la función sin continuar con el envío del pedido
      }
    }

    /*
    if (_clienteSeleccionado!.tarifa == 'A') {
      for (Articulo articulo in _articulos) {
        if (articulo.dsctoFinal ==  0 ) {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Error'),
                content: Text('El descuento de "${articulo.nombre}" no puede ser 0%'),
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
          return; // Termina la función sin continuar con el envío del pedido
        }
      }
    }
    */
    
    if (_comentarioController.text == '') {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Error'),
            content: Text('¡Coloca el comentario por favor!'),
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
      return; // Termina la función sin continuar con el envío del pedido
    }

    if (_diasCreditoController.text == '') {
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Error'),
            content: Text('¡Coloca los días de crédito por favor!'),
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
      return; // Termina la función sin continuar con el envío del pedido
    }

    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          //title: Text('Confirmar envío'),
          title: Text(operacion == 'ENVIAR' ? 'Confirmar envío' : 'Confirmar Espera'),
          //content: Text('¿Estás seguro de que deseas enviar el pedido?'),
          content: Text(operacion == 'ENVIAR' ? '¿Estás seguro de que deseas enviar el pedido?' : '¿Estás seguro de guardar el pedido?'),
          actions: [
            TextButton(
              child: Text('Cancelar',
                style: TextStyle(color: Colors.red),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                  _isSending = false; // Cambia el estado a "no enviando"
                });
              },
            ),
            TextButton(
              //child: Text('Enviar',
              child: Text(operacion == 'ENVIAR' ? 'Enviar' : 'Guardar',
                style: TextStyle(color: Colors.red),
              ),
              onPressed: () {
                Navigator.of(context).pop();
                setState(() {
                   enviarPedido(operacion);
                });
              },
            ),
          ],
        );
      },
    );
  }



  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        // Mostrar un diálogo de confirmación antes de salir de la página
        return await showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: Text('¿Salir?'),
            content: Text('¿Estás seguro de que quieres abandonar el pedido?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false), // Permanecer en la página
                child: Text('Cancelar',
                  style: TextStyle(color: Colors.red),
                ),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true), // Salir de la página
                child: Text('Salir',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        );
      },
      child: Scaffold(
        body: IgnorePointer(
          ignoring: _isSending, // Ignorar interacción mientras se envía el pedido
          child: Stack(
            children: [
              SingleChildScrollView(
                controller: _scrollController, // Asigna el ScrollController al ListView
                child: Padding(
                  padding: const EdgeInsets.all(8.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Sección: Datos del Cliente
                      Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Datos del Cliente',
                                style: TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 16),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 100,
                                        child: Text(
                                          'Nombre:',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        child: Wrap(
                                          children: [
                                            Text(
                                              '${_clienteSeleccionado != null ? toCamelCase(_clienteSeleccionado!.nombre) : ''}',
                                              style: TextStyle(
                                                fontSize: 18,
                                              ),
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                  SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 100,
                                        child: Text(
                                          'Código/RIF:',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      _clienteSeleccionado != null
                                      ? Text(
                                        '${_clienteSeleccionado!.codigoCliente}',
                                        style: TextStyle(
                                          fontSize: 18,
                                        ),
                                      )
                                      : Text(
                                        '',
                                        style: TextStyle(
                                          fontSize: 18,
                                        ),
                                      ),   
                                    ],
                                  ),
                                  SizedBox(height: 6),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.start,
                                    children: [
                                      Container(
                                        width: 100,
                                        child: Text(
                                          'Tarifa:',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      _clienteSeleccionado != null
                                      ? Text(
                                        _clienteSeleccionado!.tarifa == 'A' ? 'Ordinaria' : _clienteSeleccionado!.tarifa == 'B' ? 'VIP' : 
                                        _clienteSeleccionado!.tarifa == 'C' ? 'VIP II' : _clienteSeleccionado!.tarifa == 'D' ? 'STORE' : 
                                        'No Def.',
                                        style: TextStyle(
                                          fontSize: 18,
                                        ),
                                      )
                                      : Text(
                                        '',
                                        style: TextStyle(
                                          fontSize: 18,
                                        ),
                                      ),   
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: 16),
                              ElevatedButton(
                                onPressed: _seleccionarCliente,
                                style: ButtonStyle(
                                  backgroundColor: MaterialStateProperty.all<Color>(Colors.black), // Cambia el color de fondo
                                ),
                                child: Text('Seleccionar'),
                              ),
                              
                            ],
                          ),
                        ),
                      ),

                      SizedBox(height: 16),

                      // Sección: Agregar Artículos
                      Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.only(top: 16.0, bottom: 16.0, left: 8.0, right: 8.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    ' Descuento Lineal: ',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                  Container(
                                    
                                    width: 70, // Ancho fijo deseado
                                    child: TextField(
                                      controller: descuentoController,
                                      focusNode: _descuentoFocusNode,
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center, // Centra el contenido verticalmente
                                      onChanged: (value) {
                                        setState(() {
                                          _aplicarDescuento(double.tryParse(value) ?? 0.0);
                                          _aplicarDescuentoGlobal(double.tryParse(value) ?? 0.0);
                                          guardarPedidoTemp();
                                        });
                                        if (Articulo._descuento >  37 ) {
                                          showDialog(
                                            context: context,
                                            builder: (BuildContext context) {
                                              return AlertDialog(
                                                title: Text('Aviso'),
                                                content: Text('El Descuento Sobrepasa El 37%'),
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
                                        }
                                      },
                                      decoration: InputDecoration(
                                        labelText: '      %',
                                        labelStyle: TextStyle(
                                          color: Colors.grey, 
                                        ),
                                        floatingLabelBehavior: FloatingLabelBehavior.never,
                                        alignLabelWithHint: true, // Centra el labelText
                                        border: OutlineInputBorder(
                                          //borderRadius: BorderRadius.circular(8.0),
                                          borderSide: BorderSide(color: Color(0xCCE30613)),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          //borderRadius: BorderRadius.circular(8.0),
                                          borderSide: BorderSide(color: Color(0xCCE30613)),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(vertical: 4.0, horizontal: 4.0),
                                      ),
                                      //maxLength: 200,
                                    ),
                                  ),
                                ],
                              ),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    ' Artículos Agregados',
                                    style: TextStyle(
                                      fontSize: 18,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),    
                                  IconButton(
                                    onPressed: () {
                                      setState(() {
                                        mostrarPrecioConIVA = !mostrarPrecioConIVA;
                                      });
                                    },
                                    icon: Icon(Icons.swap_horiz),
                                    iconSize: 45, // Tamaño deseado del icono
                                    color: Colors.black,
                                  ),
                                ],
                              ),
                              
                              SizedBox(height: 8),
                              Divider(
                                height: 1.5,
                                color: Colors.grey,
                              ),
                              ListView.builder(
                                //controller: _scrollController, // Asignamos el ScrollController
                                shrinkWrap: true,
                                physics: NeverScrollableScrollPhysics(),
                                itemCount: _articulos.length,
                                itemBuilder: (BuildContext context, int index) {
                                  Articulo articuloLista = _articulos[index];
                                  
                                  /*
                                  for (int i = 0; i < _articulos.length; i++) {
                                    //cantidadControllers.add(TextEditingController(text: "1"));
                                    //dsctoAdicControllers.add(TextEditingController(text: "0"));
                                  }
                                  */
                                  //cantidadControllers[index].text = articuloLista.cantidad.toStringAsFixed(0);
                                  //dsctoAdicControllers[index].text = articuloLista.dsctoAdic.toStringAsFixed(0);
                                  return Padding(
                                    padding: const EdgeInsets.only(top: 12.0, bottom: 12.0, left: 0, right: 0),
                                    child: Column(
                                      children: [
                                        Dismissible(
                                          key: Key(articuloLista.indice.toString()),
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
                                              _articulos.removeAt(index);
                                              guardarPedidoTemp();
                                            });
                                          },
                                          child: ListTile(
                                            title: Row(
                                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                              crossAxisAlignment: CrossAxisAlignment.start,
                                              children: [
                                                Expanded(child: 
                                                  Text(
                                                    '${articuloLista.nombre} // ${articuloLista.codigoProducto}',
                                                    style: TextStyle(
                                                      fontSize: 20, // Tamaño de fuente deseado
                                                      fontWeight: FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                                Container(
                                                  width: 50,
                                                  child: Text(
                                                    '% \n${articuloLista.dsctoFinal.toStringAsFixed(2)}',
                                                    style: TextStyle(
                                                      fontSize: 18, // Tamaño de fuente deseado
                                                      //fontWeight: FontWeight.bold,
                                                    ),
                                                    textAlign: TextAlign.center,
                                                  ),
                                                ),
                                              ],
                                            ),
                                            subtitle: Padding(
                                              padding: const EdgeInsets.only(top: 4.0, bottom: 4.0, left: 0, right: 0),
                                              child: Column(
                                                  children: [
                                                    SizedBox(height: 10),
                                                    Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                      children: [
                                                        Container(
                                                            width: 45, // Ancho fijo deseado
                                                            child: Text(
                                                            'Dscto \nItem',
                                                            style: TextStyle(
                                                              fontSize: 16,
                                                              fontWeight: FontWeight.bold,
                                                            ),
                                                            textAlign: TextAlign.center,
                                                          ),
                                                        ),
                                                        Container(
                                                            width: 70, // Ancho fijo deseado
                                                            child: Text(
                                                            'Precio \n(${mostrarPrecioConIVA ?  'Con IVA' : 'Sin IVA'})',
                                                            style: TextStyle(
                                                              fontSize: 16,
                                                              fontWeight: FontWeight.bold,
                                                            ),
                                                            textAlign: TextAlign.left,
                                                          ),
                                                        ),
                                                        Container(
                                                            width: 70, // Ancho fijo deseado
                                                            child: Text(
                                                            'Cantidad',
                                                            style: TextStyle(
                                                              fontSize: 16,
                                                              fontWeight: FontWeight.bold,
                                                            ),
                                                            textAlign: TextAlign.center,
                                                          ),
                                                        ),
                                                        Container(
                                                            width: 70, // Ancho fijo deseado
                                                            child: Text(
                                                            'Total',
                                                            style: TextStyle(
                                                              fontSize: 16,
                                                              fontWeight: FontWeight.bold,
                                                            ),
                                                            textAlign: TextAlign.right,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    SizedBox(height: 16),
                                                    Row(
                                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                      crossAxisAlignment: CrossAxisAlignment.center,
                                                      children: [
                                                        Container(
                                                          width: 45, // Ancho fijo deseado
                                                          child: TextField(
                                                            controller: articuloLista.dsctoAdicController, // Asigna el controlador
                                                            keyboardType: TextInputType.number,
                                                            textAlign: TextAlign.center,
                                                            // Centra el contenido verticalmente
                                                            onChanged: (value) {
                                                              setState(() { 
                                                                //articuloLista.dsctoAdicController.text = value;
                                                                //dsctoAdicControllers[index].text = value;
                                                                if (articuloLista.tarifa == 'A') {
                                                                  articuloLista.dsctoAdic = double.tryParse(value) ?? 0.0;
                                                                  articuloLista.aplicarDescuento();
                                                                } 
                                                                //articuloLista.dsctoAdic = double.tryParse(value) ?? 0.0;
                                                                //articuloLista.ingresarCantidad(articuloLista.cantidad);
                                                                articuloLista.aplicarDescuento();
                                                                guardarPedidoTemp();
                                                              });
                                                              if (articuloLista.dsctoFinal >  37 ) {
                                                                showDialog(
                                                                  context: context,
                                                                  builder: (BuildContext context) {
                                                                    return AlertDialog(
                                                                      title: Text('Aviso'),
                                                                      content: Text('El Descuento Sobrepasa El 37%'),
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
                                                              }
                                                            },
                                                            style: TextStyle(color: Colors.black),
                                                            decoration: InputDecoration(
                                                              labelText: '   0  ',
                                                              //labelText: '  ${articuloLista.dsctoAdic.toStringAsFixed(0)}  ',
                                                              floatingLabelBehavior: FloatingLabelBehavior.never,
                                                              alignLabelWithHint: true, // Centra el labelText
                                                              border: OutlineInputBorder(
                                                                borderRadius: BorderRadius.circular(8.0),
                                                                borderSide: BorderSide(color: Colors.grey),
                                                              ),
                                                              focusedBorder: OutlineInputBorder(
                                                                borderRadius: BorderRadius.circular(8.0),
                                                                borderSide: BorderSide(color: Color(0xCCE30613)),
                                                              ),
                                                              contentPadding: EdgeInsets.symmetric(vertical: 4.0, horizontal: 4.0),
                                                            ),
                                                          ),
                                                        ),
                                                        Container(
                                                          width: 70, // Ancho fijo deseado
                                                          child: Text(
                                                            '${mostrarPrecioConIVA ? articuloLista.precioMonedaWImp.toStringAsFixed(4) : articuloLista.precioMoneda.toStringAsFixed(4)}',
                                                            style: TextStyle(
                                                              fontSize: 18,
                                                              fontWeight: FontWeight.bold,
                                                            ),
                                                          ),
                                                        ),
                                                        Container(
                                                          width: 70, // Ancho fijo deseado
                                                          child: TextField(
                                                            controller: articuloLista.cantidadController, // Asigna el controlador
                                                            focusNode: articuloLista.cantidadFocusNode, // Asigna el FocusNode
                                                            keyboardType: TextInputType.number,
                                                            textAlign: TextAlign.center, // Centra el contenido verticalmente
                                                            onChanged: (value) {
                                                              setState(() {
                                                                //cantidadControllers[index].text = value;
                                                                articuloLista.cantidad = double.tryParse(value) ?? 0.0;
                                                                articuloLista.ingresarCantidad(articuloLista.cantidad);
                                                                articuloLista.aplicarDescuento();
                                                                guardarPedidoTemp();
                                                              });
                                                              if (articuloLista.cantidad > articuloLista.existencia && articuloLista.cantidad.toInt().toString().length <= articuloLista.existencia.toInt().toString().length) {
                                                                showDialog(
                                                                  context: context,
                                                                  builder: (BuildContext context) {
                                                                    return AlertDialog(
                                                                      title: Text('Aviso'),
                                                                      content: Text('La cantidad sobrepasa a la existencia disponible'),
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
                                                              }
                                                            },
                                                            style: TextStyle(color: Colors.black),
                                                            decoration: InputDecoration(
                                                              labelText: '    1      ',
                                                              //labelText: '  ${articuloLista.dsctoAdic.toStringAsFixed(0)}  ',
                                                              floatingLabelBehavior: FloatingLabelBehavior.never,
                                                              alignLabelWithHint: true, // Centra el labelText
                                                              border: OutlineInputBorder(
                                                                borderRadius: BorderRadius.circular(8.0),
                                                                borderSide: BorderSide(color: Colors.grey),
                                                              ),
                                                              focusedBorder: OutlineInputBorder(
                                                                borderRadius: BorderRadius.circular(8.0),
                                                                borderSide: BorderSide(color: Color(0xCCE30613)),
                                                              ),
                                                              contentPadding: EdgeInsets.symmetric(vertical: 4.0, horizontal: 4.0),
                                                            ),
                                                          ),
                                                        ),
                                                        Container(
                                                          width: 70, // Ancho fijo deseado
                                                          child: Text(
                                                            '${mostrarPrecioConIVA ? articuloLista.totalRenglonWImp.toStringAsFixed(2) : articuloLista.totalRenglon.toStringAsFixed(2)}',
                                                            style: TextStyle(
                                                              fontSize: 18,
                                                              fontWeight: FontWeight.bold,
                                                            ),
                                                            textAlign: TextAlign.right,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                            ),

                                          ),
                                        ),
                                        Divider(
                                          height: 1,
                                          color: Colors.black,
                                        ),
                                      ],
                                    ),
                                  );
                                },
                              ),
                              Padding(
                                padding: const EdgeInsets.only(left: 8.0),
                                child: ElevatedButton(
                                  onPressed: _ingresarArticulo,
                                  style: ButtonStyle(
                                    backgroundColor: MaterialStateProperty.all<Color>(Colors.black), // Cambia el color de fondo
                                  ),
                                  child: Text('Agregar Artículo'),
                                ),
                                //SizedBox(height: 16),
                              ),
                            ],
                          ),
                        ),
                      ),
                      SizedBox(height: 16),
                      // Sección: Total del Pedido
                      Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Subtotal:',
                                    style: TextStyle(
                                      fontSize: 18, // Tamaño de fuente deseado
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '${_calcularTotalNeto().toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 18, // Tamaño de fuente deseado
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Impuesto:',
                                    style: TextStyle(
                                      fontSize: 18, // Tamaño de fuente deseado
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '${_calcularTotalImpuesto().toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 18, // Tamaño de fuente deseado
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    'Total Pedido:',
                                    style: TextStyle(
                                      fontSize: 18, // Tamaño de fuente deseado
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Text(
                                    '${_calcularTotalPedido().toStringAsFixed(2)}',
                                    style: TextStyle(
                                      fontSize: 18, // Tamaño de fuente deseado
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                              TextField(
                                controller: _comentarioController,
                                focusNode: _comentarioFocusNode,
                                decoration: InputDecoration(
                                  labelText: 'Comentario',
                                  labelStyle: TextStyle(
                                    color: Colors.grey, 
                                  ),
                                  focusedBorder: UnderlineInputBorder(
                                    //borderRadius: BorderRadius.circular(8.0),
                                    borderSide: BorderSide(color: Color(0xCCE30613)),
                                  ),
                                ),
                                maxLength: 2000,
                                maxLines: null,
                              ),

                              Row(
                                mainAxisAlignment: MainAxisAlignment.start,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    'Días de Crédito: ',
                                    style: TextStyle(
                                      fontSize: 18, // Tamaño de fuente deseado
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  Container(
                                    width: 80, // Ancho fijo deseado
                                    height: 34,
                                    child: TextField(
                                      controller: _diasCreditoController,
                                      focusNode: _diasCreditoFocusNode,
                                      keyboardType: TextInputType.number,
                                      textAlign: TextAlign.center, // Centra el contenido verticalmente
                                      decoration: InputDecoration(
                                        labelText: '',
                                        labelStyle: TextStyle(
                                          color: Colors.grey, 
                                        ),
                                        border: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(4.0),
                                          borderSide: BorderSide(color: Colors.grey),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(1.0),
                                          borderSide: BorderSide(color: Color(0xCCE30613)),
                                        ),
                                        contentPadding: EdgeInsets.symmetric(vertical: 4.0, horizontal: 4.0),
                                        
                                      ),
                                      //maxLength: 3,
                                    ),
                                  ),
                                
                                ],
                              ),

                              SizedBox(
                                height: 10,
                              ),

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
                                    onPressed: () => _submitPedido('GUARDAR'),
                                    style: ButtonStyle(
                                      backgroundColor: MaterialStateProperty.all<Color>(Colors.black), // Cambia el color de fondo
                                    ),
                                    child: Text('Guardar'),
                                  ),
                                  ElevatedButton(
                                    //onPressed: _submitPedido('ENVIAR'),
                                    onPressed: () => _submitPedido('ENVIAR'),
                                    style: ButtonStyle(
                                      backgroundColor: MaterialStateProperty.all<Color>(Colors.black), // Cambia el color de fondo
                                    ),
                                    child: Text(' Enviar '),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (_isSending) // Mostrar un indicador de carga mientras se envía el pedido
                Container(
                  color: Colors.black.withOpacity(0.5),
                  child: Center(
                    child: CircularProgressIndicator(
                      color: Color(0xCCE30613),
                      
                    ),
                  ),
                ),
              ],
          ),
        ),
      ),
    );
  }
}

class Articulo {
  static int _contador = 1; // Índice inicial
  static double _descuento = 0;
  
  int indice; // Índice del artículo
  String codigoProducto;
  String nombre;
  String iva;
  double cantidadxBulto;
  double existencia;
  double pedidoVenta;
  double precioMoneda;
  double precioMonedaA;
  double precioMonedaB;
  double precioMonedaC;
  double precioMonedaD;
  double cantidad;
  double totalRenglon;
  String almacen;
  String tarifa;
  double und;
  double bto;
  double precioMonedaWImp;
  double precioMonedaWImpA;
  double precioMonedaWImpB;
  double precioMonedaWImpC;
  double precioMonedaWImpD;
  double totalRenglonWImp;
  double dsctoAdic;
  double dsctoFinal;
  TextEditingController cantidadController = TextEditingController();
  TextEditingController dsctoAdicController = TextEditingController();
  FocusNode cantidadFocusNode = FocusNode(); // FocusNode para el campo de cantidad

  Articulo({
    required this.codigoProducto,
    required this.nombre,
    required this.iva,
    required this.cantidadxBulto,
    required this.existencia,
    required this.pedidoVenta,
    required this.precioMoneda,
    required this.precioMonedaA,
    required this.precioMonedaB,
    required this.precioMonedaC,    
    required this.precioMonedaD,
  }) : indice = _contador++,
       //totalRenglon = roundDouble(precioMoneda*cantidadxBulto,4),
       totalRenglon = precioMoneda - (precioMoneda*(_descuento/100)),
       almacen = '01',
       tarifa = 'A',
       und = 0,
       bto = 0,
       //cantidad = cantidadxBulto,
       cantidad = 1,
       precioMonedaWImp = iva == 'A' ? roundDouble(precioMoneda * 1.16,4) : precioMoneda,
       precioMonedaWImpA = iva == 'A' ? roundDouble(precioMonedaA * 1.16,4) : precioMonedaA,
       precioMonedaWImpB = iva == 'A' ? roundDouble(precioMonedaB * 1.16,4) : precioMonedaB,
       precioMonedaWImpC = iva == 'A' ? roundDouble(precioMonedaC * 1.16,4) : precioMonedaC,
       precioMonedaWImpD = iva == 'A' ? roundDouble(precioMonedaD * 1.16,4) : precioMonedaD,
       //totalRenglonWImp = iva == 'A' ? roundDouble(roundDouble(precioMoneda * 1.16,4)*cantidadxBulto,4) : roundDouble(precioMoneda*cantidadxBulto,4);
       totalRenglonWImp = 0,
       dsctoAdic = _descuento,
       dsctoFinal = _descuento {
         // Asigna los controladores a los valores iniciales
         
         cantidadController.clear();
         //cantidadController.text = cantidad.toStringAsFixed(0);
         
         dsctoAdicController.text = _descuento.toStringAsFixed(0); // Asigna el valor de _descuento al controlador
         //dsctoAdicController.clear();
         //dsctoAdicController.text = dsctoAdic.toInt().toStringAsFixed(0);
       }
  /*
  void sumarCantidad() {
    und++;
    cantidad++;
    totalRenglon = roundDouble(cantidad*precioMoneda,4);
    totalRenglonWImp = roundDouble(cantidad*precioMonedaWImp,4);
  }

  void restarCantidad() {
    und--;
    cantidad--;
    if (und<0){
      und=0;
      cantidad++;
    }
    totalRenglon = roundDouble(cantidad*precioMoneda,4);
    totalRenglonWImp = roundDouble(cantidad*precioMonedaWImp,4);
  }
  */

  void ingresarCantidad(double cantidadIngresada) {
    cantidad=cantidadIngresada;
    totalRenglon = roundDouble(cantidad*precioMoneda,4);
    totalRenglonWImp = roundDouble(cantidad*precioMonedaWImp,4);
  }

  void iniciarItemPedido() {
    _contador = 1;
  }

  /*
  void aplicarDescuento() {
    double descuentoPorcentaje = _descuento / 100;
    double _totalRenglon = roundDouble(cantidad*precioMoneda,4);
    double _totalRenglonWImp = roundDouble(cantidad*precioMonedaWImp,4);

    if (tarifa == 'A') {
      if (dsctoAdic>0){
        descuentoPorcentaje = 1-((1-(_descuento / 100))*(1-(dsctoAdic / 100)));
        //descuentoPorcentaje = _descuento / 100;
        dsctoFinal = roundDouble((descuentoPorcentaje*100),2);
        //dsctoFinal = 38;
      } else {
        dsctoFinal = _descuento;
      }

      totalRenglon = _totalRenglon-(_totalRenglon*descuentoPorcentaje);
      totalRenglonWImp = _totalRenglonWImp-(_totalRenglonWImp*descuentoPorcentaje);
    } else {
      dsctoAdic = 0;
      dsctoFinal = 0; 
    }    
  }
  */

  void aplicarDescuento() {
    double descuentoPorcentaje = _descuento / 100;
    double _totalRenglon = roundDouble(cantidad*precioMoneda,4);
    double _totalRenglonWImp = roundDouble(cantidad*precioMonedaWImp,4);

    //dsctoAdic = descuentoPorcentaje;

    if (tarifa == 'A') {
      if (dsctoAdic>0){
        descuentoPorcentaje = (dsctoAdic / 100);
        //descuentoPorcentaje = _descuento / 100;
        dsctoFinal = roundDouble((descuentoPorcentaje*100),2);
        //dsctoFinal = 38;
      } else {
        dsctoFinal = _descuento;
      }

      totalRenglon = _totalRenglon-(_totalRenglon*descuentoPorcentaje);
      totalRenglonWImp = _totalRenglonWImp-(_totalRenglonWImp*descuentoPorcentaje);
    } else {
      dsctoAdic = 0;
      dsctoFinal = 0; 
    }    
  }

  void aplicarDescuentoGlobal() {
    double descuentoPorcentaje = _descuento / 100;
    double _totalRenglon = roundDouble(cantidad*precioMoneda,4);
    double _totalRenglonWImp = roundDouble(cantidad*precioMonedaWImp,4);

    if (tarifa == 'A') {
      
      descuentoPorcentaje = (_descuento / 100);
      dsctoFinal = _descuento;
      dsctoAdic = _descuento;
      dsctoAdicController.text = _descuento.toStringAsFixed(0); // Asigna el valor de _descuento al controlador
      
      totalRenglon = _totalRenglon-(_totalRenglon*descuentoPorcentaje);
      totalRenglonWImp = _totalRenglonWImp-(_totalRenglonWImp*descuentoPorcentaje);
    } else {
      dsctoAdic = 0;
      dsctoFinal = 0; 
    } 
  }

  void cambiarTarifa() {
    if (tarifa == 'A') {
      precioMoneda = precioMonedaA;
      precioMonedaWImp = precioMonedaWImpA;
    } 
    else if (tarifa == 'B') {
      precioMoneda = precioMonedaB;
      precioMonedaWImp = precioMonedaWImpB;
    }
    else if (tarifa == 'C') {
      precioMoneda = precioMonedaC;
      precioMonedaWImp = precioMonedaWImpC;
    }
    else {
      precioMoneda = precioMonedaD;
      precioMonedaWImp = precioMonedaWImpD;
    }

    totalRenglon = roundDouble(cantidad*precioMoneda,4);
    totalRenglonWImp = roundDouble(cantidad*precioMonedaWImp,4);
  }
}

double roundDouble(double value, int places){ 
  num mod = pow( 10, places); 
  return ((value * mod).round().toDouble() / mod); 
}

String toCamelCase(String text) {
  List<String> words = text.split(' ');
  
  for (int i = 0; i < words.length; i++) {
    if (words[i].isNotEmpty) {
      words[i] = words[i][0].toUpperCase() + words[i].substring(1).toLowerCase();
    }
  }
  
  return words.join(' ');
}