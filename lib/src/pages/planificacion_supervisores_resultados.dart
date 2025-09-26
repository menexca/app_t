import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:torescacentro/src/pages/class/vendedor.dart';

import 'class/cliente.dart'; // Importa la clase Cliente desde el archivo cliente.dart
import 'database_local.dart';
import 'package:syncfusion_flutter_charts/charts.dart';

import 'dart:convert'; // Para codificar datos en JSON
import 'package:http/http.dart' as http;
import 'package:smooth_page_indicator/smooth_page_indicator.dart';
import 'class/scrollbehavior.dart';

class PlanificacionesResultado  extends StatelessWidget {
  final String codigoVendedor;
  final String nombreVendedor;
  final List<dynamic> planificaciones;

  PlanificacionesResultado ({
    required this.codigoVendedor, 
    required this.nombreVendedor,
    required this.planificaciones,
  });  

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      
      body: CustomerList(codigoVendedor:codigoVendedor, nombreVendedor:nombreVendedor, planificaciones:planificaciones)
    );
  }
}

class CustomerList extends StatefulWidget {
  final String codigoVendedor;
  final String nombreVendedor;
  final List<dynamic> planificaciones;

  CustomerList ({
    required this.codigoVendedor, 
    required this.nombreVendedor,
    required this.planificaciones,
  });  

  @override
  _CustomerListState createState() => _CustomerListState();
}

class _CustomerListState extends State<CustomerList> {
  //late Cliente clienteSeleccionado;
  DatabaseHelper _databaseHelper = DatabaseHelper();
  int proximoVencerReal = 0;

  NumberFormat formatter = NumberFormat.currency(
    decimalDigits: 2,
    symbol: '\$ ', // Símbolo de la moneda
  );

  final PageController _pageController = PageController();


  @override
  void initState() {
    super.initState();
    //_loadClientesdb();
  }


