import 'package:flutter/material.dart';
import 'drawer_widget.dart'; // Importa el archivo drawer_widget.dart
import 'database_local.dart';
import 'class/pedidorenglon.dart'; // Importa la clase Pedido desde el archivo pedido.dart
import 'class/usuario.dart'; // Importa la clase Usuario desde el archivo usuario.dart
import 'package:intl/intl.dart';
import 'package:fl_chart/fl_chart.dart';
import 'class/vendedor.dart'; // Importa la clase Vendedor desde el archivo vendedor.dart
import 'package:syncfusion_flutter_charts/charts.dart';
import 'dart:math';
import 'package:permission_handler/permission_handler.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:flutter/gestures.dart';
import 'dart:convert'; // Para decodificar JSON
import 'package:http/http.dart' as http; // Para realizar solicitudes HTTP
import '../pages/google_maps.dart';
import '../pages/g_OpenStreetMap.dart';
import 'package:flutter/foundation.dart'; // Importar para usar kIsWeb

class HomePage extends StatelessWidget {
  final List<String> opciones = ['Inicio', 'Clientes', 'Productos', 'Nuevo Pedido','Lista De Pedidos','Pedidos En Espera']; // Opciones del menú

  @override
  Widget build(BuildContext context) {
    final selectedUsuario = ModalRoute.of(context)?.settings.arguments as Usuario;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xCCE30613), // Cambia el color de la AppBar
        //title: Text('Página de Inicio'),
        title: Text(selectedUsuario.rol.toUpperCase()),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(15),
          ),
        ),
      ),
      drawer: DrawerWidget(selectedUsuario: selectedUsuario), // Utiliza el DrawerWidget aquí
      body: HomeList(selectedUsuario: selectedUsuario)
    );
  }
}

 
class HomeList extends StatefulWidget {
  final Usuario selectedUsuario;

  HomeList({required this.selectedUsuario});
  
  @override
  _HomeListState createState() => _HomeListState();
}

class _HomeListState extends State<HomeList> {
  List<dynamic> _Homes = [];
  List<dynamic> _searchedCustomers = [];
  TextEditingController _searchController = TextEditingController();
  ScrollController _scrollController = ScrollController();
  int _loadedCustomersCount = 50;
  List<PedidoRenglonEspera> _vendedoresdb = [];
  DatabaseHelper _databaseHelper = DatabaseHelper();
  Future<String?>? _fechaSyncFuture; // Agregar un Future para almacenar el resultado de obtenerFechaSync
  //Vendedor vendedorIndicadores ; // Variable para almacenar el vendedor
  List<GoalData> _charData = [];
  List<DiasData> _barrasData = [];
  List<SaldoData> _saldoData = [];
  List<DiasData> _diasData = [];
  late TooltipBehavior _tooltipBehavior;
  List<Vendedor> _vendedores = [];
  Vendedor? _selectedCodigoVendedor;
  String _permissionStatus = "Desconocido";

  Vendedor vendedorIndicadores = Vendedor(  
    codigoVendedor: 'V123',
    nombre: 'Juan Pérez',
    zona: 'Zona',
    almacen: '01',
    rif: 'V123456789',
    nit: 'J-123456789',
    cantidadClientes: 1,
    cantidadClientesNuevosMes: 1,
    cantidadPedidosHoy: 1,
    cantidadPedidosMes: 1,
    cantidadClientesAtendidosHoy: 1,
    cantidadClientesAtendidosMes: 1,
    meta: 1.0,
    porcentajeEfectividad: 1.0,
    totalVentaBruta2: 1.0,
    totalDevolucionBruta2: 1.0,
    totalFacturacionBruta2: 1.0,
    porcentajeAlcanzadoMeta: 1.0,
    diasHabilesMes: 1,
    diasHabilesTranscurridos: 1,
    diasHabilesRestantes: 1,
    promedioVentaDiaria: 1.0,
    diferenciaMeta: 1.0,
    objetivoDiario: 1.0,
    saldo: 1.0,
    vencido: 1.0,
    porcentajeSaldoVencido: 1,
    porcentajeVentaVencido: 1,
    supervisadoPor: ' '
  );

  NumberFormat formatter = NumberFormat.currency(
    decimalDigits: 2,
    symbol: '\$ ', // Símbolo de la moneda
  );

