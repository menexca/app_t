import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'class/vendedor.dart'; // Importa la clase Vendedor desde el archivo vendedor.dart
import 'dart:async';
// import 'package:path/path.dart' as path;
// import 'package:sqflite/sqflite.dart' as sqflite;

import 'class/usuario.dart'; // Importa la clase Usuario desde el archivo vendedor.dart
import 'database_local.dart';
import 'package:flutter/foundation.dart' show kIsWeb;

class LoginPage extends StatefulWidget {
  @override
  _LoginPageState createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  TextEditingController _passwordController = TextEditingController();
  TextEditingController _userController = TextEditingController();
  //List<Vendedor> _vendedores = [];
  //List<Vendedor> _vendedoresdb = [];
  List<Usuario> _usuarios = [];
  List<Usuario> _usuariosdb = [];
  Vendedor? selectedVendedor;
  Usuario? savedVendedor;
  //late sqflite.Database _database;
  DatabaseHelper _databaseHelper = DatabaseHelper();

  double _progress = 0.0;
  double _progressVendedores = 0.0;
  double _progressClientes = 0.0;
  double _progressProductos = 0.0;
  // Declarar un Timer
  Timer? _timer;
  String cargando = '';
  String? usuarioActual;
  bool _isOnline = true;

  @override
  void initState() {
    super.initState();
    //_createDatabase();
    saltoInicio();
    _loadUsuarios();
    
    /*
    _userController.text='amogollon';
    _passwordController.text='123';
    login();
    */
  }

  void dispose() {
    _timer?.cancel();  // Cancelar el temporizador en dispose
    super.dispose();
  }
  
  Future<void> saltoInicio() async {
    savedVendedor = await _databaseHelper.getUsuarioObj(); 
    bool? logged = await _databaseHelper.getLogged();

    if (logged != null && logged) {
      Navigator.pushReplacementNamed(
        context,
        'Inicio',
        arguments: savedVendedor,
      );
    }
  }

