import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'class/cliente.dart'; // Importa la clase Cliente desde el archivo cliente.dart
import 'database_local.dart';

class ClientesPage extends StatelessWidget {
  final String codigoVendedor;

  ClientesPage({required this.codigoVendedor});  
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Color(0xCCE30613), // Cambia el color de la AppBar
        title: Text('Selección de Clientes'),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(
            bottom: Radius.circular(15),
          ),
        ),
      ),
      body: CustomerList(codigoVendedor:codigoVendedor)
      //body: CustomerList()
    );
  }
}

class CustomerList extends StatefulWidget {
  final String codigoVendedor;

  CustomerList({required this.codigoVendedor});
  @override
  _CustomerListState createState() => _CustomerListState();
}

class _CustomerListState extends State<CustomerList> {
  //List<dynamic> _customers = [];
  //List<dynamic> _searchedCustomers = [];
  List<Cliente> _searchedCustomers = [];
  TextEditingController _searchController = TextEditingController();
  List<Cliente> _clientesdb = [];
  DatabaseHelper _databaseHelper = DatabaseHelper();

  dynamic _selectedCustomer;

  void _selectCustomer(dynamic customer) {
    setState(() {
      _selectedCustomer = customer;
    });
  }

  @override
  void initState() {
    super.initState();
    //_fetchCustomers(widget.codigoVendedor);
    _loadClientesdb();
  }

  Future<void> _loadClientesdb() async {
    List<Cliente> clientes = await _databaseHelper.getClientes();

    setState(() {
      _clientesdb = clientes;
      _searchedCustomers = _clientesdb;
    });
  }

  void _search(String query) {
    setState(() {
      _searchedCustomers = _clientesdb
          .where((clienteLista) => clienteLista.nombreBusqueda.toLowerCase().contains(query.toLowerCase()))
          .toList();
    });
  }


  Widget _buildCustomerList() {
    return ListView.builder(
      //controller: _scrollController,
      itemCount: _searchedCustomers.length,
      itemBuilder: (BuildContext context, int index) {
        
        final Cliente clienteLista = _searchedCustomers[index];

        int proximoVencerReal = clienteLista.proximoVencerViewTFecha.difference(DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day)).inDays;

        return GestureDetector(
        onTap: () {
          _selectCustomer(clienteLista);
          Navigator.pop(context, clienteLista); // Retorna el cliente seleccionado
        },
        child: ListTile(
            //title: Text(customer['Nombre - ${widget.codigoVendedor}']),
            title: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child:
                  Text(
                    clienteLista.nombre,
                    style: TextStyle(
                      fontSize: 18, // Tamaño de fuente deseado
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                IconButton(
                  icon: Icon(
                    Icons.info_outline_rounded,
                    color: Colors.grey[500],
                    //size: 18,
                  ),
                  iconSize: 18,
                  padding: EdgeInsets.all(0.0), // Ajusta el relleno interno del botón
                  constraints: BoxConstraints(
                    minWidth: 18,
                    minHeight: 18,
                  ),
                  onPressed: () {
                    final snackBar = SnackBar(
                      content: Text(
                        'Ultima actualización:   ${DateFormat('dd/MM/yyyy hh:mm a').format(clienteLista.fechaSync)}',
                        style: TextStyle(
                          fontSize: 15, // Tamaño de fuente deseado
                          fontWeight: FontWeight.bold,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      duration: Duration(seconds: 3), // Duración del Snackbar
                    );
                    ScaffoldMessenger.of(context).showSnackBar(snackBar);
                  },
                ),
              ],
            ),
            subtitle:  Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Estatus: ',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      //'${clienteLista.estatus}',
                      //clienteLista.estatus == 'A' ? 'ACTIVO ' : 'VENCIDO ',
                      clienteLista.estatus == 'S'
                        ? 'VENCIDO'
                        : proximoVencerReal <= 7 && clienteLista.saldoMonedaTotal>0
                          ? 'POR VENCERSE'
                          : 'ACTIVO',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: clienteLista.estatus == 'S'
                              ? Colors.red
                              : proximoVencerReal <= 7 && clienteLista.saldoMonedaTotal>0
                                ? Color(0xFFFFA500)
                                : Colors.green,
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child:
                      Text(
                        'Código/RIF: ',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child:
                      Text(
                        '${clienteLista.codigoCliente}',
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                //SizedBox(height: 2),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      flex: 1,
                      child:
                      Text(
                        'Dirección: ',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child: Wrap(
                        children: [
                          Text(
                            '${clienteLista.direccion}',
                            style: TextStyle(
                              fontSize: 15,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 2),
                Row(
                  children: [
                    Expanded(
                      flex: 1,
                      child:
                      Text(
                        'Teléfono(s): ',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Expanded(
                      flex: 3,
                      child:
                      Text(
                        '${clienteLista.telefonos}',
                        style: TextStyle(
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Saldo:  ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.left,
                        ),
                        Text(
                          'Vencido:  ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.left,
                        ),
                      ],
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          '${clienteLista.saldoMonedaTotal}',
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '${clienteLista.saldoMonedaVencido}',
                          style: TextStyle(
                            fontSize: 16,
                            color: clienteLista.saldoMonedaVencido > 0 ? Colors.red : Colors.grey[600],
                          ),
                        ),
                      ],
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          //'Limite de Crédito: ',
                          'Prom. Días Pago: ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.left,
                        ),
                        Text(
                          'Próximo Vencer: ',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.left,
                        ),
                      ],
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.start,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          //'${clienteLista.limiteCredito.toStringAsFixed(0)}',
                          '${clienteLista.promedioDiasPagoTyG.toStringAsFixed(0)}',
                          style: TextStyle(
                            fontSize: 16,
                          ),
                        ),
                        Text(
                          '${proximoVencerReal}',
                          style: TextStyle(
                            fontSize: 16,
                            color: proximoVencerReal < 0
                              ? Colors.red
                              : proximoVencerReal <= 7 && clienteLista.saldoMonedaTotal>0
                                ? Color(0xFFFFA500)
                                : Colors.green,
                          ),
                        )
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Fecha Último Pago:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.left,
                    ),
                    Text(
                      '${DateFormat('dd/MM/yyyy').format(clienteLista.ultimoPago)}',
                      style: TextStyle(
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ],
                ),
                //SizedBox(height: 2),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Fecha Último Pedido:',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.left,
                    ),
                    Text(
                      '${DateFormat('dd/MM/yyyy').format(clienteLista.ultimoPedido)}',
                      style: TextStyle(
                        fontSize: 16,
                      ),
                      textAlign: TextAlign.right,
                    ),
                  ],
                ),
                SizedBox(height: 4),
                Divider(
                  height: 1,
                  color: Colors.black,
                ),
                SizedBox(height: 2),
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
            child: TextField(
              controller: _searchController,
              onChanged: _search,
              decoration: InputDecoration(
                labelText: 'Buscar por nombre',
                labelStyle: TextStyle(
                  color: Colors.grey, 
                ),
                focusedBorder: UnderlineInputBorder(
                  borderSide: BorderSide(color: Color(0xCCE30613)), // Cambia el color del borde cuando está seleccionado
                ),
              ),
            ),
          ),
          Expanded(child: _buildCustomerList()),
        ],
      ),
      /*
      floatingActionButton: FloatingActionButton(
        onPressed: () => _loadClientesdb(),
        child: Icon(Icons.refresh),
        backgroundColor: Colors.black,
      ),
      */
    );
  }
}
