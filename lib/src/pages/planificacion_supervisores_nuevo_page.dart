import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:torescacentro/src/pages/class/vendedor.dart';

import 'class/cliente.dart'; // Importa la clase Cliente desde el archivo cliente.dart
import 'database_local.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import 'dart:convert'; // Para codificar datos en JSON
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart' show kIsWeb;

class ClienteSeleccionadoPage extends StatelessWidget {
  final String codigoCliente;
  final String codigoVendedor;
  final String nombreVendedor;
  final DateTime fechaPlanificacion;

  ClienteSeleccionadoPage({required this.codigoCliente, required this.codigoVendedor, required this.fechaPlanificacion, required this.nombreVendedor});  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: CustomerList(codigoCliente:codigoCliente, codigoVendedor:codigoVendedor, fechaPlanificacion:fechaPlanificacion, nombreVendedor:nombreVendedor)
    );
  }
}

class CustomerList extends StatefulWidget {
  final String codigoCliente;
  final String codigoVendedor;
  final String nombreVendedor;
  final DateTime fechaPlanificacion;

  CustomerList({required this.codigoCliente, required this.codigoVendedor, required this.fechaPlanificacion, required this.nombreVendedor});
  @override
  _CustomerListState createState() => _CustomerListState();
}

class _CustomerListState extends State<CustomerList> {
  late Cliente clienteSeleccionado;
  DatabaseHelper _databaseHelper = DatabaseHelper();
  int proximoVencerReal = 0;

  NumberFormat formatter = NumberFormat.currency(
    decimalDigits: 2,
    symbol: '\$ ', // Símbolo de la moneda
  );

  final TextEditingController descuentoController = TextEditingController();
  final TextEditingController diasCreditoController = TextEditingController();
  final TextEditingController porcentajeCobroBsController = TextEditingController();
  final TextEditingController porcentajeCobroDolaresController = TextEditingController();
  final TextEditingController porcentajeTornilleriaController = TextEditingController();
  final TextEditingController porcentajeHerramientasController = TextEditingController();


  @override
  void initState() {
    super.initState();
    _loadClientesdb();
  }