  //Widget _buildCustomerList(BuildContext context) {
  Widget _buildCustomerList() {    
    return PageView(
      scrollDirection: Axis.vertical, // Desplazamiento vertical
      children: widget.planificaciones.map((clienteSeleccionado) {
        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Text(
                clienteSeleccionado['Nombre'],
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                maxLines: 2, // Limita el texto a dos líneas
                overflow: TextOverflow.ellipsis, // Agrega "..." al final si el texto es muy largo
              )
            ),
            Expanded(
              child: ScrollConfiguration(
                behavior: MyCustomScrollBehavior(),
                child: PageView(
                  controller: _pageController,
                  children: [
                    // Pantalla 1: Información del Cliente
                    Padding(
                      padding: const EdgeInsets.all(12.0),
                      child: SafeArea(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Información del Cliente",
                                    style: Theme.of(context).textTheme.headline6,
                                  ),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.end,
                                    children: [
                                      Icon(
                                        ((double.tryParse(clienteSeleccionado['VentaTorescaPedido']) ?? 0.0) +
                                                (double.tryParse(clienteSeleccionado['VentaGrupoPedido']) ?? 0.0)) >
                                            0
                                            ? Icons.shopping_cart
                                            : Icons.shopping_cart,
                                        color: ((double.tryParse(clienteSeleccionado['VentaTorescaPedido']) ?? 0.0) +
                                                    (double.tryParse(clienteSeleccionado['VentaGrupoPedido']) ?? 0.0)) >
                                                0
                                            ? Colors.green
                                            : Colors.red,
                                      ),
                                      Icon(
                                        Icons.monetization_on,
                                        color: ((clienteSeleccionado['Cobranza'] ?? 0)) == 1
                                            ? Colors.green
                                            : Colors.red,
                                      ),
                                      Icon(
                                        Icons.location_on_rounded,
                                        color: ((clienteSeleccionado['TieneUbicacion'] ?? 'NO')) == 'SI'
                                            ? Colors.green
                                            : Colors.red,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              SizedBox(height: 16),
                              _buildDoubleInfoRow(
                                "Descuento Promedio",
                                "${ clienteSeleccionado['DescuentoPromedio']}%",
                                "Último Descuento",
                                "${ clienteSeleccionado['UltimoDescuento']}%",
                              ),
                              Divider(),
                              _buildDoubleInfoRow(
                                "Días de Crédito Promedio",
                                "${clienteSeleccionado['DiasCreditoPromedio']} días",
                                "Últimos Días de Crédito",
                                "${clienteSeleccionado['UltimoDiasCredito']} días",
                              ),
                              Divider(),
                              Row(
                                children: [
                                  Expanded(
                                    child: _buildPieChart(
                                      "Ventas",
                                      'Toresca',
                                      'Grupo',
                                      double.tryParse(clienteSeleccionado['VentaToresca']) ?? 0.0,
                                      double.tryParse(clienteSeleccionado['VentaGrupo']) ?? 0.0,
                                      Colors.red,
                                      Colors.blue,
                                    ),
                                  ),
                                  Expanded(
                                    child: _buildPieChart(
                                      "Formas de Pago",
                                      'Bs',
                                      '\$',
                                      double.tryParse(clienteSeleccionado['PagoBolivares'].toString()) ?? 0.0,
                                      double.tryParse(clienteSeleccionado['PagoDolares'].toString()) ?? 0.0,
                                      Colors.blue,
                                      Colors.green,
                                    ),
                                  ),
                                  
                                ],
                              ),
                              Divider(),
                              _buildInfoCard("Promedio de Ventas", "${formatter.format(((((double.tryParse(clienteSeleccionado['VentaToresca']) ?? 0.0))+(double.tryParse(clienteSeleccionado['VentaGrupo']) ?? 0.0))/
                              (clienteSeleccionado['MesesConsulta'])))}"),
                              
                              Divider(),
                              _buildDoubleInfoRow(
                                "Periodo de Venta (Días)",
                                clienteSeleccionado['PeriodoVenta'].toStringAsFixed(0),
                                "Frecuencia de Venta (Veces)",
                                clienteSeleccionado['FrecuenciaVenta'].toStringAsFixed(0),
                              ),
                          
                            ],
                          ),
                        ),
                      ),
                    ),

                    // Pantalla 2: Propuesta
                    Padding(
                      padding: const EdgeInsets.all(16.0),
                      child: SafeArea(
                        child: SingleChildScrollView(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    "Propuesta",
                                    style: Theme.of(context).textTheme.headline6,
                                  ),
                                  Text(
                                    "Resultado",
                                    style: Theme.of(context).textTheme.headline6,
                                  ),
                                ],
                              ),
                              SizedBox(height: 12),
                              _buildDoubleInfoRowSpace(
                                "Descuento",
                                "${ clienteSeleccionado['DescuentoPropuesta']}%",
                                "Descuento Pedido",
                                "${ (double.tryParse(clienteSeleccionado['DescuentoPedido']) ?? 0.0).toStringAsFixed(2)}%",
                              ),
                              Divider(),
                              _buildDoubleInfoRowSpace(
                                "Días de Crédito",
                                "${clienteSeleccionado['DiasCreditoPropuesta']} días",
                                "Días de Crédito Pedido",
                                "${clienteSeleccionado['DiasCreditoPedido']} días",
                              ),
                              Divider(),
                              Divider(),
                              _buildDoubleInfoRowSpace(
                                "Venta Toresca",
                                "${clienteSeleccionado['PorcentajeTornilleriaPropuesta']}%",
                                "Venta Toresca Pedido",
                                "${formatter.format((double.tryParse(clienteSeleccionado['VentaTorescaPedido']) ?? 0.0))} / ${((
                                  (double.tryParse(clienteSeleccionado['VentaTorescaPedido']) ?? 0.0)/
                                  (
                                    (
                                      (
                                        (double.tryParse(clienteSeleccionado['VentaTorescaPedido']) ?? 0.0))
                                        +
                                        (double.tryParse(clienteSeleccionado['VentaGrupoPedido']) ?? 0.0))
                                      
                                    )
                                  )*100).toStringAsFixed(2)
                                }%"
                              
                              //"${clienteSeleccionado['VentaTorescaPedido']}",
                              ),
                              Divider(),
                              _buildDoubleInfoRowSpace(
                                "Venta Grupo",
                                "${clienteSeleccionado['PorcentajeHerramientaPropuesta']}%",
                                "Venta Grupo Pedido",
                                "${formatter.format((double.tryParse(clienteSeleccionado['VentaGrupoPedido']) ?? 0.0))} / ${((
                                  (double.tryParse(clienteSeleccionado['VentaGrupoPedido']) ?? 0.0)/
                                  (
                                    (
                                      (
                                        (double.tryParse(clienteSeleccionado['VentaTorescaPedido']) ?? 0.0))
                                        +
                                        (double.tryParse(clienteSeleccionado['VentaGrupoPedido']) ?? 0.0))
                                      
                                    )
                                  )*100).toStringAsFixed(2)
                                }%"
                              ),

                              Divider(),
                              Divider(),
                              _buildDoubleInfoRowSpace(
                                "Cobranza Bolivares",
                                "${clienteSeleccionado['PorcentajeBolivaresPropuesta']}%",
                                "Cobranza Bolivares",
                                //"${clienteSeleccionado['DiasCreditoResultado']} días",
                                "0.00",
                              ),
                              Divider(),
                              _buildDoubleInfoRowSpace(
                                "Cobranza Dolares",
                                "${clienteSeleccionado['PorcentajeDolaresPropuesta']}%",
                                "Cobranza Dolares",
                                //"${clienteSeleccionado['DiasCreditoResultado']}",

                                "0.00",
                              ),
                              
                              SizedBox(
                                height: 15,
                              ),
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Observación: ',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold),
                                  ),

                                  Expanded(
                                    child: Text(
                                      clienteSeleccionado['Observacion'] ?? '',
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
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SmoothPageIndicator(
              controller: _pageController, // El controlador del PageView
              count: 2, // Número de páginas
              effect: WormEffect(
                dotHeight: 10,
                dotWidth: 10,
                activeDotColor: Colors.blue,
                dotColor: Colors.grey,
              ),
            ),
          ],
        );
      }).toList(),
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

  Widget _buildDoubleInfoRowSpace(
      String title1, String value1, String title2, String value2) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
            crossAxisAlignment: CrossAxisAlignment.end,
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
          'Resultados de ${widget.nombreVendedor}',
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