  Future<void> _loadUsuarios() async {
    try {
      final response = await http.get(Uri.parse(
          'https://nodejs-mysql-railway-t-production.up.railway.app/usuarios'));
      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        List<Usuario> usuarios = [];
        for (var usuarioData in data) {
          Usuario usuario = Usuario(
            usuario: usuarioData['Usuario'].toLowerCase().trim(),
            contrasena: usuarioData['Contrasena'],
            nombreCompleto: usuarioData['NombreCompleto'],
            correoElectronico: usuarioData['CorreoElectronico'],
            fechaRegistro: DateTime.parse(usuarioData['FechaRegistro'].toString()),
            ultimoInicioSesion: DateTime.parse(usuarioData['UltimoInicioSesion'].toString()),
            rol: usuarioData['Rol'],
            estatus: int.parse(usuarioData['Estatus'].toString()),
            codigoVendedor: usuarioData['CodigoVendedor'],
            fechaNacimiento: DateTime.parse(usuarioData['FechaNacimiento'].toString()),
            direccion: usuarioData['Direccion'],
            numeroTelefono: usuarioData['NumeroTelefono'],
            cedula: usuarioData['Cedula'],
            versionInstalada: usuarioData['VersionInstalada'].toString(),
          );

          // Guardar el vendedor en la base de datos
          await _databaseHelper.insertUsuario(usuario);

          usuarios.add(usuario);
        }

        setState(() {
          _usuarios = usuarios;
        });
      } else {
        throw Exception('Failed to fetch Usuarios');
      }
    } catch (error) {
      print('Error al cargar los usuariosss en login: $error');
      List<Usuario> usuarios = await _databaseHelper.getUsuarios();
      setState(() {
        _usuarios = usuarios;
      });
    }
  }

  /*
  void startUpdatingProgress() {
    // Iniciar el Timer para actualizar el progreso cada 1 segundo
    _timer = Timer.periodic(Duration(seconds: 1), (timer) {
      // Obtener el progreso de DatabaseHelper y actualizar _progress
      setState(() {
        _progress = DatabaseHelper.getClientesProgreso();
      });
      print(_progress);
    });
  }
  */

  /*
  void stopUpdatingProgress() {
    // Detener el Timer cuando ya no sea necesario
    _timer?.cancel();
  }
  */

  void login() async {
    String user = _userController.text;
    user = user.toLowerCase().trim();
    String password = _passwordController.text;

    final response = await http.get(Uri.parse(
      'https://nodejs-mysql-railway-t-production.up.railway.app/UsuariosVerificacion/$user/$password'
    ));

    if (response.statusCode == 200) {
      var usuarioData = json.decode(response.body);
      Usuario usuario = Usuario(
        usuario: usuarioData[0]['Usuario'].toLowerCase().trim(),
        contrasena: usuarioData[0]['Contrasena'],
        nombreCompleto: usuarioData[0]['NombreCompleto'],
        correoElectronico: usuarioData[0]['CorreoElectronico'],
        fechaRegistro: DateTime.parse(usuarioData[0]['FechaRegistro'].toString()),
        ultimoInicioSesion: DateTime.parse(usuarioData[0]['UltimoInicioSesion'].toString()),
        rol: usuarioData[0]['Rol'],
        estatus: int.parse(usuarioData[0]['Estatus'].toString()),
        codigoVendedor: usuarioData[0]['CodigoVendedor'],
        fechaNacimiento: DateTime.parse(usuarioData[0]['FechaNacimiento'].toString()),
        direccion: usuarioData[0]['Direccion'],
        numeroTelefono: usuarioData[0]['NumeroTelefono'],
        cedula: usuarioData[0]['Cedula'],
        versionInstalada: usuarioData[0]['VersionInstalada'],
      );

      // Guardar el vendedor en la base de datos
      await _databaseHelper.insertUsuario(usuario);
      
      if (usuario.estatus != 0) {
        // ignore: use_build_context_synchronously
        showDialog(
          context: context,
          barrierDismissible: false, // Impide cerrar el diálogo al hacer clic fuera de él
          builder: (BuildContext context) {
            return StatefulBuilder(
              builder: (BuildContext context, StateSetter setState) {
                
                //Timer.periodic(Duration(seconds: 1), (timer) {
                _timer = Timer.periodic(Duration(seconds: 1), (timer) {
                  if (mounted) {
                    setState(() {

                      _progressVendedores = DatabaseHelper.getVendedoresProgreso();
                      _progressClientes = DatabaseHelper.getClientesProgreso();
                      _progressProductos = DatabaseHelper.getProductosProgreso();

                      if (_progressVendedores < 1) {
                        _progress = _progressVendedores;
                        cargando = 'Cargando Vendedores...';
                      } 
                      else {
                        if (_progressClientes < 1) {
                          _progress = _progressClientes;
                          cargando = 'Cargando Clientes...';
                        } 
                        else {
                          if (_progressProductos < 1) {
                            _progress = _progressProductos;
                            cargando = 'Cargando Productos...';
                          }
                          else {
                            _timer?.cancel(); // Detener el temporizador
                          }                          
                        }
                      }

                      // Verificar si _progressProductos es igual a 1 y cancelar el temporizador si es así
                      if (_progressProductos >= 0.95) {
                        _timer?.cancel(); // Detener el temporizador
                      }
                      
                    }); // Actualizar el estado del widget cada segundo
                  }
                });
                
                // Devuelve el diálogo con el estado actualizado
                return AlertDialog(
                  title: Text('Inicio de sesión',
                    textAlign: TextAlign.center,
                  ),
                  content: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(cargando), 
                      SizedBox(height: 10), // Espacio entre la barra de progreso y el texto

                      //LinearProgressIndicator(), // Barra de carga porcentual
                      Container(
                        height: 25, // Altura deseada para la barra de progreso
                        child: Stack(
                          children: [
                            LinearProgressIndicator(
                              value: _progress, // Valor de progreso actual
                              minHeight: 25, // Altura mínima de la barra de progreso
                              backgroundColor: Colors.grey[300], // Color de fondo de la barra de progreso
                              valueColor: AlwaysStoppedAnimation<Color>(Color(0xFFE30613)), // Color de la barra de progreso
                              semanticsLabel: 'Progreso de carga', // Etiqueta para herramientas de accesibilidad
                              semanticsValue: '${(_progress * 100).toInt()}%', // Valor para herramientas de accesibilidad
                            ),
                            Align(
                              alignment: Alignment.center,
                              child: Text('${(_progress * 100).toStringAsFixed(0)} %',
                                style: TextStyle(
                                  fontSize: 18, 
                                  color: Colors.black, 
                                  //fontWeight: FontWeight.bold
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(height: 10), // Espacio entre la barra de progreso y el texto
                      
                    ],
                  ),
                );
              },
            );
          },
        );

        //startUpdatingProgress();

        try {
          // Llama a Actualiza VendedorActual
          await _databaseHelper.updateVendedorActual(usuario.codigoVendedor);
          // Llama a Actualiza UsuarioActual
          await _databaseHelper.updateUsuarioActual(usuario.usuario);

          try {
            
            if (_isOnline && kIsWeb) {
              // Llama a cargaInicialVendedores
              await _databaseHelper.cargaInicialVendedores();

              // Guarda el valor del online
              await _databaseHelper.updateModo(_isOnline);
            }
            else {
              // Llama a cargaInicialVendedores
              await _databaseHelper.cargaInicialVendedores();
              // Llama a cargaClientes
              await _databaseHelper.cargaInicialClientes();
              // Llama a cargaProductos
              await _databaseHelper.cargaInicialProductos();

              if (kIsWeb) {
                // Guarda el valor del online
                await _databaseHelper.updateModo(false);
              }
            }

            // Actualiza FechaSync
            await _databaseHelper.updateFechaSync();
          } catch (error) {
          }
          
          await _databaseHelper.updateLogged();

          final String? version = await _databaseHelper.getVersionActual();
          //final String version = '1.2.2';
          final actInfoUsuario = {
            'versionInstalada': version,
          };
          
          final response = await http.put(
            Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/actualizarInfoUsuario/${usuario.usuario}'),
            headers: {'Content-Type': 'application/json'},
            body: json.encode(actInfoUsuario),
          );

          if (response.statusCode == 200) {
            final data = json.decode(response.body);
            //await _databaseHelper.updateVersionActual(data[0]["Numero"]);
            await _databaseHelper.updateVersionActual();
            print(data[0]["Numero"]);
          } else {
            throw Exception('Failed to fetch Version');
          }

        } catch (error) {
        }
        
        //stopUpdatingProgress();

        // Cerrando el diálogo
        Navigator.of(context).pop();

        // Redirigir a la página principal de la aplicación
        Navigator.pushReplacementNamed(
          context,
          'Inicio',
          arguments: usuario,
        );
      } else {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Inicio de sesión fallido'),
              content: Text('${user} usuario suspendido'),
              actions: [
                TextButton(
                  child: Text('OK'),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      }

    } else {
      if (response.statusCode == 404) {
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Inicio de sesión fallido'),
              content: Text('${user} usuario no registrado'),
              actions: [
                TextButton(
                  child: Text('OK'),
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                ),
              ],
            );
          },
        );
      } else {
        if (response.statusCode == 401) {
          showDialog(
            context: context,
            builder: (BuildContext context) {
              return AlertDialog(
                title: Text('Inicio de sesión fallido'),
                content: Text('${user} la contraseña es incorrecta.'),
                actions: [
                  TextButton(
                    child: Text('OK'),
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
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/images/fondo-login.jpg'), // Reemplaza 'fondo.jpg' con el nombre de tu imagen
            fit: BoxFit.cover, // Ajusta la imagen para cubrir todo el área del fondo
          ),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(10.0),
                    color: Colors.white.withOpacity(0.15),
                    //color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.grey.withOpacity(0.5),
                        spreadRadius: 2,
                        blurRadius: 5,
                        offset: Offset(0, 3), // changes position of shadow
                      ),
                    ],
                  ),
                  child: Padding(
                    //padding: const EdgeInsets.all(24.0),
                    padding: const EdgeInsets.fromLTRB(24.0, 0.0, 24.0, 8.0),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        //SizedBox(height: 96.0),
                        Image.asset(
                          'assets/images/Inv_A_las_Rocas.png',
                          height: 146, // ajusta la altura de la imagen según tus necesidades
                          width: 303, // ajusta el ancho de la imagen según tus necesidades                          
                        ),
                        SizedBox(height: 16.0),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 48.0,
                              height: 48.0,
                              decoration: BoxDecoration(
                                //borderRadius: BorderRadius.circular(10.0),
                                color: Color(0xFFE30613),
                              ),
                              child: Icon(
                                Icons.person,
                                size: 24.0,
                                color: Colors.white,
                              ),
                            ),
                            Expanded(
                              child: Container(
                                //width: 32.0,
                                height: 48.0,
                                decoration: BoxDecoration(
                                  //borderRadius: BorderRadius.circular(10.0),
                                  color: Colors.white,
                                ),
                                padding: EdgeInsets.only(left: 12.0),
                                child: TextFormField(
                                  controller: _userController,
                                  obscureText: false,
                                  decoration: InputDecoration(
                                    labelText: 'Usuario',
                                    labelStyle: TextStyle(
                                      fontSize: 18, 
                                      color: Colors.black, 
                                      fontWeight: FontWeight.bold
                                    ),
                                    focusedBorder: UnderlineInputBorder(
                                      borderSide: BorderSide(color: Color(0xCCE30613)), // Cambia el color del borde cuando está seleccionado
                                    ),
                                  ),
                                  style: TextStyle(fontSize: 18, color: Colors.black, fontWeight: FontWeight.bold), // Cambia el tamaño, color y negrita del texto ingresado
                                  validator: (value) {
                                    if (value!.isEmpty) {
                                      return 'Por favor, ingresa tu usuario';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.start,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              width: 48.0,
                              height: 48.0,
                              decoration: BoxDecoration(
                                //borderRadius: BorderRadius.circular(10.0),
                                color: Color(0xFFE30613),
                              ),
                              child: Icon(
                                Icons.lock,
                                size: 24.0,
                                color: Colors.white,
                              ),
                            ),
                            Expanded(
                              child: Container(
                                //width: 32.0,
                                height: 48.0,
                                decoration: BoxDecoration(
                                  //borderRadius: BorderRadius.circular(10.0),
                                  color: Colors.white,
                                ),
                                padding: EdgeInsets.only(left: 12.0),
                                child: TextFormField(
                                  controller: _passwordController,
                                  obscureText: true,
                                  decoration: InputDecoration(
                                    labelText: 'Contraseña',
                                    labelStyle: TextStyle(
                                      fontSize: 18, 
                                      color: Colors.black, 
                                      fontWeight: FontWeight.bold
                                    ),
                                    focusedBorder: UnderlineInputBorder(
                                      borderSide: BorderSide(color: Color(0xCCE30613)), // Cambia el color del borde cuando está seleccionado
                                    ),
                                  ),
                                  style: TextStyle(fontSize: 18, color: Colors.black, fontWeight: FontWeight.bold), // Cambia el tamaño, color y negrita del texto ingresado
                                  validator: (value) {
                                    if (value!.isEmpty) {
                                      return 'Por favor, ingresa tu contraseña';
                                    }
                                    return null;
                                  },
                                ),
                              ),
                            ),
                          ],
                        ),
                        SizedBox(height: 16.0),
                        if (kIsWeb)
                          Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              ElevatedButton(
                                onPressed: login,
                                child: Text(
                                  'Iniciar sesión',
                                  style: TextStyle(
                                    fontSize: 18,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                style: ButtonStyle(
                                  backgroundColor: MaterialStateProperty.all<Color>(Colors.black),
                                ),
                              ),
                              SizedBox(width: 16), // Espacio entre los botones
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    'Offline',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: _isOnline ? Colors.grey : Colors.red,
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Switch(
                                    value: _isOnline,
                                    onChanged: (value) {
                                      setState(() {
                                        _isOnline = value;
                                      });
                                    },
                                    activeColor: Colors.green,
                                    inactiveThumbColor: Colors.red,
                                    inactiveTrackColor: Colors.red.withOpacity(0.5),
                                  ),
                                  SizedBox(width: 8),
                                  Text(
                                    'Online',
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: _isOnline ? Colors.green : Colors.grey,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          )
                        else
                          ElevatedButton(
                            onPressed: login,
                            child: Text(
                              'Iniciar sesión',
                              style: TextStyle(
                                fontSize: 18,
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            style: ButtonStyle(
                              backgroundColor: MaterialStateProperty.all<Color>(Colors.black),
                            ),
                          ),

                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),  
      ),
    );
  }
}