  Future<void> _launchUrl(Uri _url) async {
    if (!await launchUrl(_url)) {
      throw 'Could not launch $_url';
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

  /// Método para obtener datos de la API
  Future<List<Map<String, dynamic>>> _fetchPedidosMapa(DateTime fecha, String codigoVendedor) async {
    final String formattedDate = '${fecha.year}-${fecha.month.toString().padLeft(2, '0')}-${fecha.day.toString().padLeft(2, '0')}';
    String endpoint = 'https://nodejs-mysql-railway-tc-production.up.railway.app/mapaPedidos/$codigoVendedor?fecha=$formattedDate';

    try {
      final response = await http.get(Uri.parse(endpoint));

      if (response.statusCode == 200) {
        final List<dynamic> data = json.decode(response.body);
        return List<Map<String, dynamic>>.from(data); // Retorna la lista de pedidos
      } else {
        print('Error al obtener pedidos: ${response.statusCode}');
        return []; // Retorna una lista vacía en caso de error
      }
    } catch (e) {
      print('Error: $e');
      return []; // Retorna una lista vacía en caso de excepción
    }
  }


  
  @override
  void initState() {
    // Aquí asignamos el vendedor con código 'T' como predeterminado
    getVendedorIndicadores();
    _tooltipBehavior = TooltipBehavior(enable: true);
    super.initState();
    _fechaSyncFuture = obtenerFechaSync(); // Asignar el Future a _fechaSyncFuture
    validarSesion();
    _checkPermissionStatus();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _checkPermissionStatus();
  }

  Future<void> validarSesion() async {

    bool? logeado = await _databaseHelper.getLogged();
    print ('dentro de home, ${logeado}');
    if (logeado == null) {
      logeado = true;
    }

    if (!logeado) {
      Navigator.pushNamedAndRemoveUntil(context, 'Login', (route) => false);
    }
    await _databaseHelper.updateVersionActual();

    final String? versionActual = await _databaseHelper.getVersionActual();
    final String? versionDisponible = await _databaseHelper.versionDisponible();
    
    if (versionActual != versionDisponible) {
      // Muestra un aviso de que el producto ya está en la lista
      // ignore: use_build_context_synchronously
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Versión'),
            content: RichText(
              text: TextSpan(
                style: TextStyle(color: Colors.black, fontSize: 16),
                children: [
                  TextSpan(text: '¡La Versión Actual Esta Obsoleta,\nPor Favor '),
                  TextSpan(
                    text: 'Actualizar A La Versión $versionDisponible',
                    style: TextStyle(
                      color: Colors.blue,
                      decoration: TextDecoration.underline,
                    ),
                    recognizer: TapGestureRecognizer()
                      ..onTap = () async {
                        // URL que deseas abrir
                        //const url = 'https://mega.nz/folder/sMlzhaQJ#UXmQGiqvJ-J6SbCrdG72Og';
                        //_abrirURL(url);
                        var url = Uri.parse('https://mega.nz/folder/cFESWZgD#-t2m2xclscTwKoJ9PMp_2A');
                        await _launchUrl(url);
                        
                      },
                  ),
                  TextSpan(text: '!'),
                ],
              ),
            ),
            //content: Text('¡La Versión Actual Esta Obsoleta,\nPor Favor Actualizar A La Versión ${versionDisponible}!'),
            actions: [
              TextButton(
                child: Text('OK',
                  style: TextStyle(color: Colors.red),
                ),
                onPressed: () {
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
    } 

  }

  Future<void> _abrirURL(String url) async {
    if (await canLaunch(url)) {
      await launch(url);
    } else {
      throw 'No se pudo abrir $url';
    }
  }

  Future<void> _checkPermissionStatus() async {
    PermissionStatus status = await Permission.location.status;

    if (status.isDenied || status.isRestricted || status.isPermanentlyDenied) {
      showDialog(
        context: context,
        barrierDismissible: false, // Evitar que el usuario cierre el diálogo haciendo clic fuera de él
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('Permisos'),
            content: Text('Por Favor, activar permiso GPS'),
            actions: [
              TextButton(
                child: Text('OK',
                  style: TextStyle(color: Colors.red),
                ),
                onPressed: () async {
                  await openAppSettings();
                  Navigator.of(context).pop();
                },
              ),
            ],
          );
        },
      );
      /*
      status = await Permission.location.request();
      if (status.isPermanentlyDenied) {
        await openAppSettings();
      }
      */
    }
    setState(() {
      _permissionStatus = status.toString();
      print(status.toString());
    });
  }

  Future<String?> obtenerFechaSync() async {
    return await _databaseHelper.getFechaSync();
  } 

  Future<String> getInternetStatus() async {
    bool hasInternet = await _databaseHelper.checkInternetConnectivity();
    return hasInternet ? 'Hay internet' : 'No hay internet';
  }

  Future<void> getVendedorIndicadores() async {
    Vendedor vendedorActual = await _databaseHelper.getVendedorObj();

    List<Vendedor> vendedoresLista;

    if (widget.selectedUsuario.rol == 'Supervisor'){
      vendedoresLista = await _databaseHelper.getVendedores(widget.selectedUsuario.codigoVendedor);
    } else {
      vendedoresLista = await _databaseHelper.getVendedores('T');
    }
    

    //List<Vendedor> vendedoresLista = await _databaseHelper.getVendedores();

    // Actualiza el estado con el vendedor obtenido
    setState(() {
      vendedorIndicadores = vendedorActual;
      _charData = getCharData();
      _barrasData = getBarrasData();
      _saldoData = getSaldoData();
      _diasData = getDiasData();
      _vendedores = vendedoresLista;
      // _selectedCodigoVendedor = vendedoresLista.firstWhere((vendedor) => vendedor.codigoVendedor == 'T', orElse: () => _vendedores.first);
      _selectedCodigoVendedor = vendedoresLista.firstWhere(
        (vendedor) => vendedor.codigoVendedor == 'T',
        orElse: () {
          // Si no se encuentra ningún vendedor con código 'T', buscar por el código del usuario
          return vendedoresLista.firstWhere(
            (vendedor) => vendedor.codigoVendedor == widget.selectedUsuario.codigoVendedor,
            orElse: () {
              // Si no se encuentra ningún vendedor con el código del usuario, seleccionar el primero de la lista completa
              return _vendedores.first;
            },
          );
        },
      );
    });
  }

  Future<void> getVendedorIndicadoresSelect(String codigoVendedorSelect) async {
    Vendedor vendedorActual = await _databaseHelper.getVendedorObjSelect(codigoVendedorSelect);

    // Actualiza el estado con el vendedor obtenido
    setState(() {
      vendedorIndicadores = vendedorActual;
      _charData = getCharData();
      _barrasData = getBarrasData();
      _saldoData = getSaldoData();
      _diasData = getDiasData();
    });
  }

  List<GoalData> getCharData() {
    final List<GoalData> charData = [
      
      GoalData('Proyeccion', vendedorIndicadores.meta, vendedorIndicadores.promedioVentaDiaria*vendedorIndicadores.diasHabilesMes, Color.fromARGB(255, 223, 220, 40)),
      GoalData('Venta', vendedorIndicadores.meta, vendedorIndicadores.totalFacturacionBruta2, Color(0xFF159898)),
      //GoalData('Venta2', 20000, 4000),
      //GoalData('Venta', 1500),
    ];
    return charData;
  }

  List<DiasData> getBarrasData() {
    final List<DiasData> barrasData = [
      //ClientsData('Clientes', vendedorIndicadores.cantidadClientes, vendedorIndicadores.cantidadClientesAtendidosMes),
      //ClientsData('Cartera\n (${vendedorIndicadores.cantidadClientes}) ', vendedorIndicadores.cantidadClientes, vendedorIndicadores.cantidadClientes),
      DiasData('Nuevos\n (${vendedorIndicadores.cantidadClientesNuevosMes}) ', vendedorIndicadores.cantidadClientes, vendedorIndicadores.cantidadClientesAtendidosMes),
      //GoalData('Venta2', 20000, 4000),
      //GoalData('Venta', 1500),
    ];
    return barrasData;
  }

  List<SaldoData> getSaldoData() {
    final List<SaldoData> saldoData = [
      SaldoData('saldovencido', vendedorIndicadores.saldo, vendedorIndicadores.vencido),
      //SaldoData('saldovencidoNO', vendedorIndicadores.saldo, vendedorIndicadores.saldo),
      //GoalData('Venta2', 20000, 4000),
      //GoalData('Venta', 1500),
    ];
    return saldoData;
  }

  List<DiasData> getDiasData() {
    final List<DiasData> diasData = [
      DiasData('Dias Habiles (${vendedorIndicadores.diasHabilesMes})', vendedorIndicadores.diasHabilesTranscurridos, vendedorIndicadores.diasHabilesRestantes),
      //SaldoData('saldovencidoNO', vendedorIndicadores.saldo, vendedorIndicadores.saldo),
      //GoalData('Venta2', 20000, 4000),
      //GoalData('Venta', 1500),
    ];
    return diasData;
  }

  @override
  Widget build(BuildContext context) {
    final selectedUsuario = ModalRoute.of(context)?.settings.arguments as Usuario?;

    return Scaffold(
      body: Stack(
        children: [
          // Imagen de fondo con opacidad
          Positioned.fill(
            child: Opacity(
              opacity: 0.07, // Ajusta la opacidad según necesites
              child: Image.asset(
                'assets/images/fondo-login.jpg', // Ruta de la imagen en assets
                fit: BoxFit.cover, // Ajusta la imagen al tamaño de la pantalla
              ),
            ),
          ),
          SingleChildScrollView(
            child:
            Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                SizedBox(height: 5),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 10),
                    Expanded(
                      flex: 2,
                      child: Container(
                        padding: EdgeInsets.only(left: 10, right: 5, top: 10, bottom: 1),
                        alignment: Alignment.center,
                        height: 120.0, // Altura deseada del segundo contenedor
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '¡Bienvenido!',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                color: Colors.black, // Color del texto
                                fontWeight: FontWeight.bold, // Texto en negrita
                              ),
                            ),
                            Text(
                              '${selectedUsuario!.nombreCompleto}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 22,
                                color: Colors.black, // Color del texto
                                fontWeight: FontWeight.bold, // Texto en negrita
                              ),
                            ),
                            Row(
                              children: [
                                if (widget.selectedUsuario.rol != 'Vendedor')
                                  Expanded(
                                    child: DropdownButtonFormField<Vendedor>(
                                      value: _selectedCodigoVendedor,
                                      items: _vendedores.map((vendedor) {
                                        return DropdownMenuItem<Vendedor>(
                                          value: vendedor,
                                          child: Text(
                                            '${vendedor.nombre.length > 20 ? vendedor.nombre.substring(0, 20) : vendedor.nombre}',
                                            style: TextStyle(
                                              fontSize: 12.0,
                                              color: Colors.black, // Color del texto
                                            ),
                                          ),
                                        );
                                      }).toList(),
                                      onChanged: (newValue) {
                                        setState(() {
                                          _selectedCodigoVendedor = newValue;
                                          getVendedorIndicadoresSelect(newValue!.codigoVendedor);
                                        });
                                      },
                                      decoration: InputDecoration(
                                        border: InputBorder.none, // Borde vacío
                                      ),
                                    ),
                                  ),
                                SizedBox(width: 10), // Espacio entre el Dropdown y el IconButton
                                IconButton(
                                  icon: Icon(Icons.map, color: Colors.blue), // Ícono del mapa
                                  onPressed: () async {
                                    final nuevaFecha = await _mostrarDialogoFecha(
                                      context, 
                                      fechaInicial: DateTime.now(), // Pasa la fecha actual
                                    );

                                    if (nuevaFecha != null && _selectedCodigoVendedor != null) {
                                      print('Nueva fecha seleccionada: $nuevaFecha');

                                      // Llamar a _fetchPedidosMapa con la fecha seleccionada y el código del vendedor
                                      List<Map<String, dynamic>> listaPlanificacionUnica = await _fetchPedidosMapa(nuevaFecha, _selectedCodigoVendedor!.codigoVendedor);

                                      // Navegar a la pantalla de mapa si hay datos
                                      if (listaPlanificacionUnica.isNotEmpty) {
                                        Navigator.push(
                                          context,
                                          MaterialPageRoute(
                                            builder: (context) => kIsWeb
                                                ? MapaClientesOPS(planificacionesOrdenadas: listaPlanificacionUnica) // Si es Web
                                                : MapaClientes(planificacionesOrdenadas: listaPlanificacionUnica), // Si es Android
                                          ),
                                        );
                                      } else {
                                        // Mostrar alerta si no hay datos
                                        showDialog(
                                          context: context,
                                          builder: (BuildContext context) {
                                            return AlertDialog(
                                              title: Text("Sin datos"),
                                              content: Text("No hay datos para mostrar en el mapa."),
                                              actions: [
                                                TextButton(
                                                  child: Text("Aceptar"),
                                                  onPressed: () {
                                                    Navigator.of(context).pop();
                                                  },
                                                ),
                                              ],
                                            );
                                          },
                                        );
                                      }
                                    }
                                  },
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),


                    Expanded(
                      flex: 1,
                      child: Container(
                        height: 100.0,
                        //color: Colors.green,
                        //padding: EdgeInsets.all(10.0),
                        padding: EdgeInsets.only(left: 10, right: 5, top: 10, bottom: 1),
                        alignment: Alignment.centerRight,
                        child: 
                          Container(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: Colors.black, // Color del borde
                                width: 1.0, // Ancho del borde
                              ),
                            ),
                            child:
                              Image.asset(
                              'assets/images/usuario.jpg', // Reemplaza con la ruta de tu imagen
                              fit: BoxFit.contain, // Ajusta la imagen dentro del contenedor
                            ),
                          ),
                      ),
                    ),
                    SizedBox(width: 25),
                  ],
                ),
                //Text('--------------------------------------data--------------------------------------'),
      /*          
                SizedBox(height: 10),

                //if (vendedorIndicadores != null)
                Text('Código: ${vendedorIndicadores.cantidadClientes}'),
                Text('Total Venta: ${vendedorIndicadores.totalVentaBruta2}'),
                Text('dfs: ${_charData.first.meta} '),
                */
                //SizedBox(height: 5),

                //Text('nombre: ${vendedorIndicadores.nombre}, ${vendedorIndicadores.codigoVendedor}'),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(width: 26.0,),  
                    Expanded(
                      child: Container(
                        //color: Colors.blue, // Color de fondo
                        //padding: EdgeInsets.all(10.0) , // Relleno
                        alignment: Alignment.center,
                        // Altura deseada del segundo contenedor
                        child:
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Column(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Column(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text('Saldo:',
                                        textAlign: TextAlign.left,
                                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
                                        ),
                                        Text('Vencido:',
                                        textAlign: TextAlign.left,
                                        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
                                        ),
                                      ],
                                    ),
                                    Column(
                                      mainAxisAlignment: MainAxisAlignment.start,
                                      crossAxisAlignment: CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '${formatter.format(vendedorIndicadores.saldo)}',
                                          textAlign: TextAlign.right,
                                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
                                        ),
                                        Text(
                                          '${formatter.format(vendedorIndicadores.vencido)}',
                                          textAlign: TextAlign.right,
                                          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                SizedBox(
                                  height: 8,
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.start,
                                  crossAxisAlignment: CrossAxisAlignment.end,
                                  children: [
                                    Icon(
                                      //productoLista.existencia > 0 ? Icons.circle : Icons.circle_outlined,
                                      Icons.circle,
                                      //color: productoLista.existencia > 0 ? Colors.green : Colors.red,
                                      color: Color(0xFF159898),
                                      size: 14,
                                    ),
                                    Text(
                                      'Venta Actual',
                                      textAlign: TextAlign.left,
                                      style: TextStyle(fontSize: 14, color: Colors.black),
                                    ),
                                    SizedBox(
                                      width: 4,
                                    ),
                                    Icon(
                                      //productoLista.existencia > 0 ? Icons.circle : Icons.circle_outlined,
                                      Icons.circle,
                                      //color: productoLista.existencia > 0 ? Colors.green : Colors.red,
                                      color: Color.fromARGB(255, 223, 220, 40),
                                      size: 14,
                                    ),
                                    Text(
                                      'Proyección ',
                                      textAlign: TextAlign.left,
                                      style: TextStyle(fontSize: 14, color: Colors.black),
                                    ),
                                  ],
                                ),
                              ],
                            ),

                            Container(
                              height: 100.0,
                              width: 100.0, 
                              child: 
                              SfCircularChart(
                                margin: EdgeInsets.all(0), // Establece todos los márgenes a cero
                                //title: ChartTitle(text: 'Meta vs Venta'),
                                //legend: Legend(isVisible: true, overflowMode: LegendItemOverflowMode.wrap),
                                tooltipBehavior: _tooltipBehavior,
                                series: <CircularSeries>[
                                  RadialBarSeries<SaldoData, String>(
                                    dataSource: _saldoData,
                                    xValueMapper: (SaldoData data, _) => data.titulo,
                                    yValueMapper: (SaldoData data, _) => data.porcentajevencido,
                                    maximumValue: 100, 
                                    radius: '90%', // El valor máximo es 100, que representa el 100% (la meta del vendedor)
                                    innerRadius: '75%',  // Cambia este valor según tus necesidades para controlar el tamaño del agujero
                                    useSeriesColor: true,
                                    trackOpacity: 0.18,
                                    cornerStyle: CornerStyle.bothCurve, // Opción para redondear las esquinas
                                    dataLabelSettings: DataLabelSettings(
                                      isVisible: true,
                                      labelPosition: ChartDataLabelPosition.outside,
                                      connectorLineSettings: ConnectorLineSettings(
                                                        // Type of the connector line
                                                        type: ConnectorType.curve
                                                    ),
                                      alignment: ChartAlignment.far,
                                      textStyle: TextStyle(
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                        height: 1,
                                      ),
                                      //useSeriesColor: true,
                                    ),
                                    enableTooltip: true,
                                    pointColorMapper: (SaldoData data, _) => Color.fromARGB(255, 152, 21, 21), // Color #159898
                                    dataLabelMapper: (SaldoData data, _) {
                                      // Mostrar el porcentaje y el monto de venta en la etiqueta
                                      //return '${data.porcentajeVenta.toStringAsFixed(2)} %\n \$ ${data.venta.toStringAsFixed(2)}';
                                      return '';

                                    },
                                  )
                                ],
                                // Añadir un Container con el texto en el centro
                                annotations: <CircularChartAnnotation>[
                                  CircularChartAnnotation(
                                    widget: Container(
                                      alignment: Alignment.center,
                                      child: Column(
                                        mainAxisAlignment: MainAxisAlignment.center,
                                        crossAxisAlignment: CrossAxisAlignment.center,
                                        children: [
                                          Text(
                                            'Vencido',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                          ),
                                          Text(
                                            '${formatNumberDecimal(vendedorIndicadores.porcentajeSaldoVencido)} %',
                                            textAlign: TextAlign.center,
                                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            /*
                            Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              children: [
                                Text(
                                  '${formatNumberDecimal(vendedorIndicadores.porcentajeSaldoVencido)} %',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
                                ),
                              ],
                            ),
                            */
                          ],
                        ),
                      ),
                    ),

                    
                    SizedBox(width: 26.0,),
                  ],
                ),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [  
                    Expanded(
                      flex: 2,
                      child: Container(
                        //color: Colors.blue, // Color de fondo
                        //padding: EdgeInsets.all(10.0) , // Relleno
                        alignment: Alignment.center,
                        height: 220.0, // Altura deseada del segundo contenedor
                        child:
                        SfCircularChart(
                          margin: EdgeInsets.all(0), // Establece todos los márgenes a cero
                          //title: ChartTitle(text: 'Meta vs Venta'),
                          //legend: Legend(isVisible: true, overflowMode: LegendItemOverflowMode.wrap),
                          tooltipBehavior: _tooltipBehavior,
                          series: <CircularSeries>[
                            RadialBarSeries<GoalData, String>(
                              //strokeWidth: 10,
                              trackBorderWidth: -25, // Ajusta este valor según tu preferencia para el grosor del aro
                              gap: '3',
                              dataSource: _charData,
                              xValueMapper: (GoalData data, _) => data.titulo,
                              yValueMapper: (GoalData data, _) => data.porcentajeVenta,
                              maximumValue: 100, 
                              radius: '85%', // El valor máximo es 100, que representa el 100% (la meta del vendedor)
                              innerRadius: '80%',  // Cambia este valor según tus necesidades para controlar el tamaño del agujero
                              useSeriesColor: true,
                              trackOpacity: 0.18,
                              cornerStyle: CornerStyle.bothCurve, // Opción para redondear las esquinas
                              dataLabelSettings: DataLabelSettings(
                                isVisible: true,
                                labelPosition: ChartDataLabelPosition.outside,
                                connectorLineSettings: ConnectorLineSettings(
                                                  // Type of the connector line
                                                  type: ConnectorType.curve
                                              ),
                                alignment: ChartAlignment.far,
                                textStyle: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  height: 1,
                                ),
                                //useSeriesColor: true,
                              ),
                              enableTooltip: true,
                              pointColorMapper: (GoalData data, _) => data.color, // Color #159898
                              dataLabelMapper: (GoalData data, _) {
                                // Mostrar el porcentaje y el monto de venta en la etiqueta
                                //return '${data.porcentajeVenta.toStringAsFixed(2)} %\n \$ ${data.venta.toStringAsFixed(2)}';
                                return '\$ ${formatNumberDecimal(data.venta)}';
                              },
                            )
                          ],
                          // Añadir un Container con el texto en el centro
                          annotations: <CircularChartAnnotation>[
                            CircularChartAnnotation(
                              widget: Container(
                                alignment: Alignment.center,
                                child: Column(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Tu Meta',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 12, color: Colors.grey[600]),
                                    ),
                                    Text(
                                      //'${formatter.format(vendedorIndicadores.meta)}',
                                      '\$ ${formatNumber(vendedorIndicadores.meta)}',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.black),
                                    ),
                                    Text(
                                      '${vendedorIndicadores.porcentajeAlcanzadoMeta.toStringAsFixed(2)} %',
                                      textAlign: TextAlign.center,
                                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Colors.black),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    Expanded(
                      flex: 1,
                      child: Container(
                        //width: 40,
                        padding: EdgeInsets.symmetric(vertical: 12, horizontal: 6),
                        decoration: BoxDecoration(
                          color: Colors.white, // Fondo blanco para resaltar
                          borderRadius: BorderRadius.circular(12), // Bordes redondeados
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.1), // Sombra sutil
                              blurRadius: 5,
                              spreadRadius: 2,
                            ),
                          ],
                        ),
                        child: Column(
                          
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            // Pedidos de Hoy
                            Text(
                              'Pedidos Hoy',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                              ),
                            ),
                            SizedBox(height: 2), // Espacio entre los elementos
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Text(
                                  '${vendedorIndicadores.cantidadPedidosHoy}',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue, // Color destacado
                                  ),
                                ),
                                SizedBox(
                                  width: 3,
                                ),
                                Icon(
                                  Icons.arrow_forward, // Icono de flecha hacia adelante
                                  size: 14,
                                  color: Colors.blue, // Color destacado
                                ),
                                SizedBox(
                                  width: 3,
                                ),
                                Text(
                                  '${vendedorIndicadores.cantidadClientesAtendidosHoy}',
                                  style: TextStyle(
                                    fontSize: 24,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.blue, // Color destacado
                                  ),
                                ),
                              ],
                            ),
                            
                            
                            SizedBox(height: 2), // Espacio entre los elementos
                            Divider(color: Colors.grey[300]), // Línea divisoria sutil
                            SizedBox(height: 2),
                            // Pedidos del Mes
                            Text(
                              'Pedidos Mes',
                              style: TextStyle(
                                fontSize: 14,
                                color: Colors.grey[700],
                              ),
                            ),
                            SizedBox(height: 2), // Espacio entre los elementos
                            Text(
                              '${vendedorIndicadores.cantidadPedidosMes}',
                              style: TextStyle(
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                                color: Colors.green, // Color destacado
                              ),
                            ),
                            
                          ],
                        ),
                      ),

                    ),
                    SizedBox(width: 15.0,)
                  ],
                ),

                SizedBox(height: 15.0),
                
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.start,
                      children: [
                        SizedBox(width:20),
                        Text(
                          'Clientes',
                          textAlign: TextAlign.left,
                          style: TextStyle(fontSize: 14, color: Colors.black, fontWeight: FontWeight.bold,),
                        ),
                      ],
                    ),
                    SizedBox(width:42),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        
                        Icon(
                          //productoLista.existencia > 0 ? Icons.circle : Icons.circle_outlined,
                          Icons.circle,
                          //color: productoLista.existencia > 0 ? Colors.green : Colors.red,
                          color: Color(0xFF159898),
                          size: 14,
                        ),
                        Text(
                          'Atendidos  ',
                          textAlign: TextAlign.left,
                          style: TextStyle(fontSize: 14, color: Colors.black),
                        ),
                        SizedBox(
                          width: 4,
                        ),
                        Icon(
                          //productoLista.existencia > 0 ? Icons.circle : Icons.circle_outlined,
                          Icons.circle,
                          //color: productoLista.existencia > 0 ? Colors.green : Colors.red,
                          color: Color.fromARGB(218, 161, 161, 161),
                          size: 14,
                        ),
                        Text(
                          'Pendientes  ',
                          textAlign: TextAlign.left,
                          style: TextStyle(fontSize: 14, color: Colors.black),
                        ),
                      ],
                    ),
                  ],
                ),

                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(width:12),
                    Expanded(
                      child: 
                      Container(
                        height: 50.0,
                        //width: 410,
                        child: SfCartesianChart(
                          enableAxisAnimation: true,
                          plotAreaBorderColor: Colors.white,
                          primaryXAxis: CategoryAxis(
                            axisLine: AxisLine(
                              width: 1,
                              dashArray: <double>[5,5]
                            ),
                          ),
                          primaryYAxis: CategoryAxis(
                            isVisible: false,
                          ),
                          borderColor: Colors.white,
                          borderWidth: 2,
                          // Sets 15 logical pixels as margin for all the 4 sides.
                          margin: EdgeInsets.only(
                            //left: 5.0,
                            //right: 5.0,
                            top: 9.0,
                            bottom: 9.0,
                          ),
                          series: <ChartSeries>[
                            StackedBar100Series<DiasData, String>(
                                dataLabelSettings: DataLabelSettings(isVisible:true),
                                dataSource: _barrasData,
                                xValueMapper: (DiasData data, _) => data.titulo,
                                yValueMapper: (DiasData data, _) => data.diasHabilesRestantes,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(45.0), // Radio para la esquina superior izquierda
                                  topRight: Radius.circular(5.0), // Radio para la esquina superior derecha
                                  bottomLeft: Radius.circular(45.0), // Radio para la esquina inferior izquierda
                                  bottomRight: Radius.circular(5.0), // Radio para la esquina inferior derecha
                                ),
                                //pointColorMapper: (DiasData data, _) => Color.fromARGB(255, 181, 203, 153),
                                //pointColorMapper: (DiasData data, _) => Color(0xFF159898),
                                pointColorMapper: (DiasData data, _) => Color.fromARGB(255, 0, 152, 152),
                                animationDuration: 1000,
                                enableTooltip: true,
                            ),
                            StackedBar100Series<DiasData, String>(
                                dataLabelSettings: DataLabelSettings(isVisible:true),
                                dataSource: _barrasData,
                                xValueMapper: (DiasData data, _) => data.titulo,
                                yValueMapper: (DiasData data, _) => data.diasHabilesTranscurridos-data.diasHabilesRestantes,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(5.0), // Radio para la esquina superior izquierda
                                  topRight: Radius.circular(45.0), // Radio para la esquina superior derecha
                                  bottomLeft: Radius.circular(5.0), // Radio para la esquina inferior izquierda
                                  bottomRight: Radius.circular(45.0), // Radio para la esquina inferior derecha
                                ),
                                pointColorMapper: (DiasData data, _) => Color.fromARGB(218, 161, 161, 161),
                                animationDuration: 1000,
                                enableTooltip: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                    //SizedBox(width: 6,),
                    Text(
                      'Total\n (${vendedorIndicadores.cantidadClientes})',
                      style: TextStyle(
                        fontSize: 12,
                        //fontWeight: FontWeight.bold,
                        color: Colors.grey, // Color destacado
                      ),
                      textAlign: TextAlign.center,
                    ),
                    SizedBox(width: 20,)
                    
                  ],
                ),

                //SizedBox(height: 2), // Espacio entre los elementos
                Divider(color: Colors.grey[350]), // Línea divisoria sutil
                //SizedBox(height: 2),

                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(width:12),
                    Expanded(
                      child: 
                      Container(
                        height: 50.0,
                        //width: 410,
                        child: SfCartesianChart(
                          enableAxisAnimation: true,
                          plotAreaBorderColor: Colors.white,
                          primaryXAxis: CategoryAxis(
                            axisLine: AxisLine(
                              width: 1,
                              dashArray: <double>[5,5]
                            ),
                          ),
                          primaryYAxis: CategoryAxis(
                            isVisible: false,
                          ),
                          borderColor: Colors.white,
                          borderWidth: 2,
                          // Sets 15 logical pixels as margin for all the 4 sides.
                          margin: EdgeInsets.only(
                            //left: 5.0,
                            //right: 5.0,
                            top: 9.0,
                            bottom: 9.0,
                          ),
                          series: <ChartSeries>[
                            StackedBar100Series<DiasData, String>(
                                dataLabelSettings: DataLabelSettings(isVisible:true),
                                dataSource: _diasData,
                                xValueMapper: (DiasData data, _) => data.titulo,
                                yValueMapper: (DiasData data, _) => data.diasHabilesTranscurridos,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(45.0), // Radio para la esquina superior izquierda
                                  topRight: Radius.circular(5.0), // Radio para la esquina superior derecha
                                  bottomLeft: Radius.circular(45.0), // Radio para la esquina inferior izquierda
                                  bottomRight: Radius.circular(5.0), // Radio para la esquina inferior derecha
                                ),
                                //pointColorMapper: (DiasData data, _) => Color.fromARGB(255, 181, 203, 153),
                                //pointColorMapper: (DiasData data, _) => Color(0xFF159898),
                                pointColorMapper: (DiasData data, _) => Color.fromARGB(255, 0, 152, 152),
                                animationDuration: 1000,
                                enableTooltip: true,
                            ),
                            StackedBar100Series<DiasData, String>(
                                dataLabelSettings: DataLabelSettings(isVisible:true),
                                dataSource: _diasData,
                                xValueMapper: (DiasData data, _) => data.titulo,
                                yValueMapper: (DiasData data, _) => data.diasHabilesRestantes,
                                borderRadius: BorderRadius.only(
                                  topLeft: Radius.circular(5.0), // Radio para la esquina superior izquierda
                                  topRight: Radius.circular(45.0), // Radio para la esquina superior derecha
                                  bottomLeft: Radius.circular(5.0), // Radio para la esquina inferior izquierda
                                  bottomRight: Radius.circular(45.0), // Radio para la esquina inferior derecha
                                ),
                                pointColorMapper: (DiasData data, _) => Color.fromARGB(218, 161, 161, 161),
                                animationDuration: 1000,
                                enableTooltip: true,
                            ),
                          ],
                        ),
                      ),
                    ),
                    SizedBox(width: 4,)
                  ],
                ),
                
                Divider(color: Colors.grey[350]), // Línea divisoria sutil

                Container(
                  //alignment: Alignment.center,
                  height: 55.0,
                  //width: 150.0, // Altura deseada del segundo contenedor
                  padding: EdgeInsets.symmetric(horizontal: 30.0),
                  child:
                  Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                'Promedio\nVenta Diaria',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  height: 1,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 10.0),
                              Text(
                                '${formatter.format(vendedorIndicadores.promedioVentaDiaria)}',
                                //'${vendedorIndicadores.promedioVentaDiaria} \$',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  //fontWeight: FontWeight.bold,
                                  height: 1,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                'Diferencia\nMeta',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                  height: 1,
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 10.0),
                              Text(
                                '${formatter.format(vendedorIndicadores.diferenciaMeta)}',
                                //'${vendedorIndicadores.diferenciaMeta} \$',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 15,
                                  //fontWeight: FontWeight.bold,
                                  height: 1,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Text(
                                'Objetivo\nDiario',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  height: 1,  
                                  color: Colors.black,
                                ),
                              ),
                              SizedBox(height: 10.0),
                              Text(
                                '${formatter.format(vendedorIndicadores.objetivoDiario)}',
                                //'${vendedorIndicadores.objetivoDiario} \$',
                                textAlign: TextAlign.center,
                                style: TextStyle(
                                  fontSize: 14,
                                  //fontWeight: FontWeight.bold,
                                  height: 1,
                                  color: Colors.black,
                                ),
                              ),
                            ],
                          ),                    
                        ],
                      ),
                    ],
                  ),
                ),
                
                SizedBox(height: 10),
    /*
                if (widget.codigoVendedor != 'T')
                  SizedBox(height: 10),
    */
                //SizedBox(height: 20),
                
                FutureBuilder<String?>(
                  future: _fechaSyncFuture,
                  builder: (BuildContext context, AsyncSnapshot<String?> snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return CircularProgressIndicator();
                    } else if (snapshot.hasData) {
                      String? fechaSync = snapshot.data;
                      return Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Text(
                            'Última Sincronización:\n${fechaSync != null ? DateFormat('dd/MM/yyyy hh:mm:ss a').format(DateTime.parse(fechaSync)) : 'Fecha de sincronización desconocida'}',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 15,
                            ),
                          ),
                          SizedBox(width: 4,),
                          IconButton(
                            onPressed: () async {
                              showDialog(
                                context: context,
                                barrierDismissible: false, // Impide cerrar el diálogo al hacer clic fuera de él
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: Text('Carga de Datos'),
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Text('Cargando clientes...'), 
                                        Text('Cargando productos...'), 
                                      ],
                                    ),
                                  );
                                },
                              );
                              await _databaseHelper.refrescarInfo();
                              // Aquí puedes realizar otras acciones después de la actualización
                              Navigator.of(context).pop();
                              setState(() {
                                _fechaSyncFuture = obtenerFechaSync();
                              });
                            },
                            icon: Icon(Icons.sync_rounded),
                            iconSize: 30, // Tamaño deseado del icono
                            color: Colors.black,
                          ),
                          SizedBox(width: 2,),
                          IconButton(
                            onPressed: () async {
                              final bool? confirmar = await showDialog<bool>(
                                context: context,
                                builder: (BuildContext context) {
                                  return AlertDialog(
                                    title: Text('Confirmar acción'),
                                    content: Text('¿Estás seguro de que deseas borrar y recargar los productos?'),
                                    actions: [
                                      TextButton(
                                        onPressed: () => Navigator.of(context).pop(false),
                                        child: Text('Cancelar'),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.of(context).pop(true),
                                        child: Text('Sí, continuar'),
                                      ),
                                    ],
                                  );
                                },
                              );

                              if (confirmar == true) {
                                // Mostrar barra de progreso mientras se ejecuta la carga
                                showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (BuildContext context) {
                                    return AlertDialog(
                                      title: Text('Cargando datos...'),
                                      content: Column(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [
                                          Text('Espere mientras se cargan los productos'),
                                          SizedBox(height: 20),
                                          LinearProgressIndicator(),
                                        ],
                                      ),
                                    );
                                  },
                                );

                                await _databaseHelper.forzarCargaProductos();

                                Navigator.of(context).pop(); // Cierra el AlertDialog

                                // Mostrar feedback
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(content: Text('Productos recargados con éxito')),
                                );

                                setState(() {
                                  _fechaSyncFuture = obtenerFechaSync();
                                });
                              }
                            },
                            icon: Icon(Icons.warning),
                            iconSize: 20,
                            color: Colors.black,
                          ),
                        ],
                      );
                    } else {
                      return Text(
                        'Error al obtener la información de sincronización',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          fontSize: 15,
                          color: Colors.red,
                        ),
                      );
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class GoalData {
  GoalData(this.titulo, this.meta, this.venta, this.color);

  final String titulo;
  final double meta;
  final double venta;
  final Color color;

  double get porcentajeVenta {
    return roundDouble((venta/meta)*100 ,2);
    //return roundDouble(4,2);
  }
}