  Future<void> _loadClientesdb() async {
    late Cliente cliente;

    if (kIsWeb) {
      cliente = await _databaseHelper.getClienteEspecificohttp(widget.codigoCliente);  
      print(widget.codigoCliente);
      print(cliente.nombre);
    }
    else {
      cliente = await _databaseHelper.getClienteEspecifico(widget.codigoCliente);
    }
    

    setState(() {
      clienteSeleccionado = cliente;
      proximoVencerReal = cliente.proximoVencerViewTFecha.difference(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)).inDays;
    });
  }

  // Función para enviar datos al endpoint
  Future<void> guardarPropuesta() async {
    final url = Uri.parse(
        "https://nodejs-mysql-railway-t-production.up.railway.app/GuardarClientePlanificado");

    // Datos del cliente
    final Map<String, dynamic> data = {
      "CodigoCliente": clienteSeleccionado.codigoCliente,
      "Nombre": clienteSeleccionado.nombre,
      //"FechaPlanificacion": widget.fechaPlanificacion,
      "FechaPlanificacion": DateFormat('yyyy-MM-dd HH:mm:ss').format(widget.fechaPlanificacion),
      "Vendedor": widget.codigoVendedor, // Variable que debes definir
      "NombreVendedor": widget.nombreVendedor, // Variable que debes definir
      "DescuentoPromedio": clienteSeleccionado.descuentoPromedio,
      "UltimoDescuento": clienteSeleccionado.ultimoDescuento,
      "DiasCreditoPromedio": clienteSeleccionado.diasCreditoPromedio,
      "UltimoDiasCredito": clienteSeleccionado.ultimoDiasCredito,
      "DiasPagoTyGPromedio": clienteSeleccionado.diasPagoTyGPromedio,
      "UltimoDiasPagoTyG": clienteSeleccionado.ultimoDiasPagoTyG,
      "PagoBolivares": clienteSeleccionado.pagoBolivares,
      "PagoDolares": clienteSeleccionado.pagoDolares,
      "VentaToresca": clienteSeleccionado.ventaToresca,
      "VentaGrupo": clienteSeleccionado.ventaGrupo,
      "MesesConsulta": clienteSeleccionado.mesesConsulta,
      "PeriodoVenta": clienteSeleccionado.periodoVenta,
      "FrecuenciaVenta": clienteSeleccionado.frecuenciaVenta,
      "DescuentoPropuesta": descuentoController.text,
      "DiasCreditoPropuesta": diasCreditoController.text,
      "PorcentajeBolivaresPropuesta": porcentajeCobroBsController.text,
      "PorcentajeDolaresPropuesta": porcentajeCobroDolaresController.text,
      "PorcentajeTornilleriaPropuesta": porcentajeTornilleriaController.text,
      "PorcentajeHerramientaPropuesta": porcentajeHerramientasController.text,
    };

    try {
      final response = await http.post(
        url,
        headers: {"Content-Type": "application/json"},
        body: jsonEncode(data),
      );

      if (response.statusCode == 200) {
        print("Propuesta guardada con éxito.");
        print(response.body);
        
        // Puedes mostrar un mensaje de éxito aquí
        Navigator.pop(context, 'Guardado Con Exito');

      } else {
        print("Error al guardar la propuestaa: ${response.statusCode}");
        print(response.body);
        // Puedes mostrar un mensaje de error aquí
        Navigator.pop(context, 'Error: No Se Guardó');
      }
    } catch (e) {
      print("Error al realizar la solicitud: $e");
      // Manejar errores de red
    }
  }

  Widget _buildCustomerList() {
    return PageView(
      children: [
        
        // Pantalla 1: Información del Cliente
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Información del Cliente",
                    style: Theme.of(context).textTheme.headline6,
                  ),
                  /*
                  SizedBox(height: 16),
                  Text(
                    "${clienteSeleccionado.nombre}",
                    style: TextStyle(fontSize: 18),
                  ),
                  */

                  SizedBox(height: 16),
                  _buildDoubleInfoRow(
                    "Descuento Promedio",
                    "${clienteSeleccionado.descuentoPromedio}%",
                    "Último Descuento",
                    "${clienteSeleccionado.ultimoDescuento}%",
                  ),
                  Divider(),
                  _buildDoubleInfoRow(
                    "Días de Crédito Promedio",
                    "${clienteSeleccionado.diasCreditoPromedio} días",
                    "Últimos Días de Crédito",
                    "${clienteSeleccionado.ultimoDiasCredito} días",
                  ),
                  Divider(),
                  _buildDoubleInfoRow(
                    "Días de Pago Promedio",
                    "${clienteSeleccionado.diasPagoTyGPromedio} días",
                    "Últimos Días de Pago",
                    "${clienteSeleccionado.ultimoDiasPagoTyG} días",
                  ),
                  Divider(),

                   Row(
                    children: [
                      Expanded(
                        child: _buildPieChart(
                          "Ventas",
                          'Toresca',
                          'Grupo',
                          clienteSeleccionado.ventaToresca,
                          clienteSeleccionado.ventaGrupo,
                          Color(0xCCE30613),
                          Color(0xCC2B4A93)
                        ),
                      ),
                      Expanded(
                        child: _buildPieChart(
                          "Formas de Pago",
                          'Bs',
                          '\$',
                          clienteSeleccionado.pagoBolivares,
                          clienteSeleccionado.pagoDolares,
                          Colors.blue,
                          Color.fromARGB(255, 23, 109, 26)
                        ),
                      ),
                      
                    ],
                  ),
                  
                  
                  
                  Divider(),
                  _buildInfoCard("Promedio de Ventas", "${formatter.format(((clienteSeleccionado.ventaToresca+clienteSeleccionado.ventaGrupo)/
                  clienteSeleccionado.mesesConsulta))}"),
                  
                  Divider(),
                  _buildDoubleInfoRow(
                    "Periodo de Venta (Días)",
                    clienteSeleccionado.periodoVenta.toStringAsFixed(0),
                    "Frecuencia de Venta (Veces)",
                    clienteSeleccionado.frecuenciaVenta.toStringAsFixed(0),
                  ),

                  //_buildInfoCard("Periodo de Venta (Días)", clienteSeleccionado.periodoVenta.toStringAsFixed(0)),
                  //_buildInfoCard("Frecuencia de Venta (Veces)", clienteSeleccionado.frecuenciaVenta.toStringAsFixed(0)),
                  
            
                ],
              ),
            ),
          ),
        ),

        // Pantalla 2: Formulario de Propuesta
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: SafeArea(
            child: SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Propuesta",
                    style: Theme.of(context).textTheme.headline6,
                  ),
                  const SizedBox(height: 16),
                  _buildTextField("Descuento a ofrecer",descuentoController),
                  _buildTextField("Días de crédito a otorgar",diasCreditoController),
                  _buildTextField("Porcentaje de cobro (Bs)",porcentajeCobroBsController),
                  _buildTextField("Porcentaje de cobro (\$)",porcentajeCobroDolaresController),
                  _buildTextField("Porcentaje Tornillería",porcentajeTornilleriaController),
                  _buildTextField("Porcentaje Herramientas",porcentajeHerramientasController),
                  const SizedBox(height: 12), // Espacio extra antes del botón
                  Center(
                    child: ElevatedButton(
                      onPressed: () async {
                        await guardarPropuesta();
                      },
                      child: const Text("Guardar Propuesta"),
                    ),
                  ),
                  Text(
                    '${DateFormat('dd/MM/yyyy').format(widget.fechaPlanificacion)}',
                    //widget.fechaPlanificacion.toString(),
                    style: Theme.of(context).textTheme.headline6,
                  ),
                ],
              ),
            ),
          ),
        ),

      ],
    );
  }

  Widget _buildDoubleInfoRow(
      String title1, String value1, String title2, String value2) {
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title1,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15,),
              ),
              Text(value1
              ),
            ],
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title2,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 15,),
              ),
              Text(value2),
            ],
          ),
        ),
      ],
    );
  }



  Widget _buildInfoCard(String title, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
          ),
        ),
        Text(value
        ),
      ],
    );
    /*
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: ListTile(
        title: Text(title),
        trailing: Text(value),
      ),
    );
    */
  }

  

  Widget _buildPieChart(String title, String sub1, String sub2, double valueBs, double valueUsd, Color color1, Color color2) {
    final List<_ChartData> chartData = [
      _ChartData(sub1, valueBs, (valueBs/(valueBs+valueUsd))*100, color1),
      _ChartData(sub2, valueUsd, (valueUsd/(valueBs+valueUsd))*100, color2),
      
    ];

    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8),
      child: Padding(
        padding: const EdgeInsets.all(0),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.start,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            // Título del gráfico
            Text(
              title,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            const SizedBox(height: 8), // Espacio reducido entre título y gráfico
            // Gráfico de torta
            SizedBox(
              height: 180, // Ajusta la altura específica del gráfico
              child: SfCircularChart(
                legend: Legend(
                  isVisible: false, // Desactivamos la leyenda automática
                ),
                series: <CircularSeries>[
                  PieSeries<_ChartData, String>(
                    dataSource: chartData,
                    xValueMapper: (_ChartData data, _) => data.category,
                    yValueMapper: (_ChartData data, _) => data.value,
                    pointColorMapper: (_ChartData data, _) => data.color,
                    dataLabelMapper: (_ChartData data, _) =>
                        '${data.percentage.toStringAsFixed(2)}%', // Porcentaje dentro del gráfico
                    dataLabelSettings: const DataLabelSettings(
                      isVisible: true,
                      textStyle: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                      ),
                      labelPosition: ChartDataLabelPosition.inside,
                    ),
                  ),
                ],
              ),
            ),
            //const SizedBox(height: 8), // Espacio reducido entre gráfico y leyendas
            // Indicadores externos
            Column(
              mainAxisAlignment: MainAxisAlignment.start,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: chartData.map((data) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2.0), // Espacio compacto entre leyendas
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      // Color de la categoría
                      Container(
                        width: 12,
                        height: 12,
                        decoration: BoxDecoration(
                          color: data.color,
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 8),
                      // Monto en Bs o $
                      Text(
                        '${data.category}: ${formatter.format(data.value)}',
                        style: const TextStyle(fontSize: 14),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }

  


  Widget _buildTextField(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          border: OutlineInputBorder(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        //backgroundColor: Colors.white, // Cambia el color de la AppBar
        backgroundColor: Color.fromARGB(169, 227, 6, 21), // Cambia el color de la AppBar
        title: Text(
          clienteSeleccionado.nombre,
          style: TextStyle(
            //fontSize: 18, // Tamaño de fuente deseado
            //fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
        centerTitle: true,
      ),
      body: Column(
        children: [
          Expanded(child: _buildCustomerList()),
        ],
      ),
      
    );
  }
}

class _ChartData {
  final String category;
  final double value; // Valor monetario
  final double percentage; // Porcentaje del total
  final Color color;

  _ChartData(this.category, this.value, this.percentage, this.color);
}