class ClientsData {
  ClientsData(this.titulo, this.carteraClientes, this.clientesAtendidos);

  final String titulo;
  final int carteraClientes;
  final int clientesAtendidos;
  

  double get porcentajeEfectividad {
    return roundDouble((clientesAtendidos/carteraClientes)*100 ,2);
    //return roundDouble(4,2);
  }
}

class SaldoData {
  SaldoData(this.titulo, this.saldo, this.vencido);

  final String titulo;
  final double saldo;
  final double vencido;

  double get porcentajevencido {
    return roundDouble((vencido/saldo)*100 ,2);
    //return roundDouble(4,2);
  }
}

class DiasData {
  DiasData(this.titulo, this.diasHabilesTranscurridos, this.diasHabilesRestantes);

  final String titulo;
  final int diasHabilesTranscurridos;
  final int diasHabilesRestantes;

  double get porcentajeTranscurrido {
    return roundDouble((diasHabilesTranscurridos/(diasHabilesTranscurridos+diasHabilesRestantes))*100 ,2);
    //return roundDouble(4,2);
  }
}

double roundDouble(double value, int places){ 
  num mod = pow( 10, places); 
  return ((value * mod).round().toDouble() / mod); 
}

String formatNumber(double number) {
  final NumberFormat numberFormat = NumberFormat('#,###');
  return numberFormat.format(number);
}

String formatNumberDecimal(double number) {
  number = roundDouble(number,2);
  final NumberFormat numberFormat = NumberFormat('#,###.##');
  return numberFormat.format(number);
}
