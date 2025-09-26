/// Importaciones de paquetes
import 'dart:math';

import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart';

import 'package:path/path.dart' as path;   // para android
import 'package:sqflite/sqflite.dart' as sqflite;   // para android

import 'package:sqflite_common/sqlite_api.dart' as sqlWeb;   // para web
import 'package:sqflite_common_ffi_web/sqflite_ffi_web.dart';   // para web

import 'package:http/http.dart' as http;
import 'dart:convert';
import 'package:intl/intl.dart'; // Importa el paquete intl para formatear fechas

// Importaciones locales
import 'class/vendedor.dart'; // Importa la clase Vendedor desde el archivo vendedor.dart
import 'class/cliente.dart'; // Importa la clase Cliente desde el archivo cliente.dart
import 'class/producto.dart'; // Importa la clase Producto desde el archivo producto.dart
import 'class/pedido.dart'; // Importa la clase Pedido desde el archivo pedido.dart
import 'class/pedidorenglon.dart'; // Importa la clase PedidoRenglon desde el archivo pedidorenglon.dart
import 'class/usuario.dart'; // Importa la clase PedidoRenglon desde el archivo pedidorenglon.dart

import 'package:flutter/foundation.dart' show kIsWeb;

class DatabaseHelper {
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  
  static int _vendedoresTotales = 0;
  static int _vendedoresIngresados = 0;
  static double _vendedoresProgreso = 0;

  static int _clientesTotales = 0;
  static int _clientesIngresados = 0;
  static double _clientesProgreso = 0;

  static int _productosTotales = 0;
  static int _productosIngresados = 0;
  static double _productosProgreso = 0;

  static String _versionInstalada = '1.5.4';
  
  // Métodos para obtener y establecer _vendedoresTotales
  static int getVendedoresTotales() {
    return _vendedoresTotales;
  }

  static void setVendedoresTotales(int value) {
    _vendedoresTotales = value;
  }

  // Métodos para obtener y establecer _vendedoresIngresados
  static int getVendedoresIngresados() {
    return _vendedoresIngresados;
  }

  static void setVendedoresIngresados(int value) {
    _vendedoresIngresados = value;
  }

  // Métodos para obtener y establecer _vendedoresProgreso
  static double getVendedoresProgreso() {
    return _vendedoresProgreso;
  }

  static void setVendedoresProgreso(double value) {
    _vendedoresProgreso = value;
  }

  // Métodos para obtener y establecer _clientesTotales
  static int getClientesTotales() {
    return _clientesTotales;
  }

  static void setClientesTotales(int value) {
    _clientesTotales = value;
  }

  // Métodos para obtener y establecer _clientesIngresados
  static int getClientesIngresados() {
    return _clientesIngresados;
  }

  static void setClientesIngresados(int value) {
    _clientesIngresados = value;
  }

  // Métodos para obtener y establecer _clientesProgreso
  static double getClientesProgreso() {
    return _clientesProgreso;
  }

  static void setClientesProgreso(double value) {
    _clientesProgreso = value;
  }

  // Métodos para obtener y establecer _productosTotales
  static int getProductosTotales() {
    return _productosTotales;
  }

  static void setProductosTotales(int value) {
    _productosTotales = value;
  }

  // Métodos para obtener y establecer _productosIngresados
  static int getProductosIngresados() {
    return _productosIngresados;
  }

  static void setProductosIngresados(int value) {
    _productosIngresados = value;
  }

  // Métodos para obtener y establecer _productosProgreso
  static double getProductosProgreso() {
    return _productosProgreso;
  }

  static void setProductosProgreso(double value) {
    _productosProgreso = value;
  }
  
  factory DatabaseHelper() {
    return _instance;
  }

  DatabaseHelper._internal();

  /*
  Future<bool> tableExists(String tableName, sqflite.Database database) async {
    final result = await database.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='$tableName'",
    );
    return result.isNotEmpty;
  }
  */
  Future<bool> tableExists(String tableName, dynamic database) async {
    if (kIsWeb) {
      // Lógica para la web
      return webTableExists(tableName, database);
    } else {
      // Lógica para otras plataformas
      return mobileTableExists(tableName, database);
    }
  }

  Future<bool> webTableExists(String tableName, sqlWeb.Database database) async {
    final result = await database.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='$tableName'",
    );
    return result.isNotEmpty;
  }

  Future<bool> mobileTableExists(String tableName, sqflite.Database database) async {
    final result = await database.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name='$tableName'",
    );
    return result.isNotEmpty;
  }

  /*



  */


  Future<dynamic> openDatabase() async {
    if (kIsWeb) {
      // Lógica para la web
      return webOpenDatabase();
    } else {
      // Lógica para otras plataformas
      return mobileOpenDatabase();
    }
  }

  //Future<sqflite.Database> openDatabase() async {
  Future<sqflite.Database> mobileOpenDatabase() async {
    final databasesPath = await sqflite.getDatabasesPath();
    final dbPath = path.join(databasesPath, 'toresca3.db');

    final databaseExists = await sqflite.databaseExists(dbPath);
    if (databaseExists) {
      final database = await sqflite.openDatabase(dbPath);


      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tablaUsuario = await database.rawQuery('PRAGMA table_info(usuarios)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExistUser01 = false;
      for (var columnUser01 in tablaUsuario) {
        String nameUser01 = columnUser01['name'];
        if (nameUser01 == 'versionInstalada') {
          isExistUser01 = true;
          break;
        }
      }

      final existsUsuarios01 = await tableExists('usuarios', database);

      if (existsUsuarios01) {
        if (!isExistUser01) {
          await database.rawQuery(
            "drop table usuarios"
          );
        }
      }
      

      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tablaCliente = await database.rawQuery('PRAGMA table_info(clientes)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExistCliente01 = false;
      for (var columnCliente01 in tablaCliente) {
        String nameCliente01 = columnCliente01['name'];
        //if (nameCliente01 == 'ultimaVisita') {
        if (nameCliente01 == 'fechaSync') {
          isExistCliente01 = true;
          break;
        }
      }

      final existsClientes01 = await tableExists('clientes', database);

      if (existsClientes01) {
        if (!isExistCliente01) {
          await database.rawQuery(
            "drop table clientes"
          );
          updateLogout();
        }
      }
      

      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tablaProducto01 = await database.rawQuery('PRAGMA table_info(productos)');

      bool existsFechaSync = false;
      bool existsPrecioMonedaC = false;
      bool existsPrecioMonedaD = false;

      // Verifica si los campos existen
      for (var columnProducto01 in tablaProducto01) {
        String nameProducto01 = columnProducto01['name'];
        if (nameProducto01 == 'fechaSync') {
          existsFechaSync = true;
        } else if (nameProducto01 == 'precioMonedaC') {
          existsPrecioMonedaC = true;
        } if (nameProducto01 == 'precioMonedaD') {
          existsPrecioMonedaD = true;
        }
        
        // Si ya encontramos ambos, salimos del bucle
        if (existsFechaSync && existsPrecioMonedaC && existsPrecioMonedaD) {
          break;
        }
      }

      final existsProductos01 = await tableExists('productos', database);

      // Si la tabla existe PERO falta alguno de los campos, la eliminamos
      if (existsProductos01 && (!existsFechaSync || !existsPrecioMonedaC || !existsPrecioMonedaD)) {
        await database.rawQuery("DROP TABLE productos");
        updateLogout();
      }


      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tablaClientes20250112 = await database.rawQuery('PRAGMA table_info(clientes)');

      // Variables para verificar si existen las columnas
      bool existsFrecuenciaVenta = false;
      bool existsTarifa = false;

      // Verificamos cada columna
      for (var columnCliente in tablaClientes20250112) {
        String nameCliente = columnCliente['name'];
        if (nameCliente == 'frecuenciaVenta') {
          existsFrecuenciaVenta = true;
        } else if (nameCliente == 'tarifa') {
          existsTarifa = true;
        }
        
        // Si ya encontramos ambas, salimos del bucle
        if (existsFrecuenciaVenta && existsTarifa) {
          break;
        }
      }

      final existsClientes20250112 = await tableExists('clientes', database);

      // Si la tabla existe pero falta alguna columna, la eliminamos
      if (existsClientes20250112 && (!existsFrecuenciaVenta || !existsTarifa)) {
        await database.rawQuery("DROP TABLE clientes");
        updateLogout();
      }


      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tablaPedEspera27022025 = await database.rawQuery('PRAGMA table_info(pedidosEspera)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExistPedEspera27022025 = false;
      for (var columnPedEspera27022025 in tablaPedEspera27022025) {
        String namePedEspera27022025 = columnPedEspera27022025['name'];
        if (namePedEspera27022025 == 'latitud') {
          isExistPedEspera27022025 = true;
          break;
        }
      }

      final existsPedEspera27022025 = await tableExists('pedidosEspera', database);

      if (existsPedEspera27022025) {
        if (!isExistPedEspera27022025) {
          await database.rawQuery(
            "drop table pedidosEspera"
          );
          await database.rawQuery(
            "drop table pedidosEsperaTemp"
          );
          updateLogout();
        }
      }



      // Verificar si la tabla "vendedores" existe
      final existsVendedores = await tableExists('vendedores', database);
      // Verificar si la tabla "usuarios" existe
      final existsUsuarios = await tableExists('usuarios', database);
      // Verificar si la tabla "clientes" existe
      final existsClientes = await tableExists('clientes', database);
      // Verificar si la tabla "productos" existe
      final existsProductos = await tableExists('productos', database);
      // Verificar si la tabla "pedidosEspera" existe
      final existsPedidosEspera = await tableExists('pedidosEspera', database);
      // Verificar si la tabla "pedidosRenglonesEspera" existe
      final existsPedidosRenglonesEspera = await tableExists('pedidosRenglonesEspera', database);
      // Verificar si la tabla "contadores" existe
      final existsContadores = await tableExists('contadores', database);
      // Verificar si la tabla "informacion" existe
      final existsInformacion = await tableExists('informacion', database);      
      // Verificar si la tabla "pedidosEsperaTemp" existe
      final existsPedidosEsperaTemp = await tableExists('pedidosEsperaTemp', database);
      // Verificar si la tabla "pedidosRenglonesEsperaTemp" existe
      final existsPedidosRenglonesEsperaTemp = await tableExists('pedidosRenglonesEsperaTemp', database);
      
      if (!existsVendedores) {
        await database.execute(
          "CREATE TABLE vendedores(codigoVendedor TEXT PRIMARY KEY, nombre TEXT, zona TEXT, almacen TEXT, rif TEXT, nit TEXT, cantidadClientes INTEGER, cantidadClientesNuevosMes INTEGER, cantidadPedidosHoy INTEGER, cantidadPedidosMes INTEGER, cantidadClientesAtendidosHoy INTEGER, cantidadClientesAtendidosMes INTEGER, meta REAL, porcentajeEfectividad REAL, totalVentaBruta2 REAL, totalDevolucionBruta2 REAL, totalFacturacionBruta2 REAL, porcentajeAlcanzadoMeta REAL, diasHabilesMes INTEGER, diasHabilesTranscurridos INTEGER, diasHabilesRestantes INTEGER, promedioVentaDiaria REAL, diferenciaMeta REAL, objetivoDiario REAL, saldo REAL, vencido REAL, porcentajeSaldoVencido REAL, porcentajeVentaVencido REAL, supervisadoPor TEXT)",
        );
      }

      if (!existsClientes) {
        await database.execute(
          "CREATE TABLE clientes(codigoCliente TEXT PRIMARY KEY, nombre TEXT, nombreBusqueda TEXT, razonSocial TEXT, direccion TEXT, diasVisita INTEGER, telefonos TEXT, limiteCredito REAL, saldoMonedaTotal REAL, saldoMonedaVencido REAL, ultimoPago TEXT, proximoVencer INTEGER, promedioDiasPagoT INTEGER, promedioDiasPagoG INTEGER, promedioDiasPagoTyG INTEGER, proximoVencerT INTEGER, proximoVencerG INTEGER, proximoVencerTyG INTEGER, estatus TEXT, tarifa TEXT, saldoMonedaTotalT REAL, saldoMonedaTotalG REAL, saldoMonedaTotalTyG REAL, saldoMonedaVencidoT REAL, saldoMonedaVencidoG REAL, saldoMonedaVencidoTyG REAL, ultimoPedido TEXT, ultimaCompra TEXT, ultimaVisita TEXT, fechaSync TEXT, proximoVencerViewTFecha TEXT, proximoVencerViewGFecha TEXT, proximoVencerViewTyGFecha TEXT, descuentoPromedio REAL, ultimoDescuento REAL, diasCreditoPromedio INTEGER, ultimoDiasCredito INTEGER, diasPagoTyGPromedio INTEGER, ultimoDiasPagoTyG INTEGER, pagoBolivares REAL, pagoDolares REAL, ventaToresca REAL, ventaGrupo REAL, mesesConsulta INTEGER, periodoVenta INTEGER, ultimaVenta INTEGER, ultimaVentaFecha TEXT, frecuenciaVenta INTEGER)",
        );
      }
      
      if (!existsProductos) {
        await database.execute(
          "CREATE TABLE productos(codigoProducto TEXT PRIMARY KEY, nombre TEXT, nombreBusqueda TEXT, iva TEXT, cantidadxBulto REAL, existencia REAL, existencia02 REAL, existencia03 REAL, existenciaVenta REAL, pedidoVenta REAL, precioMoneda REAL, codigoGrupo TEXT, marca TEXT, precioMonedaB REAL, fechaSync TEXT, precioMonedaC REAL, precioMonedaD REAL)",
        );
      }

      if (!existsPedidosEspera) {
        await database.execute(
          "CREATE TABLE pedidosEspera(numero TEXT PRIMARY KEY, codigoCliente TEXT, totalNeto REAL, totalImpuesto REAL, totalPedido REAL, vendedor TEXT, comentario TEXT, nombreCliente TEXT, fecha TEXT, nombreVendedor TEXT, estatus TEXT, items INTEGER, bultos REAL, rif TEXT, descuentoGlobal REAL, diasCredito INTEGER, latitud REAL, longitud REAL)"
        );
      }

      if (!existsPedidosRenglonesEspera) {
        await database.execute(
          "CREATE TABLE pedidosRenglonesEspera(numeroCodigoProducto TEXT PRIMARY KEY, numero TEXT, almacen TEXT, cantidad REAL, precioMoneda REAL, totalRenglon REAL, indice INTEGER, tarifa TEXT, codigoProducto TEXT, nombreProducto TEXT, iva TEXT, cantidadxBulto REAL, descuento REAL, dsctoAdic REAL)"
        );
      }

      if (!existsPedidosEsperaTemp) {
        await database.execute(
          "CREATE TABLE pedidosEsperaTemp(numero TEXT PRIMARY KEY, codigoCliente TEXT, totalNeto REAL, totalImpuesto REAL, totalPedido REAL, vendedor TEXT, comentario TEXT, nombreCliente TEXT, fecha TEXT, nombreVendedor TEXT, estatus TEXT, items INTEGER, bultos REAL, rif TEXT, descuentoGlobal REAL, diasCredito INTEGER, latitud REAL, longitud REAL)"
        );
      }

      if (!existsPedidosRenglonesEsperaTemp) {
        await database.execute(
          "CREATE TABLE pedidosRenglonesEsperaTemp(numeroCodigoProducto TEXT PRIMARY KEY, numero TEXT, almacen TEXT, cantidad REAL, precioMoneda REAL, totalRenglon REAL, indice INTEGER, tarifa TEXT, codigoProducto TEXT, nombreProducto TEXT, iva TEXT, cantidadxBulto REAL, descuento REAL, dsctoAdic REAL)"
        );
      }

      if (!existsContadores) {
        await database.execute(
          "CREATE TABLE contadores(documento TEXT PRIMARY KEY, contador TEXT)",
        );
        await database.rawInsert(
          "INSERT INTO contadores (documento, contador) VALUES ('ESP', '00001')"
        );
      }

      if (!existsInformacion) {
        await database.execute(
          "CREATE TABLE informacion(info TEXT PRIMARY KEY, valorText TEXT, valorReal REAL)",
        );
        await database.rawInsert(
          "INSERT INTO informacion (info, valorText) VALUES ('fechaSincronizacion', '2000-01-01 00:00:00')"
        );
        await database.rawInsert(
          "INSERT INTO informacion (info, valorReal) VALUES ('tasaActual', 0.00)"
        );
        await database.rawInsert(
          "INSERT INTO informacion (info, valorText) VALUES ('vendedorActual', 'N')"
        );
        await database.rawInsert(
          "INSERT INTO informacion (info, valorText) VALUES ('logged', 'N')"
        );
        await database.rawInsert(
          "INSERT INTO informacion (info, valorText) VALUES ('usuarioActual', 'N')"
        );
        await database.rawInsert(
          "INSERT INTO informacion (info, valorText) VALUES ('busquedaActual', ' ')"
        );
      }

      if (!existsUsuarios) {
        await database.execute(
          "CREATE TABLE usuarios(usuario TEXT PRIMARY KEY, contrasena TEXT, nombreCompleto TEXT, correoElectronico TEXT, fechaRegistro TEXT, ultimoInicioSesion TEXT, rol TEXT, estatus INTEGER, codigoVendedor TEXT, fechaNacimiento TEXT, direccion TEXT, numeroTelefono TEXT, cedula TEXT, versionInstalada TEXT)"
        );
      }

      

      return database;
    } else {
        // Crear una nueva base de datos con las tablas
        return sqflite.openDatabase(
          dbPath,
          onCreate: (db, version) async {
            print('Creating database...');
            await db.execute(
              "CREATE TABLE vendedores(codigoVendedor TEXT PRIMARY KEY, nombre TEXT, zona TEXT, almacen TEXT, rif TEXT, nit TEXT, cantidadClientes INTEGER, cantidadClientesNuevosMes INTEGER, cantidadPedidosHoy INTEGER, cantidadPedidosMes INTEGER, cantidadClientesAtendidosHoy INTEGER, cantidadClientesAtendidosMes INTEGER, meta REAL, porcentajeEfectividad REAL, totalVentaBruta2 REAL, totalDevolucionBruta2 REAL, totalFacturacionBruta2 REAL, porcentajeAlcanzadoMeta REAL, diasHabilesMes INTEGER, diasHabilesTranscurridos INTEGER, diasHabilesRestantes INTEGER, promedioVentaDiaria REAL, diferenciaMeta REAL, objetivoDiario REAL, saldo REAL, vencido REAL, porcentajeSaldoVencido REAL, porcentajeVentaVencido REAL, supervisadoPor TEXT)",
            );
            await db.execute(
              "CREATE TABLE clientes(codigoCliente TEXT PRIMARY KEY, nombre TEXT, nombreBusqueda TEXT, razonSocial TEXT, direccion TEXT, diasVisita INTEGER, telefonos TEXT, limiteCredito REAL, saldoMonedaTotal REAL, saldoMonedaVencido REAL, ultimoPago TEXT, proximoVencer INTEGER, promedioDiasPagoT INTEGER, promedioDiasPagoG INTEGER, promedioDiasPagoTyG INTEGER, proximoVencerT INTEGER, proximoVencerG INTEGER, proximoVencerTyG INTEGER, estatus TEXT, tarifa TEXT, saldoMonedaTotalT REAL, saldoMonedaTotalG REAL, saldoMonedaTotalTyG REAL, saldoMonedaVencidoT REAL, saldoMonedaVencidoG REAL, saldoMonedaVencidoTyG REAL, ultimoPedido TEXT, ultimaCompra TEXT, ultimaVisita TEXT, fechaSync TEXT, proximoVencerViewTFecha TEXT, proximoVencerViewGFecha TEXT, proximoVencerViewTyGFecha TEXT, descuentoPromedio REAL, ultimoDescuento REAL, diasCreditoPromedio INTEGER, ultimoDiasCredito INTEGER, diasPagoTyGPromedio INTEGER, ultimoDiasPagoTyG INTEGER, pagoBolivares REAL, pagoDolares REAL, ventaToresca REAL, ventaGrupo REAL, mesesConsulta INTEGER, periodoVenta INTEGER, ultimaVenta INTEGER, ultimaVentaFecha TEXT, frecuenciaVenta INTEGER)",
            );
            await db.execute(
              "CREATE TABLE productos(codigoProducto TEXT PRIMARY KEY, nombre TEXT, nombreBusqueda TEXT, iva TEXT, cantidadxBulto REAL, existencia REAL, existencia02 REAL, existencia03 REAL, existenciaVenta REAL, pedidoVenta REAL, precioMoneda REAL, codigoGrupo TEXT, marca TEXT, precioMonedaB REAL, fechaSync TEXT, precioMonedaC REAL, precioMonedaD REAL)",
            );
            await db.execute(
              "CREATE TABLE pedidosEspera(numero TEXT PRIMARY KEY, codigoCliente TEXT, totalNeto REAL, totalImpuesto REAL, totalPedido REAL, vendedor TEXT, comentario TEXT, nombreCliente TEXT, fecha TEXT, nombreVendedor TEXT, estatus TEXT, items INTEGER, bultos REAL, rif TEXT, descuentoGlobal REAL, diasCredito INTEGER, latitud REAL, longitud REAL)"
            );
            await db.execute(
              "CREATE TABLE pedidosRenglonesEspera(numeroCodigoProducto TEXT PRIMARY KEY, numero TEXT, almacen TEXT, cantidad REAL, precioMoneda REAL, totalRenglon REAL, indice INTEGER, tarifa TEXT, codigoProducto TEXT, nombreProducto TEXT, iva TEXT, cantidadxBulto REAL, descuento REAL, dsctoAdic REAL)"
            );
            await db.execute(
              "CREATE TABLE pedidosEsperaTemp(numero TEXT PRIMARY KEY, codigoCliente TEXT, totalNeto REAL, totalImpuesto REAL, totalPedido REAL, vendedor TEXT, comentario TEXT, nombreCliente TEXT, fecha TEXT, nombreVendedor TEXT, estatus TEXT, items INTEGER, bultos REAL, rif TEXT, descuentoGlobal REAL, diasCredito INTEGER, latitud REAL, longitud REAL)"
            );
            await db.execute(
              "CREATE TABLE pedidosRenglonesEsperaTemp(numeroCodigoProducto TEXT PRIMARY KEY, numero TEXT, almacen TEXT, cantidad REAL, precioMoneda REAL, totalRenglon REAL, indice INTEGER, tarifa TEXT, codigoProducto TEXT, nombreProducto TEXT, iva TEXT, cantidadxBulto REAL, descuento REAL, dsctoAdic REAL)"
            );
            await db.execute(
              "CREATE TABLE contadores(documento TEXT PRIMARY KEY, contador TEXT)",
            );
            await db.rawInsert(
              "INSERT INTO contadores (documento, contador) VALUES ('ESP', '00001')"
            );
            await db.execute(
              "CREATE TABLE informacion(info TEXT PRIMARY KEY, valorText TEXT, valorReal REAL)",
            );
            await db.rawInsert(
              "INSERT INTO informacion (info, valorText) VALUES ('fechaSincronizacion', '2000-01-01 00:00:00')"
            );
            await db.rawInsert(
              "INSERT INTO informacion (info, valorReal) VALUES ('tasaActual', 0.00)"
            );
            await db.rawInsert(
              "INSERT INTO informacion (info, valorText) VALUES ('vendedorActual', 'T')"
            );
            await db.rawInsert(
              "INSERT INTO informacion (info, valorText) VALUES ('logged', 'N')"
            );
            await db.rawInsert(
              "INSERT INTO informacion (info, valorText) VALUES ('usuarioActual', 'N')"
            );
            await db.rawInsert(
              "INSERT INTO informacion (info, valorText) VALUES ('busquedaActual', ' ')"
            );
            await db.execute(
              "CREATE TABLE usuarios(usuario TEXT PRIMARY KEY, contrasena TEXT, nombreCompleto TEXT, correoElectronico TEXT, fechaRegistro TEXT, ultimoInicioSesion TEXT, rol TEXT, estatus INTEGER, codigoVendedor TEXT, fechaNacimiento TEXT, direccion TEXT, numeroTelefono TEXT, cedula TEXT, versionInstalada TEXT)"
            );
            print('Database created successfully');
          },
          version: 1,
        );
    }
  }

  Future<sqlWeb.Database> webOpenDatabase() async {
    final dbPath = 'torescaWeb2.db'; // El path puede ser más simple en web

    // Verifica si la base de datos ya existe antes de intentar abrirla
    final databaseExists = await databaseFactoryFfiWeb.databaseExists(dbPath);
    
    if (databaseExists) {
      // Si la base de datos ya existe, simplemente ábrela
      var database = await databaseFactoryFfiWeb.openDatabase(dbPath);
      
      /*
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tableInfo = await database.rawQuery('PRAGMA table_info(productos)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExist = false;
      for (var column in tableInfo) {
        String name = column['name'];
        if (name == 'marca') {
          isExist = true;
          break;
        }
      }

      if (!isExist) {
        await database.rawQuery(
          "drop table productos"
        );
      }

      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tableInfoV = await database.rawQuery('PRAGMA table_info(vendedores)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExist2 = false;
      for (var column2 in tableInfoV) {
        String name2 = column2['name'];
        if (name2 == 'porcentajeVentaVencido') {
          isExist2 = true;
          break;
        }
      }

      if (!isExist2) {
        await database.rawQuery(
          "drop table vendedores"
        );
      }

      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tableInfoC = await database.rawQuery('PRAGMA table_info(clientes)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExist3 = false;
      for (var column3 in tableInfoC) {
        String name3 = column3['name'];
        if (name3 == 'estatus') {
          isExist3 = true;
          break;
        }
      }

      if (!isExist3) {
        await database.rawQuery(
          "drop table clientes"
        );
      }

      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tablePedidosEspera = await database.rawQuery('PRAGMA table_info(pedidosRenglonesEspera)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExist4 = false;
      for (var column4 in tablePedidosEspera) {
        String name4 = column4['name'];
        if (name4 == 'descuento') {
          isExist4 = true;
          break;
        }
      }

      if (!isExist4) {
        await database.rawQuery(
          "drop table pedidosRenglonesEspera"
        );
      }


      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tablePedidosEspera2 = await database.rawQuery('PRAGMA table_info(pedidosEspera)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExist5 = false;
      for (var column5 in tablePedidosEspera2) {
        String name5 = column5['name'];
        if (name5 == 'rif') {
          isExist5 = true;
          break;
        }
      }

      if (!isExist5) {
        await database.rawQuery(
          "drop table pedidosEspera"
        );
      }


      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tablePedidosEspera3 = await database.rawQuery('PRAGMA table_info(pedidosRenglonesEspera)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExist6 = false;
      for (var column6 in tablePedidosEspera3) {
        String name6 = column6['name'];
        if (name6 == 'dsctoAdic') {
          isExist6 = true;
          break;
        }
      }

      if (!isExist6) {
        await database.rawQuery(
          "drop table pedidosRenglonesEspera"
        );
      }



      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tablePedidosEspera4 = await database.rawQuery('PRAGMA table_info(pedidosEspera)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExist7 = false;
      for (var column7 in tablePedidosEspera4) {
        String name7 = column7['name'];
        if (name7 == 'descuentoGlobal') {
          isExist7 = true;
          break;
        }
      }

      if (!isExist7) {
        final existsPedidosEspera2 = await tableExists('pedidosEspera', database);
        if (existsPedidosEspera2) {
          await database.rawQuery(
            "drop table pedidosEspera"
          );
        }
        final existsPedidosEspera3 = await tableExists('pedidosRenglonesEspera', database);
        if (existsPedidosEspera3) {
          await database.rawQuery(
            "drop table pedidosRenglonesEspera"
          );
        }
      }


      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tablaVendedores = await database.rawQuery('PRAGMA table_info(vendedores)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExist8 = false;
      for (var column8 in tablaVendedores) {
        String name8 = column8['name'];
        if (name8 == 'supervisadoPor') {
          isExist8 = true;
          break;
        }
      }

      if (!isExist8) {
        await database.rawQuery(
          "drop table vendedores"
        );
      }

      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tablaPedidosEspera01 = await database.rawQuery('PRAGMA table_info(pedidosEspera)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExist01 = false;
      for (var column01 in tablaPedidosEspera01) {
        String name01 = column01['name'];
        if (name01 == 'diasCredito') {
          isExist01 = true;
          break;
        }
      }

      if (!isExist01) {
        await database.rawQuery(
          "drop table pedidosEspera"
        );
      }

      */


      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tablaUsuario = await database.rawQuery('PRAGMA table_info(usuarios)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExistUser01 = false;
      for (var columnUser01 in tablaUsuario) {
        String nameUser01 = columnUser01['name'];
        if (nameUser01 == 'versionInstalada') {
          isExistUser01 = true;
          break;
        }
      }

      final existsUsuarios01 = await tableExists('usuarios', database);

      if (existsUsuarios01) {
        if (!isExistUser01) {
          await database.rawQuery(
            "drop table usuarios"
          );
        }
      }

      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tablaCliente = await database.rawQuery('PRAGMA table_info(clientes)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExistCliente01 = false;
      for (var columnCliente01 in tablaCliente) {
        String nameCliente01 = columnCliente01['name'];
        if (nameCliente01 == 'ultimaVisita' || nameCliente01 == 'tarifa') {
          isExistCliente01 = true;
          break;
        }
      }

      final existsClientes01 = await tableExists('clientes', database);

      if (existsClientes01) {
        if (!isExistCliente01) {
          await database.rawQuery(
            "drop table clientes"
          );
          updateLogout();
        }
      }
      

      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tablaProducto01 = await database.rawQuery('PRAGMA table_info(productos)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExistProductos01 = false;
      for (var columnProducto01 in tablaProducto01) {
        String nameProducto01 = columnProducto01['name'];
        //if (nameProducto01 == 'ultimaVisita') {
        if (nameProducto01 == 'fechaSync' || nameProducto01 == 'precioMonedaC' || nameProducto01 == 'precioMonedaD') {
          isExistProductos01 = true;
          break;
        }
      }

      final existsProductos01 = await tableExists('productos', database);

      if (existsProductos01) {
        if (!isExistProductos01) {
          await database.rawQuery(
            "drop table productos"
          );
          updateLogout();
        }
      }


      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tablaClientes20250112 = await database.rawQuery('PRAGMA table_info(clientes)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExistClientes20250112 = false;
      for (var columnCliente20250112 in tablaClientes20250112) {
        String nameCliente20250112 = columnCliente20250112['name'];
        if (nameCliente20250112 == 'frecuenciaVenta') {
          isExistClientes20250112 = true;
          break;
        }
      }

      final existsClientes20250112 = await tableExists('clientes', database);

      if (existsClientes20250112) {
        if (!isExistClientes20250112) {
          await database.rawQuery(
            "drop table clientes"
          );
          updateLogout();
        }
      }

      //////////
      // Ejecuta la consulta PRAGMA table_info()
      List<Map<String, dynamic>> tablaPedEspera27022025 = await database.rawQuery('PRAGMA table_info(pedidosEspera)');

      // Busca el nombre del campo en los resultados de la consulta
      bool isExistPedEspera27022025 = false;
      for (var columnPedEspera27022025 in tablaPedEspera27022025) {
        String namePedEspera27022025 = columnPedEspera27022025['name'];
        if (namePedEspera27022025 == 'latitud') {
          isExistPedEspera27022025 = true;
          break;
        }
      }

      final existsPedEspera27022025 = await tableExists('pedidosEspera', database);

      if (existsPedEspera27022025) {
        if (!isExistPedEspera27022025) {
          await database.rawQuery(
            "drop table pedidosEspera"
          );
          await database.rawQuery(
            "drop table pedidosEsperaTemp"
          );
          updateLogout();
        }
      }

      // Verificar si la tabla "vendedores" existe
      final existsVendedores = await tableExists('vendedores', database);
      // Verificar si la tabla "usuarios" existe
      final existsUsuarios = await tableExists('usuarios', database);
      // Verificar si la tabla "clientes" existe
      final existsClientes = await tableExists('clientes', database);
      // Verificar si la tabla "productos" existe
      final existsProductos = await tableExists('productos', database);
      // Verificar si la tabla "pedidosEspera" existe
      final existsPedidosEspera = await tableExists('pedidosEspera', database);
      // Verificar si la tabla "pedidosRenglonesEspera" existe
      final existsPedidosRenglonesEspera = await tableExists('pedidosRenglonesEspera', database);
      // Verificar si la tabla "contadores" existe
      final existsContadores = await tableExists('contadores', database);
      // Verificar si la tabla "informacion" existe
      final existsInformacion = await tableExists('informacion', database);      
      // Verificar si la tabla "pedidosEsperaTemp" existe
      final existsPedidosEsperaTemp = await tableExists('pedidosEsperaTemp', database);
      // Verificar si la tabla "pedidosRenglonesEsperaTemp" existe
      final existsPedidosRenglonesEsperaTemp = await tableExists('pedidosRenglonesEsperaTemp', database);
      
      if (!existsVendedores) {
        await database.execute(
          "CREATE TABLE vendedores(codigoVendedor TEXT PRIMARY KEY, nombre TEXT, zona TEXT, almacen TEXT, rif TEXT, nit TEXT, cantidadClientes INTEGER, cantidadClientesNuevosMes INTEGER, cantidadPedidosHoy INTEGER, cantidadPedidosMes INTEGER, cantidadClientesAtendidosHoy INTEGER, cantidadClientesAtendidosMes INTEGER, meta REAL, porcentajeEfectividad REAL, totalVentaBruta2 REAL, totalDevolucionBruta2 REAL, totalFacturacionBruta2 REAL, porcentajeAlcanzadoMeta REAL, diasHabilesMes INTEGER, diasHabilesTranscurridos INTEGER, diasHabilesRestantes INTEGER, promedioVentaDiaria REAL, diferenciaMeta REAL, objetivoDiario REAL, saldo REAL, vencido REAL, porcentajeSaldoVencido REAL, porcentajeVentaVencido REAL, supervisadoPor TEXT)",
        );
      }

      if (!existsClientes) {
        await database.execute(
          "CREATE TABLE clientes(codigoCliente TEXT PRIMARY KEY, nombre TEXT, nombreBusqueda TEXT, razonSocial TEXT, direccion TEXT, diasVisita INTEGER, telefonos TEXT, limiteCredito REAL, saldoMonedaTotal REAL, saldoMonedaVencido REAL, ultimoPago TEXT, proximoVencer INTEGER, promedioDiasPagoT INTEGER, promedioDiasPagoG INTEGER, promedioDiasPagoTyG INTEGER, proximoVencerT INTEGER, proximoVencerG INTEGER, proximoVencerTyG INTEGER, estatus TEXT, tarifa TEXT, saldoMonedaTotalT REAL, saldoMonedaTotalG REAL, saldoMonedaTotalTyG REAL, saldoMonedaVencidoT REAL, saldoMonedaVencidoG REAL, saldoMonedaVencidoTyG REAL, ultimoPedido TEXT, ultimaCompra TEXT, ultimaVisita TEXT, fechaSync TEXT, proximoVencerViewTFecha TEXT, proximoVencerViewGFecha TEXT, proximoVencerViewTyGFecha TEXT, descuentoPromedio REAL, ultimoDescuento REAL, diasCreditoPromedio INTEGER, ultimoDiasCredito INTEGER, diasPagoTyGPromedio INTEGER, ultimoDiasPagoTyG INTEGER, pagoBolivares REAL, pagoDolares REAL, ventaToresca REAL, ventaGrupo REAL, mesesConsulta INTEGER, periodoVenta INTEGER, ultimaVenta INTEGER, ultimaVentaFecha TEXT, frecuenciaVenta INTEGER)",
        );
      }
      
      if (!existsProductos) {
        await database.execute(
          "CREATE TABLE productos(codigoProducto TEXT PRIMARY KEY, nombre TEXT, nombreBusqueda TEXT, iva TEXT, cantidadxBulto REAL, existencia REAL, existencia02 REAL, existencia03 REAL, existenciaVenta REAL, pedidoVenta REAL, precioMoneda REAL, codigoGrupo TEXT, marca TEXT, precioMonedaB REAL, fechaSync TEXT, precioMonedaC REAL, precioMonedaD REAL)",
        );
      }

      if (!existsPedidosEspera) {
        await database.execute(
          "CREATE TABLE pedidosEspera(numero TEXT PRIMARY KEY, codigoCliente TEXT, totalNeto REAL, totalImpuesto REAL, totalPedido REAL, vendedor TEXT, comentario TEXT, nombreCliente TEXT, fecha TEXT, nombreVendedor TEXT, estatus TEXT, items INTEGER, bultos REAL, rif TEXT, descuentoGlobal REAL, diasCredito INTEGER, latitud REAL, longitud REAL)"
        );
      }

      if (!existsPedidosRenglonesEspera) {
        await database.execute(
          "CREATE TABLE pedidosRenglonesEspera(numeroCodigoProducto TEXT PRIMARY KEY, numero TEXT, almacen TEXT, cantidad REAL, precioMoneda REAL, totalRenglon REAL, indice INTEGER, tarifa TEXT, codigoProducto TEXT, nombreProducto TEXT, iva TEXT, cantidadxBulto REAL, descuento REAL, dsctoAdic REAL)"
        );
      }

      if (!existsPedidosEsperaTemp) {
        await database.execute(
          "CREATE TABLE pedidosEsperaTemp(numero TEXT PRIMARY KEY, codigoCliente TEXT, totalNeto REAL, totalImpuesto REAL, totalPedido REAL, vendedor TEXT, comentario TEXT, nombreCliente TEXT, fecha TEXT, nombreVendedor TEXT, estatus TEXT, items INTEGER, bultos REAL, rif TEXT, descuentoGlobal REAL, diasCredito INTEGER, latitud REAL, longitud REAL)"
        );
      }

      if (!existsPedidosRenglonesEsperaTemp) {
        await database.execute(
          "CREATE TABLE pedidosRenglonesEsperaTemp(numeroCodigoProducto TEXT PRIMARY KEY, numero TEXT, almacen TEXT, cantidad REAL, precioMoneda REAL, totalRenglon REAL, indice INTEGER, tarifa TEXT, codigoProducto TEXT, nombreProducto TEXT, iva TEXT, cantidadxBulto REAL, descuento REAL, dsctoAdic REAL)"
        );
      }

      if (!existsContadores) {
        await database.execute(
          "CREATE TABLE contadores(documento TEXT PRIMARY KEY, contador TEXT)",
        );
        await database.rawInsert(
          "INSERT INTO contadores (documento, contador) VALUES ('ESP', '00001')"
        );
      }

      if (!existsInformacion) {
        await database.execute(
          "CREATE TABLE informacion(info TEXT PRIMARY KEY, valorText TEXT, valorReal REAL)",
        );
        await database.rawInsert(
          "INSERT INTO informacion (info, valorText) VALUES ('fechaSincronizacion', '2000-01-01 00:00:00')"
        );
        await database.rawInsert(
          "INSERT INTO informacion (info, valorReal) VALUES ('tasaActual', 0.00)"
        );
        await database.rawInsert(
          "INSERT INTO informacion (info, valorText) VALUES ('vendedorActual', 'N')"
        );
        await database.rawInsert(
          "INSERT INTO informacion (info, valorText) VALUES ('logged', 'N')"
        );
        await database.rawInsert(
          "INSERT INTO informacion (info, valorText) VALUES ('usuarioActual', 'N')"
        );
        await database.rawInsert(
          "INSERT INTO informacion (info, valorText) VALUES ('busquedaActual', ' ')"
        );
      }

      if (!existsUsuarios) {
        await database.execute(
          "CREATE TABLE usuarios(usuario TEXT PRIMARY KEY, contrasena TEXT, nombreCompleto TEXT, correoElectronico TEXT, fechaRegistro TEXT, ultimoInicioSesion TEXT, rol TEXT, estatus INTEGER, codigoVendedor TEXT, fechaNacimiento TEXT, direccion TEXT, numeroTelefono TEXT, cedula TEXT, versionInstalada TEXT)"
        );
      }

      

      return database;
    } else {
      // Crear una nueva base de datos con las tablas si no existe
        var db = await databaseFactoryFfiWeb.openDatabase(dbPath,
          options: sqlWeb.OpenDatabaseOptions(
            version: 1,
            onCreate: (db, version) async {
            // Aquí se ejecutan las sentencias SQL para crear las tablas
            print('Creating database...');

            await db.execute(
              "CREATE TABLE vendedores(codigoVendedor TEXT PRIMARY KEY, nombre TEXT, zona TEXT, almacen TEXT, rif TEXT, nit TEXT, cantidadClientes INTEGER, cantidadClientesNuevosMes INTEGER, cantidadPedidosHoy INTEGER, cantidadPedidosMes INTEGER, cantidadClientesAtendidosHoy INTEGER, cantidadClientesAtendidosMes INTEGER, meta REAL, porcentajeEfectividad REAL, totalVentaBruta2 REAL, totalDevolucionBruta2 REAL, totalFacturacionBruta2 REAL, porcentajeAlcanzadoMeta REAL, diasHabilesMes INTEGER, diasHabilesTranscurridos INTEGER, diasHabilesRestantes INTEGER, promedioVentaDiaria REAL, diferenciaMeta REAL, objetivoDiario REAL, saldo REAL, vencido REAL, porcentajeSaldoVencido REAL, porcentajeVentaVencido REAL, supervisadoPor TEXT)",
            );
            await db.execute(
              "CREATE TABLE clientes(codigoCliente TEXT PRIMARY KEY, nombre TEXT, nombreBusqueda TEXT, razonSocial TEXT, direccion TEXT, diasVisita INTEGER, telefonos TEXT, limiteCredito REAL, saldoMonedaTotal REAL, saldoMonedaVencido REAL, ultimoPago TEXT, proximoVencer INTEGER, promedioDiasPagoT INTEGER, promedioDiasPagoG INTEGER, promedioDiasPagoTyG INTEGER, proximoVencerT INTEGER, proximoVencerG INTEGER, proximoVencerTyG INTEGER, estatus TEXT, tarifa TEXT, saldoMonedaTotalT REAL, saldoMonedaTotalG REAL, saldoMonedaTotalTyG REAL, saldoMonedaVencidoT REAL, saldoMonedaVencidoG REAL, saldoMonedaVencidoTyG REAL, ultimoPedido TEXT, ultimaCompra TEXT, ultimaVisita TEXT, fechaSync TEXT, proximoVencerViewTFecha TEXT, proximoVencerViewGFecha TEXT, proximoVencerViewTyGFecha TEXT, descuentoPromedio REAL, ultimoDescuento REAL, diasCreditoPromedio INTEGER, ultimoDiasCredito INTEGER, diasPagoTyGPromedio INTEGER, ultimoDiasPagoTyG INTEGER, pagoBolivares REAL, pagoDolares REAL, ventaToresca REAL, ventaGrupo REAL, mesesConsulta INTEGER, periodoVenta INTEGER, ultimaVenta INTEGER, ultimaVentaFecha TEXT, frecuenciaVenta INTEGER)",
            );
            await db.execute(
              "CREATE TABLE productos(codigoProducto TEXT PRIMARY KEY, nombre TEXT, nombreBusqueda TEXT, iva TEXT, cantidadxBulto REAL, existencia REAL, existencia02 REAL, existencia03 REAL, existenciaVenta REAL, pedidoVenta REAL, precioMoneda REAL, codigoGrupo TEXT, marca TEXT, precioMonedaB REAL, fechaSync TEXT, precioMonedaC REAL, precioMonedaD REAL)",
            );
            await db.execute(
              "CREATE TABLE pedidosEspera(numero TEXT PRIMARY KEY, codigoCliente TEXT, totalNeto REAL, totalImpuesto REAL, totalPedido REAL, vendedor TEXT, comentario TEXT, nombreCliente TEXT, fecha TEXT, nombreVendedor TEXT, estatus TEXT, items INTEGER, bultos REAL, rif TEXT, descuentoGlobal REAL, diasCredito INTEGER, latitud REAL, longitud REAL)"
            );
            await db.execute(
              "CREATE TABLE pedidosRenglonesEspera(numeroCodigoProducto TEXT PRIMARY KEY, numero TEXT, almacen TEXT, cantidad REAL, precioMoneda REAL, totalRenglon REAL, indice INTEGER, tarifa TEXT, codigoProducto TEXT, nombreProducto TEXT, iva TEXT, cantidadxBulto REAL, descuento REAL, dsctoAdic REAL)"
            );
            await db.execute(
              "CREATE TABLE pedidosEsperaTemp(numero TEXT PRIMARY KEY, codigoCliente TEXT, totalNeto REAL, totalImpuesto REAL, totalPedido REAL, vendedor TEXT, comentario TEXT, nombreCliente TEXT, fecha TEXT, nombreVendedor TEXT, estatus TEXT, items INTEGER, bultos REAL, rif TEXT, descuentoGlobal REAL, diasCredito INTEGER, latitud REAL, longitud REAL)"
            );
            await db.execute(
              "CREATE TABLE pedidosRenglonesEsperaTemp(numeroCodigoProducto TEXT PRIMARY KEY, numero TEXT, almacen TEXT, cantidad REAL, precioMoneda REAL, totalRenglon REAL, indice INTEGER, tarifa TEXT, codigoProducto TEXT, nombreProducto TEXT, iva TEXT, cantidadxBulto REAL, descuento REAL, dsctoAdic REAL)"
            );
            await db.execute(
              "CREATE TABLE contadores(documento TEXT PRIMARY KEY, contador TEXT)",
            );
            await db.rawInsert(
              "INSERT INTO contadores (documento, contador) VALUES ('ESP', '00001')"
            );
            await db.execute(
              "CREATE TABLE informacion(info TEXT PRIMARY KEY, valorText TEXT, valorReal REAL)",
            );
            await db.rawInsert(
              "INSERT INTO informacion (info, valorText) VALUES ('fechaSincronizacion', '2000-01-01 00:00:00')"
            );
            await db.rawInsert(
              "INSERT INTO informacion (info, valorReal) VALUES ('tasaActual', 0.00)"
            );
            await db.rawInsert(
              "INSERT INTO informacion (info, valorText) VALUES ('vendedorActual', 'T')"
            );
            await db.rawInsert(
              "INSERT INTO informacion (info, valorText) VALUES ('logged', 'N')"
            );
            await db.rawInsert(
              "INSERT INTO informacion (info, valorText) VALUES ('usuarioActual', 'N')"
            );
            await db.rawInsert(
              "INSERT INTO informacion (info, valorText) VALUES ('busquedaActual', ' ')"
            );
            await db.execute(
              "CREATE TABLE usuarios(usuario TEXT PRIMARY KEY, contrasena TEXT, nombreCompleto TEXT, correoElectronico TEXT, fechaRegistro TEXT, ultimoInicioSesion TEXT, rol TEXT, estatus INTEGER, codigoVendedor TEXT, fechaNacimiento TEXT, direccion TEXT, numeroTelefono TEXT, cedula TEXT, versionInstalada TEXT)"
            );
            print('Database created successfully');
          },
        ));
      return db;
    }
  }

 
  Future<void> insertVendedor(Vendedor vendedor) async {
    final db = await openDatabase();

    if (kIsWeb) {
      // Lógica para la web
      await db.insert(
        'vendedores',
        vendedor.toMap(),
        conflictAlgorithm: sqlWeb.ConflictAlgorithm.replace,
      );
    } else {
      // Lógica para otras plataformas
      await db.insert(
        'vendedores',
        vendedor.toMap(),
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
    }    
  }

  Future<void> cargaVendedores(String fechaRefresh) async {
    //print('${codigoVendedor} ');
    //String? fechaSincronizacion = fechaRefresh;
    String? fechaSincronizacion = await getFechaSync();

    if (fechaRefresh!='carga'){
      if (fechaSincronizacion != null) {
      DateTime fecha1 = DateFormat('yyyy-MM-dd HH:mm:ss').parse(fechaSincronizacion);
      DateTime fecha2 = DateFormat('yyyy-MM-dd HH:mm:ss').parse(fechaRefresh);

      // Ahora puedes comparar las fechas
      int comparacion = fecha1.compareTo(fecha2);

      if (comparacion < 0) {
        print('fechaSincronizacion es más antigua que fechaRefresh: ${fechaSincronizacion}');
      } else if (comparacion > 0) {
        print('fechaRefresh es más antigua que fechaSincronizacion: ${fechaRefresh}');
        fechaSincronizacion = fechaRefresh;
      } else {
        print('Ambas fechas son iguales');
      }
      
      } else {
        print('Una o ambas fechas son nulas');
      }  
    }

    try {
      final response = await http.get(Uri.parse(
        'https://nodejs-mysql-railway-t-production.up.railway.app/Vendedores/$fechaSincronizacion',
      ));
      if (response.statusCode == 200) {
        //print(' exito api Vendedoressssss');
        var data = json.decode(response.body);
        //print('${data} - data cargavendedor');

        List<Map<String, dynamic>> vendedoresBatch = [];

        for (var vendedorData in data) {
          //print(vendedorData);
          Vendedor vendedor = Vendedor(
            codigoVendedor: vendedorData['codigo'],
            nombre: vendedorData['nombre'],
            zona: vendedorData['Zona'],
            almacen: vendedorData['Almacen'],
            rif: vendedorData['rif'],
            nit: vendedorData['nit'],
            cantidadClientes: vendedorData['CantidadClientes'],
            cantidadClientesNuevosMes: vendedorData['CantidadClientesNuevosMes'],
            cantidadPedidosHoy: vendedorData['CantidadPedidosHoy'],
            cantidadPedidosMes: vendedorData['CantidadPedidosMes'],
            cantidadClientesAtendidosHoy: vendedorData['CantidadClientesAtendidosHoy'],
            cantidadClientesAtendidosMes: vendedorData['CantidadClientesAtendidosMes'],
            meta: double.parse(vendedorData['meta']),
            porcentajeEfectividad: double.parse(vendedorData['PorcentajeEfectividad']), 
            totalVentaBruta2: double.parse(vendedorData['TotalVentaBruta2']),
            totalDevolucionBruta2: double.parse(vendedorData['TotalDevolucionBruta2']),
            totalFacturacionBruta2: double.parse(vendedorData['TotalFacturacionBruta2']),
            porcentajeAlcanzadoMeta: double.parse(vendedorData['PorcentajeAlcanzadoMeta']), 
            diasHabilesMes: vendedorData['DiasHabilesMes'],
            diasHabilesTranscurridos: vendedorData['DiasHabilesTranscurridos'],
            diasHabilesRestantes: vendedorData['DiasHabilesRestantes'], 
            promedioVentaDiaria: double.parse(vendedorData['PromedioVentaDiaria']),
            diferenciaMeta: double.parse(vendedorData['DiferenciaMeta']),
            objetivoDiario: double.parse(vendedorData['ObjetivoDiario']),
            saldo: double.parse(vendedorData['Saldo']),
            vencido: double.parse(vendedorData['Vencido']), 
            porcentajeSaldoVencido: double.parse(vendedorData['PorcentajeSaldoVencido']), 
            porcentajeVentaVencido: double.parse(vendedorData['PorcentajeVentaVencido']),
            supervisadoPor: vendedorData['SupervisadoPor'],
          );

          vendedoresBatch.add(vendedor.toMap());

          // Insertar en lotes cada 100 clientes
          if (vendedoresBatch.length >= 100) {
            await insertVendedoresEnLote(vendedoresBatch);
            vendedoresBatch.clear();
            //print("procesados 200");
          }

          //print('creado vend sync: ${vendedor.codigoVendedor} - ${vendedor.cantidadClientes}');
          // Guardar el vendedor en la base de datos
          //await insertVendedor(vendedor);          
          
        }
        
        // Insertar los clientes restantes
        if (vendedoresBatch.isNotEmpty) {
          await insertVendedoresEnLote(vendedoresBatch);
        }

        // Puedes retornar la lista de productos si lo deseas
        // return productos;
      } else {
        throw Exception('Failed to fetch vendedores');
      }
    } catch (error) {
      print('Error al cargar los vendedores fecha sync: $error');
    }
  }

  Future<void> cargaInicialVendedores() async {
    //print('${codigoVendedor} ');
    //String? fechaSincronizacion = await getFechaSync();

    _vendedoresTotales = 0;
    _vendedoresIngresados = 0;
    _vendedoresProgreso = 0;

    try {
      final response = await http.get(Uri.parse(
        'https://nodejs-mysql-railway-t-production.up.railway.app/Vendedores',
      ));
      if (response.statusCode == 200) {
        print(' exito api vendedores ini');
        var data = json.decode(response.body);

        if (data is List) {
          //longitud = data.length;
          _vendedoresTotales = data.length;
        }
        
        List<Map<String, dynamic>> vendedoresBatch = [];

        //print('entrando a recorrer los vendedores del json');
        for (var vendedorData in data) {

          Vendedor vendedor = Vendedor(
            codigoVendedor: vendedorData['codigo'],
            nombre: vendedorData['nombre'],
            zona: vendedorData['Zona'],
            almacen: vendedorData['Almacen'],
            rif: vendedorData['rif'],
            nit: vendedorData['nit'],
            cantidadClientes: vendedorData['CantidadClientes'],
            cantidadClientesNuevosMes: vendedorData['CantidadClientesNuevosMes'],
            cantidadPedidosHoy: vendedorData['CantidadPedidosHoy'],
            cantidadPedidosMes: vendedorData['CantidadPedidosMes'],
            cantidadClientesAtendidosHoy: vendedorData['CantidadClientesAtendidosHoy'],
            cantidadClientesAtendidosMes: vendedorData['CantidadClientesAtendidosMes'],
            meta: double.parse(vendedorData['meta']),
            porcentajeEfectividad: double.parse(vendedorData['PorcentajeEfectividad']), 
            totalVentaBruta2: double.parse(vendedorData['TotalVentaBruta2']),
            totalDevolucionBruta2: double.parse(vendedorData['TotalDevolucionBruta2']),
            totalFacturacionBruta2: double.parse(vendedorData['TotalFacturacionBruta2']),
            porcentajeAlcanzadoMeta: double.parse(vendedorData['PorcentajeAlcanzadoMeta']), 
            diasHabilesMes: vendedorData['DiasHabilesMes'],
            diasHabilesTranscurridos: vendedorData['DiasHabilesTranscurridos'],
            diasHabilesRestantes: vendedorData['DiasHabilesRestantes'], 
            promedioVentaDiaria: double.parse(vendedorData['PromedioVentaDiaria']),
            diferenciaMeta: double.parse(vendedorData['DiferenciaMeta']),
            objetivoDiario: double.parse(vendedorData['ObjetivoDiario']),
            saldo: double.parse(vendedorData['Saldo']),
            vencido: double.parse(vendedorData['Vencido']), 
            porcentajeSaldoVencido: double.parse(vendedorData['PorcentajeSaldoVencido']), 
            porcentajeVentaVencido: double.parse(vendedorData['PorcentajeVentaVencido']),
            supervisadoPor: vendedorData['SupervisadoPor'],
          );

          vendedoresBatch.add(vendedor.toMap());

          // Insertar en lotes cada 100 clientes
          if (vendedoresBatch.length >= 100) {
            await insertVendedoresEnLote(vendedoresBatch);
            vendedoresBatch.clear();
            //print("procesados 200");
          }

          
          //print('creado vend: ${vendedor.codigoVendedor} - ${vendedor.cantidadClientes}');
          // Guardar el vendedor en la base de datos
          //await insertVendedor(vendedor);       

          _vendedoresIngresados++;
          _vendedoresProgreso = roundDouble(_vendedoresIngresados/_vendedoresTotales, 2) ;

        }
        
        // Insertar los clientes restantes
        if (vendedoresBatch.isNotEmpty) {
          await insertVendedoresEnLote(vendedoresBatch);
        }
        

        // Puedes retornar la lista de productos si lo deseas
        // return productos;
      } else {
        throw Exception('Failed to fetch vendedores');
      }
    } catch (error) {
      print('Error al cargar los vendedoreseses: $error');
    }
  }
  
  Future<void> insertVendedoresEnLote(List<Map<String, dynamic>> vendedoresBatch) async {
    final db = await openDatabase();

    if (kIsWeb) {
      for (var vendedor in vendedoresBatch) {
        await db.insert(
          'vendedores',
          vendedor,
          conflictAlgorithm: sqlWeb.ConflictAlgorithm.replace,
        );
      }
    } else {
      await db.transaction((txn) async {
        for (var vendedor in vendedoresBatch) {
          await txn.insert(
            'vendedores',
            vendedor,
            conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
          );
        }
      });
    }
  }


  Future<List<Vendedor>> getVendedores(String codigoSupervisor) async {
    final db = await openDatabase();

    // Verifica el modo desde la tabla "informacion"
    final List<Map<String, dynamic>> infoResult = await db.query(
      'informacion',
      where: 'info = ?',
      whereArgs: ['modo'],
    );

    final String modo = infoResult.isNotEmpty ? infoResult.first['valorText'] : 'Offline';
    
    // Verifica si estás en Web
    if (kIsWeb && modo == 'Online') {
      
      //print('entro en la api ya que es web y online');

      // Si estamos en WEB y el modo es "Online", usa la API
      final response = await http.get(
        Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/Vendedores'),
      );
      
      if (response.statusCode == 200) {
        //print('exito con  api ya que es web y online');
        var data = json.decode(response.body);
        
        List<Vendedor> vendedoresLista = [];

        //print('entrando a recorrer los vendedores del json');
        for (var vendedorData in data) {

          Vendedor vendedor = Vendedor(
            codigoVendedor: vendedorData['codigo'],
            nombre: vendedorData['nombre'],
            zona: vendedorData['Zona'],
            almacen: vendedorData['Almacen'],
            rif: vendedorData['rif'],
            nit: vendedorData['nit'],
            cantidadClientes: vendedorData['CantidadClientes'],
            cantidadClientesNuevosMes: vendedorData['CantidadClientesNuevosMes'],
            cantidadPedidosHoy: vendedorData['CantidadPedidosHoy'],
            cantidadPedidosMes: vendedorData['CantidadPedidosMes'],
            cantidadClientesAtendidosHoy: vendedorData['CantidadClientesAtendidosHoy'],
            cantidadClientesAtendidosMes: vendedorData['CantidadClientesAtendidosMes'],
            meta: double.parse(vendedorData['meta']),
            porcentajeEfectividad: double.parse(vendedorData['PorcentajeEfectividad']), 
            totalVentaBruta2: double.parse(vendedorData['TotalVentaBruta2']),
            totalDevolucionBruta2: double.parse(vendedorData['TotalDevolucionBruta2']),
            totalFacturacionBruta2: double.parse(vendedorData['TotalFacturacionBruta2']),
            porcentajeAlcanzadoMeta: double.parse(vendedorData['PorcentajeAlcanzadoMeta']), 
            diasHabilesMes: vendedorData['DiasHabilesMes'],
            diasHabilesTranscurridos: vendedorData['DiasHabilesTranscurridos'],
            diasHabilesRestantes: vendedorData['DiasHabilesRestantes'], 
            promedioVentaDiaria: double.parse(vendedorData['PromedioVentaDiaria']),
            diferenciaMeta: double.parse(vendedorData['DiferenciaMeta']),
            objetivoDiario: double.parse(vendedorData['ObjetivoDiario']),
            saldo: double.parse(vendedorData['Saldo']),
            vencido: double.parse(vendedorData['Vencido']), 
            porcentajeSaldoVencido: double.parse(vendedorData['PorcentajeSaldoVencido']), 
            porcentajeVentaVencido: double.parse(vendedorData['PorcentajeVentaVencido']),
            supervisadoPor: vendedorData['SupervisadoPor'],
          );

          vendedoresLista.add(vendedor);       
        }
        
        if (codigoSupervisor == 'T') {
          return vendedoresLista;
        } else {
          return vendedoresLista.where((vendedor) {
                    return vendedor.supervisadoPor == codigoSupervisor ||
                          vendedor.codigoVendedor == codigoSupervisor;
                  }).toList();
        }
        

        // Puedes retornar la lista de productos si lo deseas
        // return productos;
      } else {
        throw Exception('Failed to fetch vendedores');
      }
      
      
    }

    // Si no estás en Web o el modo es "Offline", consulta la base de datos local

    // Realiza una consulta a la tabla "vendedores"
    final List<Map<String, dynamic>> result;

    if (codigoSupervisor == 'T') {
      result = await db.query('vendedores');
    } else {
      result = await db.query(
        'vendedores',
        where: 'supervisadoPor = ? OR codigoVendedor = ?',
        whereArgs: [codigoSupervisor, codigoSupervisor],
      );
    }

    // Convierte los datos obtenidos de la base de datos en una lista de objetos Vendedor
    return result.map((map) => Vendedor.fromMap(map)).toList();
  }


  /*
  Future<List<Vendedor>> getVendedores(String codigoSupervisor) async {
    final db = await openDatabase();

    // Realiza una consulta a la tabla "vendedores"
    final List<Map<String, dynamic>> result;

    if (codigoSupervisor=='T'){
      result = await db.query('vendedores');
    } else {
      result = await db.query(
        'vendedores',
        where: 'supervisadoPor = ? OR codigoVendedor = ?',
        whereArgs: [codigoSupervisor, codigoSupervisor],
      );
    }

    // Convierte cada mapa en un objeto Vendedor
    final List<Vendedor> vendedores = result.map((map) => Vendedor.fromMap(map)).toList();

    // Retorna los vendedores obtenidos
    return vendedores;
  }
  */

  Future<void> cargaUsuarios() async {

    try {
      final response = await http.get(Uri.parse(
        'https://nodejs-mysql-railway-t-production.up.railway.app/Usuarios',
      ));
      if (response.statusCode == 200) {
        var data = json.decode(response.body);

        //List<Cliente> clientes = [];
        for (var usuarioData in data) {
                   
          Usuario usuario = Usuario(
            usuario: usuarioData['usuario'].toLowerCase().trim(),
            contrasena: usuarioData['contrasena'],
            nombreCompleto: usuarioData['nombreCompleto'],
            correoElectronico: usuarioData['correoElectronico'],
            fechaRegistro: DateTime.parse(usuarioData['fechaRegistro']),
            ultimoInicioSesion: DateTime.parse(usuarioData['ultimoInicioSesion']),
            rol: usuarioData['rol'],
            estatus: int.parse(usuarioData['estatus'].toString()),
            codigoVendedor: usuarioData['codigoVendedor'],
            fechaNacimiento: DateTime.parse(usuarioData['fechaNacimiento']),
            direccion: usuarioData['direccion'],
            numeroTelefono: usuarioData['numeroTelefono'],
            cedula: usuarioData['cedula'],
            versionInstalada: usuarioData['VersionInstalada'],
          );

          //print('${clienteData['CodigoCliente']} - ${clienteData['CodigoCliente']} ');
          
          // Guardar el cliente en la base de datos
          await insertUsuario(usuario);

          //clientes.add(cliente);
        }

        // Puedes retornar la lista de clientes si lo deseas
        // return clientes;
      } else {
        throw Exception('Failed to fetch clientes');
      }
    } catch (error) {
      print('Error al cargar los clientess 1: $error');
    }
  }

  Future<void> insertUsuario(Usuario usuario) async {
    final db = await openDatabase();
    if (kIsWeb) {
      // Lógica para la web
      await db.insert(
        'usuarios',
        usuario.toMap(),
        conflictAlgorithm: sqlWeb.ConflictAlgorithm.replace,
      );
    } else {
      // Lógica para otras plataformas
      await db.insert(
        'usuarios',
        usuario.toMap(),
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
    } 
  }

  Future<List<Usuario>> getUsuarios() async {
    final db = await openDatabase();

    // Realiza una consulta a la tabla "vendedores"
    final List<Map<String, dynamic>> result = await db.query('usuarios');

    // Convierte cada mapa en un objeto Vendedor
    final List<Usuario> usuarios = result.map((map) => Usuario.fromMap(map)).toList();

    // Retorna los Usuarioes obtenidos
    return usuarios;
  }

  Future<Usuario> getUsuarioSeleccionado(String usuario) async {
    print('print antes ');
    final db = await openDatabase();
    print('print despues');
    
    // Realiza una consulta a la tabla "vendedores" filtrando por el código de vendedor
    final List<Map<String, dynamic>> result = await db.query('usuarios', where: 'usuario = ?', whereArgs: [usuario]);

    if (result.isNotEmpty) {
      // Convierte el mapa en un objeto Vendedor
      Usuario usuario = Usuario.fromMap(result.first);

      // Retorna el vendedor obtenido
      return usuario;
    } else {
      // No se encontró ningún vendedor con el código especificado
      return Usuario(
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
            versionInstalada: 'version',
          );
    }
  }

  Future<void> cargaClientes(String fechaRefresh) async {
    //print('${codigoVendedor} ');
    String? fechaSincronizacion = await getFechaSync();
    //String? fechaSincronizacion = fechaRefresh;
    String? codigoVendedor = await getVendedorActual();
    Usuario? usuarioActual; 

    if (fechaRefresh!='carga'){
      if (fechaSincronizacion != null) {
      DateTime fecha1 = DateFormat('yyyy-MM-dd HH:mm:ss').parse(fechaSincronizacion);
      DateTime fecha2 = DateFormat('yyyy-MM-dd HH:mm:ss').parse(fechaRefresh);

      // Ahora puedes comparar las fechas
      int comparacion = fecha1.compareTo(fecha2);

      if (comparacion < 0) {
        print('fechaSincronizacion es más antigua que fechaRefresh: ${fechaSincronizacion}');
      } else if (comparacion > 0) {
        print('fechaRefresh es más antigua que fechaSincronizacion: ${fechaRefresh}');
        fechaSincronizacion = fechaRefresh;
      } else {
        print('Ambas fechas son iguales');
      }
      
      } else {
        print('Una o ambas fechas son nulas');
      }  
    }

    usuarioActual = await getUsuarioObj(); 

    try {
      final response;
      
      if (usuarioActual!.rol=='Vendedor') {
        print('cargando clientesvendedor');
        response = await http.get(Uri.parse(
          'https://nodejs-mysql-railway-t-production.up.railway.app/ClientesFechaSync/$codigoVendedor/$fechaSincronizacion',
        ));
      } else {
        if (usuarioActual.rol=='Supervisor') {
           print('cargando clientessupervisor');
          response = await http.get(Uri.parse(
            'https://nodejs-mysql-railway-t-production.up.railway.app/ClientesSupervisorFechaSync/$codigoVendedor/$fechaSincronizacion',
          ));
        } else {
           print('cargando todos los clientes');
          response = await http.get(Uri.parse(
            'https://nodejs-mysql-railway-t-production.up.railway.app/ClientesFechaSync/$fechaSincronizacion',
          ));
        }
      }

      if (response.statusCode == 200) {
        print(' exito api clientes');
        var data = json.decode(response.body);

        //List<Cliente> clientes = [];

        List<Map<String, dynamic>> clientesBatch = [];

        for (var clienteData in data) {
          
          //print(' exito api ${clienteData['CodigoCliente']} - ${clienteData['Nombre']} - ${clienteData['NombreBusqueda']} - ${clienteData['RazonSocial']} - ${clienteData['Direccion']} - ${int.parse(clienteData['DiasVisita'])} - ${clienteData['Telefonos']} - ${double.parse(clienteData['LimiteCredito'])} - ${double.parse(clienteData['SaldoMonedaTotal'])} - ${double.parse(clienteData['SaldoMonedaVencido'])} - ${clienteData['ultimopago']} - ${clienteData['ProximoVencer']} -   ');
          
          Cliente cliente = Cliente(
            codigoCliente: clienteData['CodigoCliente'],
            nombre: clienteData['Nombre'],
            nombreBusqueda: clienteData['NombreBusqueda'],
            razonSocial: clienteData['RazonSocial'],
            direccion: clienteData['Direccion'],
            diasVisita: int.parse(clienteData['DiasVisita'].toString()),
            telefonos: clienteData['Telefonos'],
            limiteCredito: double.parse(clienteData['LimiteCredito']),
            saldoMonedaTotal: double.parse(clienteData['SaldoMonedaTotal']),
            saldoMonedaVencido: double.parse(clienteData['SaldoMonedaVencido']),
            ultimoPago: DateTime.parse(clienteData['ultimopago']),
            proximoVencer: int.parse(clienteData['ProximoVencer'].toString()),
            
            promedioDiasPagoT: int.parse(clienteData['PromedioDiasPagoT'].toString()),
            promedioDiasPagoG: int.parse(clienteData['PromedioDiasPagoG'].toString()),
            promedioDiasPagoTyG: int.parse(clienteData['PromedioDiasPagoTyG'].toString()),
            proximoVencerT: int.parse(clienteData['ProximoVencerT'].toString()),
            proximoVencerG: int.parse(clienteData['ProximoVencerG'].toString()),
            proximoVencerTyG: int.parse(clienteData['ProximoVencerTyG'].toString()),
            saldoMonedaTotalT: double.parse(clienteData['SaldoMonedaTotalT']),
            saldoMonedaTotalG: double.parse(clienteData['SaldoMonedaTotalG']),
            saldoMonedaTotalTyG: double.parse(clienteData['SaldoMonedaTotalTyG']),
            saldoMonedaVencidoT: double.parse(clienteData['SaldoMonedaVencidoT']),
            saldoMonedaVencidoG: double.parse(clienteData['SaldoMonedaVencidoG']),
            saldoMonedaVencidoTyG: double.parse(clienteData['SaldoMonedaVencidoTyG']),

            estatus: clienteData['Estatus'] ?? '',
            tarifa: clienteData['Tarifa'] ?? '',

            ultimoPedido: DateTime.parse(clienteData['UltimoPedido']),
            ultimaCompra: DateTime.parse(clienteData['UltimaCompra']),
            ultimaVisita: DateTime.parse(clienteData['UltimaVisita']),
            
            fechaSync: DateTime.parse(clienteData['FechaSync']),

            proximoVencerViewTFecha: _parseDate(clienteData['ProximoVencerViewT_Fecha']) ?? DateTime(1970, 1, 1),
            proximoVencerViewGFecha: _parseDate(clienteData['ProximoVencerViewG_Fecha']) ?? DateTime(1970, 1, 1),
            proximoVencerViewTyGFecha: _parseDate(clienteData['ProximoVencerViewTyG_Fecha']) ?? DateTime(1970, 1, 1),

            descuentoPromedio: double.tryParse(clienteData['DescuentoPromedio'] ?? '0') ?? 0.0,
            ultimoDescuento: double.tryParse(clienteData['UltimoDescuento'] ?? '0') ?? 0.0,
            diasCreditoPromedio: int.tryParse(clienteData['DiasCreditoPromedio']?.toString() ?? '0') ?? 0,
            ultimoDiasCredito: int.tryParse(clienteData['UltimoDiasCredito']?.toString() ?? '0') ?? 0,
            diasPagoTyGPromedio: int.tryParse(clienteData['DiasPagoTyGPromedio']?.toString() ?? '0') ?? 0,
            ultimoDiasPagoTyG: int.tryParse(clienteData['UltimoDiasPagoTyG']?.toString() ?? '0') ?? 0,
            pagoBolivares: double.tryParse(clienteData['PagoBolivares'] ?? '0') ?? 0.0,
            pagoDolares: double.tryParse(clienteData['PagoDolares'] ?? '0') ?? 0.0,
            ventaToresca: double.tryParse(clienteData['VentaToresca'] ?? '0') ?? 0.0,
            ventaGrupo: double.tryParse(clienteData['VentaGrupo'] ?? '0') ?? 0.0,
            mesesConsulta: int.tryParse(clienteData['MesesConsulta']?.toString() ?? '0') ?? 0,
            periodoVenta: int.tryParse(clienteData['PeriodoVenta']?.toString() ?? '0') ?? 0,
            ultimaVenta: int.tryParse(clienteData['UltimaVenta']?.toString() ?? '0') ?? 0,
            //ultimaVentaFecha: _parseDate(clienteData['UltimaVenta_Fecha']),
            ultimaVentaFecha: _parseDate(clienteData['UltimaVenta_Fecha']) ?? DateTime(1970, 1, 1),
            frecuenciaVenta: int.tryParse(clienteData['FrecuenciaVenta']?.toString() ?? '0') ?? 0,
            
          );

          clientesBatch.add(cliente.toMap());

          // Insertar en lotes cada 200 clientes
          if (clientesBatch.length >= 200) {
            await insertClientesEnLote(clientesBatch);
            clientesBatch.clear();
            //print("procesados 200");
          }

          //print('${clienteData['CodigoCliente']} - ${clienteData['CodigoCliente']} ');
          
          // Guardar el cliente en la base de datos
          //await insertCliente(cliente);

          //clientes.add(cliente);
        }

        // Insertar los clientes restantes
        if (clientesBatch.isNotEmpty) {
          await insertClientesEnLote(clientesBatch);
        }

        // Puedes retornar la lista de clientes si lo deseas
        // return clientes;
      } else {
        throw Exception('Failed to fetch clientes');
      }
    } catch (error) {
      print('Error al cargar los clientess 2: $error');
    }
  }

  DateTime? _parseDate(String? date) {
    if (date == null || date.isEmpty) return null;
    try {
      return DateTime.parse(date);
    } catch (e) {
      print('Error al parsear la fecha: $date');
      return null;
    }
  }


  Future<void> cargaInicialClientes() async {
    //print('${codigoVendedor} ');
    String? codigoVendedor = await getVendedorActual();
    Usuario? usuarioActual; 

    usuarioActual = await getUsuarioObj(); 

    _clientesTotales = 0;
    _clientesIngresados = 0;
    _clientesProgreso = 0;

    try {
      final response;

      if (usuarioActual!.rol=='Vendedor') {
        response = await http.get(Uri.parse(
          'https://nodejs-mysql-railway-t-production.up.railway.app/clientes/$codigoVendedor',
        ));
      } else {
        if (usuarioActual.rol=='Supervisor') {
          response = await http.get(Uri.parse(
            'https://nodejs-mysql-railway-t-production.up.railway.app/ClientesSupervisor/$codigoVendedor',
          ));
        } else {
          response = await http.get(Uri.parse(
            'https://nodejs-mysql-railway-t-production.up.railway.app/clientes',
          ));
        }
      }

      if (response.statusCode == 200) {
        print(' exito api clientes');
        var data = json.decode(response.body);
        //int longitud = 0;
        //int progreso = 0;

        if (data is List) {
          //longitud = data.length;
          _clientesTotales = data.length;
        }
        print('longitud clientes: ${_clientesTotales}');

        List<Map<String, dynamic>> clientesBatch = [];

        //List<Cliente> clientes = [];
        for (var clienteData in data) {
          
          //print(' exito api ${clienteData['CodigoCliente']} - ${clienteData['Nombre']} - ${clienteData['NombreBusqueda']} - ${clienteData['RazonSocial']} - ${clienteData['Direccion']} - ${int.parse(clienteData['DiasVisita'])} - ${clienteData['Telefonos']} - ${double.parse(clienteData['LimiteCredito'])} - ${double.parse(clienteData['SaldoMonedaTotal'])} - ${double.parse(clienteData['SaldoMonedaVencido'])} - ${clienteData['ultimopago']} - ${clienteData['ProximoVencer']} -   ');
          
          
          Cliente cliente = Cliente(
            codigoCliente: clienteData['CodigoCliente'],
            nombre: clienteData['Nombre'],
            nombreBusqueda: clienteData['NombreBusqueda'],
            razonSocial: clienteData['RazonSocial'],
            direccion: clienteData['Direccion'],
            diasVisita: int.parse(clienteData['DiasVisita'].toString()),
            telefonos: clienteData['Telefonos'],
            limiteCredito: double.parse(clienteData['LimiteCredito']),
            saldoMonedaTotal: double.parse(clienteData['SaldoMonedaTotal']),
            saldoMonedaVencido: double.parse(clienteData['SaldoMonedaVencido']),
            ultimoPago: DateTime.parse(clienteData['ultimopago']),
            proximoVencer: int.parse(clienteData['ProximoVencer'].toString()),

            promedioDiasPagoT: int.parse(clienteData['PromedioDiasPagoT'].toString()),
            promedioDiasPagoG: int.parse(clienteData['PromedioDiasPagoG'].toString()),
            promedioDiasPagoTyG: int.parse(clienteData['PromedioDiasPagoTyG'].toString()),
            proximoVencerT: int.parse(clienteData['ProximoVencerT'].toString()),
            proximoVencerG: int.parse(clienteData['ProximoVencerG'].toString()),
            proximoVencerTyG: int.parse(clienteData['ProximoVencerTyG'].toString()),
            saldoMonedaTotalT: double.parse(clienteData['SaldoMonedaTotalT']),
            saldoMonedaTotalG: double.parse(clienteData['SaldoMonedaTotalG']),
            saldoMonedaTotalTyG: double.parse(clienteData['SaldoMonedaTotalTyG']),
            saldoMonedaVencidoT: double.parse(clienteData['SaldoMonedaVencidoT']),
            saldoMonedaVencidoG: double.parse(clienteData['SaldoMonedaVencidoG']),
            saldoMonedaVencidoTyG: double.parse(clienteData['SaldoMonedaVencidoTyG']),

            estatus: clienteData['Estatus'] ?? '',
            tarifa: clienteData['Tarifa'] ?? '',

            ultimoPedido: DateTime.parse(clienteData['UltimoPedido']),
            ultimaCompra: DateTime.parse(clienteData['UltimaCompra']),
            ultimaVisita: DateTime.parse(clienteData['UltimaVisita']),

            fechaSync: DateTime.parse(clienteData['FechaSync']),

            /*
            proximoVencerViewTFecha: DateTime.parse(clienteData['proximoVencerViewT_Fecha']),
            proximoVencerViewGFecha: DateTime.parse(clienteData['proximoVencerViewG_Fecha']),
            proximoVencerViewTyGFecha: DateTime.parse(clienteData['proximoVencerViewTyG_Fecha']),
            descuentoPromedio: double.parse(clienteData['descuentoPromedio']),
            ultimoDescuento: double.parse(clienteData['ultimoDescuento']),
            diasCreditoPromedio: int.parse(clienteData['diasCreditoPromedio']),
            ultimoDiasCredito: int.parse(clienteData['ultimoDiasCredito']),
            diasPagoTyGPromedio: int.parse(clienteData['diasPagoTyGPromedio']),
            ultimoDiasPagoTyG: int.parse(clienteData['ultimoDiasPagoTyG']),
            pagoBolivares: double.parse(clienteData['pagoBolivares']),
            pagoDolares: double.parse(clienteData['pagoDolares']),
            ventaToresca: double.parse(clienteData['ventaToresca']),
            ventaGrupo: double.parse(clienteData['ventaGrupo']),
            mesesConsulta: int.parse(clienteData['mesesConsulta']),
            periodoVenta: int.parse(clienteData['periodoVenta']),
            ultimaVenta: int.parse(clienteData['ultimaVenta']),
            ultimaVentaFecha: DateTime.parse(clienteData['ultimaVenta_Fecha']),
            frecuenciaVenta: int.parse(clienteData['frecuenciaVenta']),
            */
            proximoVencerViewTFecha: _parseDate(clienteData['ProximoVencerViewT_Fecha']) ?? DateTime(1970, 1, 1),
            proximoVencerViewGFecha: _parseDate(clienteData['ProximoVencerViewG_Fecha']) ?? DateTime(1970, 1, 1),
            proximoVencerViewTyGFecha: _parseDate(clienteData['ProximoVencerViewTyG_Fecha']) ?? DateTime(1970, 1, 1),

            descuentoPromedio: double.tryParse(clienteData['DescuentoPromedio'] ?? '0') ?? 0.0,
            ultimoDescuento: double.tryParse(clienteData['UltimoDescuento'] ?? '0') ?? 0.0,
            diasCreditoPromedio: int.tryParse(clienteData['DiasCreditoPromedio']?.toString() ?? '0') ?? 0,
            ultimoDiasCredito: int.tryParse(clienteData['UltimoDiasCredito']?.toString() ?? '0') ?? 0,
            diasPagoTyGPromedio: int.tryParse(clienteData['DiasPagoTyGPromedio']?.toString() ?? '0') ?? 0,
            ultimoDiasPagoTyG: int.tryParse(clienteData['UltimoDiasPagoTyG']?.toString() ?? '0') ?? 0,
            pagoBolivares: double.tryParse(clienteData['PagoBolivares'] ?? '0') ?? 0.0,
            pagoDolares: double.tryParse(clienteData['PagoDolares'] ?? '0') ?? 0.0,
            ventaToresca: double.tryParse(clienteData['VentaToresca'] ?? '0') ?? 0.0,
            ventaGrupo: double.tryParse(clienteData['VentaGrupo'] ?? '0') ?? 0.0,
            mesesConsulta: int.tryParse(clienteData['MesesConsulta']?.toString() ?? '0') ?? 0,
            periodoVenta: int.tryParse(clienteData['PeriodoVenta']?.toString() ?? '0') ?? 0,
            ultimaVenta: int.tryParse(clienteData['UltimaVenta']?.toString() ?? '0') ?? 0,
            //ultimaVentaFecha: _parseDate(clienteData['UltimaVenta_Fecha']),
            ultimaVentaFecha: _parseDate(clienteData['UltimaVenta_Fecha']) ?? DateTime(1970, 1, 1),
            frecuenciaVenta: int.tryParse(clienteData['FrecuenciaVenta']?.toString() ?? '0') ?? 0,
          );
          

          /*
          Cliente cliente = Cliente(
            codigoCliente: clienteData['CodigoCliente'] ?? '',
            nombre: clienteData['Nombre'] ?? '',
            nombreBusqueda: clienteData['NombreBusqueda'] ?? '',
            razonSocial: clienteData['RazonSocial'] ?? '',
            direccion: clienteData['Direccion'] ?? '',
            diasVisita: clienteData['DiasVisita'] ?? '',
            telefonos: clienteData['Telefonos'] ?? '',
            limiteCredito: double.tryParse(clienteData['LimiteCredito'] ?? '0') ?? 0.0,
            saldoMonedaTotal: double.tryParse(clienteData['SaldoMonedaTotal'] ?? '0') ?? 0.0,
            saldoMonedaVencido: double.tryParse(clienteData['SaldoMonedaVencido'] ?? '0') ?? 0.0,
            ultimoPago: _parseDate(clienteData['ultimopago']),
            proximoVencer: int.tryParse(clienteData['ProximoVencer']?.toString() ?? '0') ?? 0,
            estatus: clienteData['Estatus'] ?? '',
            promedioDiasPagoT: int.tryParse(clienteData['PromedioDiasPagoT']?.toString() ?? '0') ?? 0,
            promedioDiasPagoG: int.tryParse(clienteData['PromedioDiasPagoG']?.toString() ?? '0') ?? 0,
            promedioDiasPagoTyG: int.tryParse(clienteData['PromedioDiasPagoTyG']?.toString() ?? '0') ?? 0,
            proximoVencerViewTFecha: _parseDate(clienteData['ProximoVencerViewT_Fecha']),
            proximoVencerViewGFecha: _parseDate(clienteData['ProximoVencerViewG_Fecha']),
            proximoVencerViewTyGFecha: _parseDate(clienteData['ProximoVencerViewTyG_Fecha']),
            descuentoPromedio: double.tryParse(clienteData['DescuentoPromedio'] ?? '0') ?? 0.0,
            ultimoDescuento: double.tryParse(clienteData['UltimoDescuento'] ?? '0') ?? 0.0,
            diasCreditoPromedio: int.tryParse(clienteData['DiasCreditoPromedio']?.toString() ?? '0') ?? 0,
            ultimoDiasCredito: int.tryParse(clienteData['UltimoDiasCredito']?.toString() ?? '0') ?? 0,
            diasPagoTyGPromedio: int.tryParse(clienteData['DiasPagoTyGPromedio']?.toString() ?? '0') ?? 0,
            ultimoDiasPagoTyG: int.tryParse(clienteData['UltimoDiasPagoTyG']?.toString() ?? '0') ?? 0,
            pagoBolivares: double.tryParse(clienteData['PagoBolivares'] ?? '0') ?? 0.0,
            pagoDolares: double.tryParse(clienteData['PagoDolares'] ?? '0') ?? 0.0,
            ventaToresca: double.tryParse(clienteData['VentaToresca'] ?? '0') ?? 0.0,
            ventaGrupo: double.tryParse(clienteData['VentaGrupo'] ?? '0') ?? 0.0,
            mesesConsulta: int.tryParse(clienteData['MesesConsulta']?.toString() ?? '0') ?? 0,
            periodoVenta: int.tryParse(clienteData['PeriodoVenta']?.toString() ?? '0') ?? 0,
            ultimaVenta: int.tryParse(clienteData['UltimaVenta']?.toString() ?? '0') ?? 0,
            ultimaVentaFecha: _parseDate(clienteData['UltimaVenta_Fecha']),
            frecuenciaVenta: int.tryParse(clienteData['FrecuenciaVenta']?.toString() ?? '0') ?? 0,
          );
          */


          // print('${clienteData['CodigoCliente']} - ${clienteData['CodigoCliente']} ');
          
          clientesBatch.add(cliente.toMap());

          // Insertar en lotes cada 200 clientes
          if (clientesBatch.length >= 200) {
            await insertClientesEnLote(clientesBatch);
            clientesBatch.clear();
            //print("procesados 200");
          }
          
          
          
          // Guardar el cliente en la base de datos
          //await insertCliente(cliente);

          //progreso++;
          _clientesIngresados++;
          _clientesProgreso = roundDouble(_clientesIngresados/_clientesTotales, 2) ;

          //print('Progreso: ${_clientesIngresados}');

          //clientes.add(cliente);
        }

        // Insertar los clientes restantes
        if (clientesBatch.isNotEmpty) {
          await insertClientesEnLote(clientesBatch);
        }

        // Puedes retornar la lista de clientes si lo deseas
        // return clientes;
      } else {
        throw Exception('Failed to fetch clientes');
      }
    } catch (error) {
      print('Error al cargar los clientess 3: $error');
    }
  }

  Future<void> insertCliente(Cliente cliente) async {
    final db = await openDatabase();
    if (kIsWeb) {
      // Lógica para la web
      await db.insert(
        'clientes',
        cliente.toMap(),
        conflictAlgorithm: sqlWeb.ConflictAlgorithm.replace,
      );
    } else {
      // Lógica para otras plataformas
      await db.insert(
        'clientes',
        cliente.toMap(),
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
    }
  }

  Future<void> insertClientesEnLote(List<Map<String, dynamic>> clientesBatch) async {
    final db = await openDatabase();

    if (kIsWeb) {
      for (var cliente in clientesBatch) {
        await db.insert(
          'clientes',
          cliente,
          conflictAlgorithm: sqlWeb.ConflictAlgorithm.replace,
        );
      }
    } else {
      await db.transaction((txn) async {
        for (var cliente in clientesBatch) {
          await txn.insert(
            'clientes',
            cliente,
            conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
          );
        }
      });
    }
  }

  Future<List<Cliente>> getClientes() async {
    final db = await openDatabase();

    Usuario? usuarioActual = await getUsuarioObj(); 
    String? codigoVendedor = await getVendedorActual();

    // Verifica el modo desde la tabla "informacion"
    final List<Map<String, dynamic>> infoResult = await db.query(
      'informacion',
      where: 'info = ?',
      whereArgs: ['modo'],
    );

    final String modo = infoResult.isNotEmpty ? infoResult.first['valorText'] : 'Offline';
    
    // Verifica si estás en Web
    if (kIsWeb && modo == 'Online') {
      
      //print('entro en la api ya que es web y online');

      // Si estamos en WEB y el modo es "Online", usa la API
      final response;

      if (usuarioActual!.rol=='Vendedor') {
        response = await http.get(Uri.parse(
          'https://nodejs-mysql-railway-t-production.up.railway.app/clientes/$codigoVendedor',
        ));
      } else {
        if (usuarioActual.rol=='Supervisor') {
          response = await http.get(Uri.parse(
            'https://nodejs-mysql-railway-t-production.up.railway.app/ClientesSupervisor/$codigoVendedor',
          ));
        } else {
          response = await http.get(Uri.parse(
            'https://nodejs-mysql-railway-t-production.up.railway.app/clientes',
          ));
        }
      }
      
      
      if (response.statusCode == 200) {
        //print('exito con  api ya que es web y online');
        var data = json.decode(response.body);
        
        List<Cliente> clientesLista = [];

        //print('entrando a recorrer los vendedores del json');
        for (var clienteData in data) {        
          
          Cliente cliente = Cliente(
            codigoCliente: clienteData['CodigoCliente'],
            nombre: clienteData['Nombre'],
            nombreBusqueda: clienteData['NombreBusqueda'],
            razonSocial: clienteData['RazonSocial'],
            direccion: clienteData['Direccion'],
            diasVisita: int.parse(clienteData['DiasVisita'].toString()),
            telefonos: clienteData['Telefonos'],
            limiteCredito: double.parse(clienteData['LimiteCredito']),
            saldoMonedaTotal: double.parse(clienteData['SaldoMonedaTotal']),
            saldoMonedaVencido: double.parse(clienteData['SaldoMonedaVencido']),
            ultimoPago: DateTime.parse(clienteData['ultimopago']),
            proximoVencer: int.parse(clienteData['ProximoVencer'].toString()),

            promedioDiasPagoT: int.parse(clienteData['PromedioDiasPagoT'].toString()),
            promedioDiasPagoG: int.parse(clienteData['PromedioDiasPagoG'].toString()),
            promedioDiasPagoTyG: int.parse(clienteData['PromedioDiasPagoTyG'].toString()),
            proximoVencerT: int.parse(clienteData['ProximoVencerT'].toString()),
            proximoVencerG: int.parse(clienteData['ProximoVencerG'].toString()),
            proximoVencerTyG: int.parse(clienteData['ProximoVencerTyG'].toString()),
            saldoMonedaTotalT: double.parse(clienteData['SaldoMonedaTotalT']),
            saldoMonedaTotalG: double.parse(clienteData['SaldoMonedaTotalG']),
            saldoMonedaTotalTyG: double.parse(clienteData['SaldoMonedaTotalTyG']),
            saldoMonedaVencidoT: double.parse(clienteData['SaldoMonedaVencidoT']),
            saldoMonedaVencidoG: double.parse(clienteData['SaldoMonedaVencidoG']),
            saldoMonedaVencidoTyG: double.parse(clienteData['SaldoMonedaVencidoTyG']),

            estatus: clienteData['Estatus'],
            tarifa: clienteData['Tarifa'],

            ultimoPedido: DateTime.parse(clienteData['UltimoPedido']),
            ultimaCompra: DateTime.parse(clienteData['UltimaCompra']),
            ultimaVisita: DateTime.parse(clienteData['UltimaVisita']),

            fechaSync: DateTime.parse(clienteData['FechaSync']),

            proximoVencerViewTFecha: _parseDate(clienteData['ProximoVencerViewT_Fecha']) ?? DateTime(1970, 1, 1),
            proximoVencerViewGFecha: _parseDate(clienteData['ProximoVencerViewG_Fecha']) ?? DateTime(1970, 1, 1),
            proximoVencerViewTyGFecha: _parseDate(clienteData['ProximoVencerViewTyG_Fecha']) ?? DateTime(1970, 1, 1),

            descuentoPromedio: double.tryParse(clienteData['DescuentoPromedio'] ?? '0') ?? 0.0,
            ultimoDescuento: double.tryParse(clienteData['UltimoDescuento'] ?? '0') ?? 0.0,
            diasCreditoPromedio: int.tryParse(clienteData['DiasCreditoPromedio']?.toString() ?? '0') ?? 0,
            ultimoDiasCredito: int.tryParse(clienteData['UltimoDiasCredito']?.toString() ?? '0') ?? 0,
            diasPagoTyGPromedio: int.tryParse(clienteData['DiasPagoTyGPromedio']?.toString() ?? '0') ?? 0,
            ultimoDiasPagoTyG: int.tryParse(clienteData['UltimoDiasPagoTyG']?.toString() ?? '0') ?? 0,
            pagoBolivares: double.tryParse(clienteData['PagoBolivares'] ?? '0') ?? 0.0,
            pagoDolares: double.tryParse(clienteData['PagoDolares'] ?? '0') ?? 0.0,
            ventaToresca: double.tryParse(clienteData['VentaToresca'] ?? '0') ?? 0.0,
            ventaGrupo: double.tryParse(clienteData['VentaGrupo'] ?? '0') ?? 0.0,
            mesesConsulta: int.tryParse(clienteData['MesesConsulta']?.toString() ?? '0') ?? 0,
            periodoVenta: int.tryParse(clienteData['PeriodoVenta']?.toString() ?? '0') ?? 0,
            ultimaVenta: int.tryParse(clienteData['UltimaVenta']?.toString() ?? '0') ?? 0,
            //ultimaVentaFecha: _parseDate(clienteData['UltimaVenta_Fecha']),
            ultimaVentaFecha: _parseDate(clienteData['UltimaVenta_Fecha']) ?? DateTime(1970, 1, 1),
            frecuenciaVenta: int.tryParse(clienteData['FrecuenciaVenta']?.toString() ?? '0') ?? 0,
          );

          clientesLista.add(cliente);

        }

        return clientesLista;
        
      } else {
        throw Exception('Failed to fetch clientes');
      }
      
      
    }

    // Si no estás en Web o el modo es "Offline", consulta la base de datos local

    // Realiza una consulta a la tabla "clientes"
    final List<Map<String, dynamic>> result = await db.query(
      'clientes',
      //where: 'Estatus = ?',
      //whereArgs: ['A'],
      where: "SUBSTR(CodigoCliente, 1, 2) IN ('C-', 'E-', 'G-', 'J-', 'V-') AND SUBSTR(CodigoCliente, 3, 1) BETWEEN '0' AND '9'",

      orderBy: 'SaldoMonedaTotal DESC', 
    );

    // Convierte cada mapa en un objeto Cliente
    final List<Cliente> clientes =
        result.map((map) => Cliente.fromMap(map)).toList();

    // Retorna los clientes obtenidos
    return clientes;
  }

  

  Future<Cliente> getClienteEspecifico(String codigoCliente) async {
    final db = await openDatabase();
    //Cliente? clientehttp;

    
    
    // Realiza una consulta a la tabla "clientes"
    final List<Map<String, dynamic>> result = await db.query('clientes', where: 'codigoCliente = ?', whereArgs: [codigoCliente]);
      
    // Convierte cada mapa en un objeto Cliente
    Cliente clienteEspecifico = Cliente.fromMap(result.first);

    // Retorna los clientes obtenidos
    return clienteEspecifico;
  }

  Future<Cliente> getClienteEspecificohttp(String codigoCliente) async {
    final response = await http.get(Uri.parse(
      'https://nodejs-mysql-railway-t-production.up.railway.app/ClientesEspecifico/$codigoCliente',
    ));

    var data = json.decode(response.body);

    Cliente clienteEspecifico = Cliente(
      codigoCliente: data[0]['CodigoCliente'],
      nombre: data[0]['Nombre'],
      nombreBusqueda: data[0]['NombreBusqueda'],
      razonSocial: data[0]['RazonSocial'],
      direccion: data[0]['Direccion'],
      diasVisita: int.parse(data[0]['DiasVisita'].toString()),
      telefonos: data[0]['Telefonos'],
      limiteCredito: double.parse(data[0]['LimiteCredito']),
      saldoMonedaTotal: double.parse(data[0]['SaldoMonedaTotal']),
      saldoMonedaVencido: double.parse(data[0]['SaldoMonedaVencido']),
      ultimoPago: DateTime.parse(data[0]['ultimopago']),
      proximoVencer: int.parse(data[0]['ProximoVencer'].toString()),

      promedioDiasPagoT: int.parse(data[0]['PromedioDiasPagoT'].toString()),
      promedioDiasPagoG: int.parse(data[0]['PromedioDiasPagoG'].toString()),
      promedioDiasPagoTyG: int.parse(data[0]['PromedioDiasPagoTyG'].toString()),
      proximoVencerT: int.parse(data[0]['ProximoVencerT'].toString()),
      proximoVencerG: int.parse(data[0]['ProximoVencerG'].toString()),
      proximoVencerTyG: int.parse(data[0]['ProximoVencerTyG'].toString()),
      saldoMonedaTotalT: double.parse(data[0]['SaldoMonedaTotalT']),
      saldoMonedaTotalG: double.parse(data[0]['SaldoMonedaTotalG']),
      saldoMonedaTotalTyG: double.parse(data[0]['SaldoMonedaTotalTyG']),
      saldoMonedaVencidoT: double.parse(data[0]['SaldoMonedaVencidoT']),
      saldoMonedaVencidoG: double.parse(data[0]['SaldoMonedaVencidoG']),
      saldoMonedaVencidoTyG: double.parse(data[0]['SaldoMonedaVencidoTyG']),

      estatus: data[0]['Estatus'],
      tarifa: data[0]['Tarifa'],

      ultimoPedido: DateTime.parse(data[0]['UltimoPedido']),
      ultimaCompra: DateTime.parse(data[0]['UltimaCompra']),
      ultimaVisita: DateTime.parse(data[0]['UltimaVisita']),

      fechaSync: DateTime.parse(data[0]['FechaSync']),

      proximoVencerViewTFecha: _parseDate(data[0]['ProximoVencerViewT_Fecha']) ?? DateTime(1970, 1, 1),
      proximoVencerViewGFecha: _parseDate(data[0]['ProximoVencerViewG_Fecha']) ?? DateTime(1970, 1, 1),
      proximoVencerViewTyGFecha: _parseDate(data[0]['ProximoVencerViewTyG_Fecha']) ?? DateTime(1970, 1, 1),

      descuentoPromedio: double.tryParse(data[0]['DescuentoPromedio'] ?? '0') ?? 0.0,
      ultimoDescuento: double.tryParse(data[0]['UltimoDescuento'] ?? '0') ?? 0.0,
      diasCreditoPromedio: int.tryParse(data[0]['DiasCreditoPromedio']?.toString() ?? '0') ?? 0,
      ultimoDiasCredito: int.tryParse(data[0]['UltimoDiasCredito']?.toString() ?? '0') ?? 0,
      diasPagoTyGPromedio: int.tryParse(data[0]['DiasPagoTyGPromedio']?.toString() ?? '0') ?? 0,
      ultimoDiasPagoTyG: int.tryParse(data[0]['UltimoDiasPagoTyG']?.toString() ?? '0') ?? 0,
      pagoBolivares: double.tryParse(data[0]['PagoBolivares'] ?? '0') ?? 0.0,
      pagoDolares: double.tryParse(data[0]['PagoDolares'] ?? '0') ?? 0.0,
      ventaToresca: double.tryParse(data[0]['VentaToresca'] ?? '0') ?? 0.0,
      ventaGrupo: double.tryParse(data[0]['VentaGrupo'] ?? '0') ?? 0.0,
      mesesConsulta: int.tryParse(data[0]['MesesConsulta']?.toString() ?? '0') ?? 0,
      periodoVenta: int.tryParse(data[0]['PeriodoVenta']?.toString() ?? '0') ?? 0,
      ultimaVenta: int.tryParse(data[0]['UltimaVenta']?.toString() ?? '0') ?? 0,
      //ultimaVentaFecha: _parseDate(data[0]['UltimaVenta_Fecha']),
      ultimaVentaFecha: _parseDate(data[0]['UltimaVenta_Fecha']) ?? DateTime(1970, 1, 1),
      frecuenciaVenta: int.tryParse(data[0]['FrecuenciaVenta']?.toString() ?? '0') ?? 0,
    );
   
    return clienteEspecifico;
  }

  Future<void> cargaProductos(String fechaRefresh) async {
    //print('${codigoVendedor} ');
    //String? fechaSincronizacion = fechaRefresh;
    String? fechaSincronizacion = await getFechaSync();

    if (fechaRefresh!='carga'){
      if (fechaSincronizacion != null) {
      DateTime fecha1 = DateFormat('yyyy-MM-dd HH:mm:ss').parse(fechaSincronizacion);
      DateTime fecha2 = DateFormat('yyyy-MM-dd HH:mm:ss').parse(fechaRefresh);

      // Ahora puedes comparar las fechas
      int comparacion = fecha1.compareTo(fecha2);

      if (comparacion < 0) {
        print('fechaSincronizacion es más antigua que fechaRefresh: ${fechaSincronizacion}');
      } else if (comparacion > 0) {
        print('fechaRefresh es más antigua que fechaSincronizacion: ${fechaRefresh}');
        fechaSincronizacion = fechaRefresh;
      } else {
        print('Ambas fechas son iguales');
      }
      
      } else {
        print('Una o ambas fechas son nulas');
      }  
    }

    try {
      final response = await http.get(Uri.parse(
        'https://nodejs-mysql-railway-t-production.up.railway.app/productos/$fechaSincronizacion',
      ));
      if (response.statusCode == 200) {
        print(' exito api productos');
        var data = json.decode(response.body);

        List<Map<String, dynamic>> productosBatch = [];

        //List<Cliente> clientes = [];
        for (var productoData in data) {
          
          //print(' exito api ${productoData['CodigoProducto']} - ${productoData['Nombre']} - ${productoData['NombreBusqueda']} - ${productoData['IVA']} - ${productoData['CantidadxBulto']} - ${double.parse(productoData['Existencia'])} - ${double.parse(productoData['Existencia02'])} - ${double.parse(productoData['Existencia03'])} - ${double.parse(productoData['ExistenciaVenta'])} - ${double.parse(productoData['PedidoVenta'])} - ${double.parse(productoData['PrecioMoneda'])}  -  -   ');
          
          Producto producto = Producto(
            codigoProducto: productoData['CodigoProducto'],
            nombre: productoData['Nombre'],
            nombreBusqueda: productoData['NombreBusqueda'],
            iva: productoData['IVA'],
            cantidadxBulto: double.parse(productoData['CantidadxBulto']),
            existencia: double.parse(productoData['Existencia']),
            existencia02: double.parse(productoData['Existencia02']),
            existencia03: double.parse(productoData['Existencia03']),
            existenciaVenta: double.parse(productoData['ExistenciaVenta']),
            pedidoVenta: double.parse(productoData['PedidoVenta']),
            precioMoneda: double.parse(productoData['PrecioMoneda']),
            codigoGrupo: productoData['CodigoGrupo'],
            marca: productoData['Marca'],
            precioMonedaB: productoData['PrecioMonedaB'],
            fechaSync: DateTime.parse(productoData['FechaSync']),
            precioMonedaC: productoData['PrecioMonedaC'],
            precioMonedaD: productoData['PrecioMonedaD'],
          );

          productosBatch.add(producto.toMap());

          // Insertar en lotes cada 250 clientes
          if (productosBatch.length >= 250) {
            await insertProductosEnLote(productosBatch);
            productosBatch.clear();
          }

          //print('${productoData['CodigoCliente']} - ${productoData['CodigoCliente']} ');
          
          // Guardar el producto en la base de datos
          //await insertProducto(producto);

          //productos.add(producto);
        }

        // Insertar los clientes restantes
        if (productosBatch.isNotEmpty) {
          await insertProductosEnLote(productosBatch);
        }

        // Puedes retornar la lista de productos si lo deseas
        // return productos;
      } else {
        throw Exception('Failed to fetch productos');
      }
    } catch (error) {
      print('Error al cargar los productoss: $error');
    }
  }

  Future<void> cargaInicialProductos() async {
    //print('${codigoVendedor} ');
    //String? fechaSincronizacion = await getFechaSync();
    
    _productosTotales = 0;
    _productosIngresados = 0;
    _productosProgreso = 0;

    try {
      final response = await http.get(Uri.parse(
        'https://nodejs-mysql-railway-t-production.up.railway.app/productos',
      ));
      if (response.statusCode == 200) {
        print(' exito api productos ini');
        var data = json.decode(response.body);
        
        if (data is List) {
          //longitud = data.length;
          _productosTotales = data.length;
        }
        print('longitud productos: ${_productosTotales}');

        List<Map<String, dynamic>> productosBatch = [];

        //List<Cliente> clientes = [];
        for (var productoData in data) {
          
          //print(' exito api ${productoData['CodigoProducto']} - ${productoData['Nombre']} - ${productoData['NombreBusqueda']} - ${productoData['IVA']} - ${productoData['CantidadxBulto']} - ${double.parse(productoData['Existencia'])} - ${double.parse(productoData['Existencia02'])} - ${double.parse(productoData['Existencia03'])} - ${double.parse(productoData['ExistenciaVenta'])} - ${double.parse(productoData['PedidoVenta'])} - ${double.parse(productoData['PrecioMoneda'])}  -  -   ');
          
          Producto producto = Producto(
            codigoProducto: productoData['CodigoProducto'],
            nombre: productoData['Nombre'],
            nombreBusqueda: productoData['NombreBusqueda'],
            iva: productoData['IVA'],
            cantidadxBulto: double.parse(productoData['CantidadxBulto']),
            existencia: double.parse(productoData['Existencia']),
            existencia02: double.parse(productoData['Existencia02']),
            existencia03: double.parse(productoData['Existencia03']),
            existenciaVenta: double.parse(productoData['ExistenciaVenta']),
            pedidoVenta: double.parse(productoData['PedidoVenta']),
            precioMoneda: double.parse(productoData['PrecioMoneda']),
            codigoGrupo: productoData['CodigoGrupo'],
            marca: productoData['Marca'],
            precioMonedaB: double.parse(productoData['PrecioMonedaB']),
            fechaSync: DateTime.parse(productoData['FechaSync']),
            precioMonedaC: double.parse(productoData['PrecioMonedaC']),
            precioMonedaD: double.parse(productoData['PrecioMonedaD']),
          );

          productosBatch.add(producto.toMap());

          // Insertar en lotes cada 250 clientes
          if (productosBatch.length >= 250) {
            await insertProductosEnLote(productosBatch);
            productosBatch.clear();
          }

          //print('${productoData['CodigoCliente']} - ${productoData['CodigoCliente']} ');
          
          // Guardar el producto en la base de datos
          //await insertProducto(producto);

          //progreso++;
          _productosIngresados++;
          _productosProgreso = roundDouble(_productosIngresados/_productosTotales, 2) ;

          //print('Progreso: ${_productosIngresados}');

          //productos.add(producto);
        }
        // Insertar los clientes restantes
        if (productosBatch.isNotEmpty) {
          await insertProductosEnLote(productosBatch);
        }

        // Puedes retornar la lista de productos si lo deseas
        // return productos;
      } else {
        throw Exception('Failed to fetch productos');
      }
    } catch (error) {
      print('Error al cargar los productoss: $error');
    }
  }

  Future<void> insertProducto(Producto producto) async {
    final db = await openDatabase();
    if (kIsWeb) {
      // Lógica para la web
      await db.insert(
        'productos',
        producto.toMap(),
        conflictAlgorithm: sqlWeb.ConflictAlgorithm.replace,
      );
    } else {
      // Lógica para otras plataformas
      await db.insert(
        'productos',
        producto.toMap(),
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
    }
  }

  Future<void> insertProductosEnLote(List<Map<String, dynamic>> productosBatch) async {
    final db = await openDatabase();

    if (kIsWeb) {
      for (var producto in productosBatch) {
        await db.insert(
          'productos',
          producto,
          conflictAlgorithm: sqlWeb.ConflictAlgorithm.replace,
        );
      }
    } else {
      await db.transaction((txn) async {
        for (var producto in productosBatch) {
          await txn.insert(
            'productos',
            producto,
            conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
          );
        }
      });
    }
  }
  
  Future<List<Producto>> getProductos() async {
    final db = await openDatabase();

    // Verifica el modo desde la tabla "informacion"
    final List<Map<String, dynamic>> infoResult = await db.query(
      'informacion',
      where: 'info = ?',
      whereArgs: ['modo'],
    );

    final String modo = infoResult.isNotEmpty ? infoResult.first['valorText'] : 'Offline';

    // Verifica si estás en Web
    if (kIsWeb && modo == 'Online') {
      
      //print('entro en la api ya que es web y online');

      // Si estamos en WEB y el modo es "Online", usa la API
      final response = await http.get(
        Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/productos'),
      );
      
      if (response.statusCode == 200) {
        //print('exito con  api ya que es web y online');
        var data = json.decode(response.body);
        
        List<Producto> productosLista = [];

        //print('entrando a recorrer los vendedores del json');
        for (var productoData in data) {

          Producto producto = Producto(
            codigoProducto: productoData['CodigoProducto'],
            nombre: productoData['Nombre'],
            nombreBusqueda: productoData['NombreBusqueda'],
            iva: productoData['IVA'],
            cantidadxBulto: double.parse(productoData['CantidadxBulto']),
            existencia: double.parse(productoData['Existencia']),
            existencia02: double.parse(productoData['Existencia02']),
            existencia03: double.parse(productoData['Existencia03']),
            existenciaVenta: double.parse(productoData['ExistenciaVenta']),
            pedidoVenta: double.parse(productoData['PedidoVenta']),
            precioMoneda: double.parse(productoData['PrecioMoneda']),
            codigoGrupo: productoData['CodigoGrupo'],
            marca: productoData['Marca'],
            precioMonedaB: double.parse(productoData['PrecioMonedaB']),
            fechaSync: DateTime.parse(productoData['FechaSync']),
            precioMonedaC: double.parse(productoData['PrecioMonedaC']),
            precioMonedaD: double.parse(productoData['PrecioMonedaD']),
          );

          productosLista.add(producto);       
        }
        
        return productosLista;
      } else {
        throw Exception('Failed to fetch productos');
      }
      
      
    }

    // Si no estás en Web o el modo es "Offline", consulta la base de datos local


    // Realiza una consulta a la tabla "productos"
    final List<Map<String, dynamic>> result = await db.query('productos', orderBy: 'CodigoGrupo ASC, CodigoProducto ASC');

    // Convierte cada mapa en un objeto producto
    final List<Producto> productos =
        result.map((map) => Producto.fromMap(map)).toList();

    // Retorna los productos obtenidos
    return productos;
  }

  Future<void> forzarCargaProductos() async {
    final db = await openDatabase();

    // Borrar la tabla si existe
    await db.execute('DROP TABLE IF EXISTS productos');
    print('Tabla productos borrada');

    // Crear de nuevo la tabla productos
    await db.execute("CREATE TABLE productos(codigoProducto TEXT PRIMARY KEY, nombre TEXT, nombreBusqueda TEXT, iva TEXT, cantidadxBulto REAL, existencia REAL, existencia02 REAL, existencia03 REAL, existenciaVenta REAL, pedidoVenta REAL, precioMoneda REAL, codigoGrupo TEXT, marca TEXT, precioMonedaB REAL, fechaSync TEXT, precioMonedaC REAL, precioMonedaD REAL)");
    print('Tabla productos creada');

    // Ejecutar la carga inicial de productos
    await cargaInicialProductos();
    print('carga inicial productos ejecutada');
  }
  

  Future<String?> getContadores(String documento) async {
    final db = await openDatabase();

    final List<Map<String, dynamic>> result = await db.rawQuery(
      "SELECT contador FROM contadores WHERE documento = ? LIMIT 1",
      [documento],
    );

    if (result.isNotEmpty) {
      return result[0]['contador'].toString();
    } else {
      return '';
    }
  }

  Future<String?> getFechaSync() async {
    final db = await openDatabase();

    final List<Map<String, dynamic>> result = await db.rawQuery(
      "SELECT valorText FROM informacion WHERE info = 'fechaSincronizacion' LIMIT 1",
    );

    if (result.isNotEmpty) {
      // Obtiene el valor del campo 'valorText' como cadena
      String fechaTexto = result[0]['valorText'].toString();

      // Convierte la cadena de fecha a un objeto DateTime
      DateTime fecha = DateTime.parse(fechaTexto);

      // Formatea la fecha y hora en el formato deseado
      String fechaFormateada = DateFormat('yyyy-MM-dd HH:mm:ss').format(fecha);

      // Devuelve la fecha formateada
      return fechaFormateada;
      
    } else {
      return '2020-01-01 00:00:00';
    }
  }

  Future<void> updateFechaSync() async {
    final db = await openDatabase();

    // Obtén la fecha y hora actual en UTC
    DateTime fechaActual = DateTime.now().toUtc();

    // Ajusta la fecha y hora a la zona horaria de Caracas (UTC-4)
    DateTime fechaFormateada = fechaActual.subtract(Duration(hours: 4));

    // Formatea la fecha y hora en el formato deseado
    String fechaFormateadaString = DateFormat('yyyy-MM-dd HH:mm:ss').format(fechaFormateada);

    // Actualiza el registro fechaSincronizacion en la tabla informacion
    await db.update(
      'informacion',
      {'valorText': fechaFormateadaString},
      where: 'info = ?',
      whereArgs: ['fechaSincronizacion'],
    );
  }
  
  Future<String?> getUsuarioActual() async {
    final db = await openDatabase();

    final List<Map<String, dynamic>> result = await db.rawQuery(
      "SELECT valorText FROM informacion WHERE info = 'usuarioActual' LIMIT 1",
    );

    if (result.isNotEmpty) {
      // Obtiene el valor del campo 'valorText' como cadena
      String usuarioActual = result[0]['valorText'].toString();

      // Devuelve la cadena de usuarioActual
      return usuarioActual;
      
    } else {
      return 'N';
    }
  }

  Future<Usuario?> getUsuarioObj() async {
    final db = await openDatabase();
    String? usuario = await getUsuarioActual();
    
    // Realiza una consulta a la tabla "vendedores" filtrando por el código de vendedor
    final List<Map<String, dynamic>> result = await db.query('usuarios', where: 'usuario = ?', whereArgs: [usuario]);

    if (result.isNotEmpty) {
      // Convierte el mapa en un objeto Vendedor
      Usuario usuario = Usuario.fromMap(result.first);

      // Retorna el usuario obtenido
      return usuario;
    } else {
      // No se encontró ningún usuario con el código especificado
      return null;
    }
  }

  Future<void> updateUsuarioActual(String usuarioActual) async {
    final db = await openDatabase(); 

    // Actualiza el registro usuarioActual en la tabla informacion
    await db.update(
      'informacion',
      {'valorText': usuarioActual},
      where: 'info = ?',
      whereArgs: ['usuarioActual'],
    );
  }

  Future<String?> getVersionActual() async {
    final db = await openDatabase();

    final List<Map<String, dynamic>> result = await db.rawQuery(
      "SELECT valorText FROM informacion WHERE info = 'versionActual' LIMIT 1",
    );

    if (result.isNotEmpty) {
      // Obtiene el valor del campo 'valorText' como cadena
      String usuarioActual = result[0]['valorText'].toString();

      // Devuelve la cadena de usuarioActual
      return usuarioActual;
      
    } else {
      return 'Sin Ver.';
    }
  }

  Future<void> updateVersionActual() async {
    final db = await openDatabase(); 

    // Actualiza el registro versionActual en la tabla informacion
    if (kIsWeb) {
      // Lógica para la web
      await db.insert(
        'informacion',
        {'info': 'versionActual', 'valorText': _versionInstalada},
        conflictAlgorithm: sqlWeb.ConflictAlgorithm.replace,
      );
    } else {
      // Lógica para otras plataformas
      await db.insert(
        'informacion',
        {'info': 'versionActual', 'valorText': _versionInstalada},
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
    }
    /*
    await db.update(
      'informacion',
      {'valorText': versionActual},
      where: 'info = ?',
      whereArgs: ['versionActual'],
    );
    */
  }

  Future<String?> getVendedorActual() async {
    final db = await openDatabase();

    final List<Map<String, dynamic>> result = await db.rawQuery(
      "SELECT valorText FROM informacion WHERE info = 'vendedorActual' LIMIT 1",
    );

    if (result.isNotEmpty) {
      // Obtiene el valor del campo 'valorText' como cadena
      String vendedorActual = result[0]['valorText'].toString();

      // Devuelve la cadena de vendedorActual
      return vendedorActual;
      
    } else {
      return 'T';
    }
  }

  Future<void> updateBusquedaActual(String busquedaActual) async {
    final db = await openDatabase(); 

    print("objectaaaaa");
    // Actualiza el registro usuarioActual en la tabla informacion
    await db.update(
      'informacion',
      {'valorText': busquedaActual},
      where: 'info = ?',
      whereArgs: ['busquedaActual'],
    );
    print("object");
  }
  
  Future<String> getBusquedaActual() async {
    final db = await openDatabase();

    final List<Map<String, dynamic>> result = await db.rawQuery(
      "SELECT valorText FROM informacion WHERE info = 'busquedaActual' LIMIT 1",
    );

    if (result.isNotEmpty) {
      // Obtiene el valor del campo 'valorText' como cadena
      String busquedaActual = result[0]['valorText'].toString();

      // Devuelve la cadena de vendedorActual
      return busquedaActual;
      
    } else {
      return '';
    }
  }

  Future<Vendedor> getVendedorObj() async {
    final db = await openDatabase();

    String? codigoVendedor = await getVendedorActual();
    
    // Realiza una consulta a la tabla "vendedores" filtrando por el código de vendedor
    final List<Map<String, dynamic>> result = await db.query('vendedores', where: 'codigoVendedor = ?', whereArgs: [codigoVendedor]);
    //print('objectaaax ${codigoVendedor}');
    //print('objectaaasx ${result.first['nombre']}');
    if (result.isNotEmpty) {
      // Convierte el mapa en un objeto Vendedor
      Vendedor vendedor = Vendedor.fromMap(result.first);
      // Retorna el vendedor obtenido
      return vendedor;
    } else {
      // No se encontró ningún vendedor con el código especificado
      final List<Map<String, dynamic>> result2 = await db.query('vendedores');
      Vendedor vendedor2 = Vendedor.fromMap(result2.first);
      return vendedor2;
    }
  }

  Future<Vendedor> getVendedorObjSelect(String codigoVendedor) async {
    final db = await openDatabase();

    //String? codigoVendedor = await getVendedorActual();
    
    // Realiza una consulta a la tabla "vendedores" filtrando por el código de vendedor
    final List<Map<String, dynamic>> result = await db.query('vendedores', where: 'codigoVendedor = ?', whereArgs: [codigoVendedor]);
    //print('objectaaax ${codigoVendedor}');
    //print('objectaaasx ${result.first['nombre']}');
    if (result.isNotEmpty) {
      // Convierte el mapa en un objeto Vendedor
      Vendedor vendedor = Vendedor.fromMap(result.first);
      // Retorna el vendedor obtenido
      return vendedor;
    } else {
      // No se encontró ningún vendedor con el código especificado
      final List<Map<String, dynamic>> result2 = await db.query('vendedores');
      Vendedor vendedor2 = Vendedor.fromMap(result2.first);
      return vendedor2;
    }
  }

  Future<void> updateVendedorActual(String vendedorActual) async {
    final db = await openDatabase(); 

    // Actualiza el registro vendedorActual en la tabla informacion
    await db.update(
      'informacion',
      {'valorText': vendedorActual},
      where: 'info = ?',
      whereArgs: ['vendedorActual'],
    );
  }

  Future<bool?> getLogged() async {
    final db = await openDatabase();

    final List<Map<String, dynamic>> result = await db.rawQuery(
      "SELECT valorText FROM informacion WHERE info = 'logged' LIMIT 1",
    );

    if (result.isNotEmpty) {
      // Obtiene el valor del campo 'valorText' como cadena
      String logged= result[0]['valorText'].toString();

      if (logged=='S') {
        return true;
      } else {
        return false;
      }      
    } else {
      return false;
    }
  }

  Future<void> updateLogged() async {
    final db = await openDatabase(); 

    // Actualiza el registro vendedorActual en la tabla informacion
    await db.update(
      'informacion',
      {'valorText': 'S'},
      where: 'info = ?',
      whereArgs: ['logged'],
    );
  }

  Future<void> updateModo(bool modo) async {
    final db = await openDatabase(); 

    // Define el valor de `valorText` según el valor de `modo`
    final valorText = modo ? 'Online' : 'Offline';

    if (kIsWeb) {
      // Lógica para la web
      // Inserta o reemplaza en la tabla 'informacion'
      await db.insert(
        'informacion',
        {
          'info': 'modo', // Cambia 'info' a 'modo'
          'valorText': valorText,
        },
        conflictAlgorithm: sqlWeb.ConflictAlgorithm.replace,
      );
    } 
    
  }


  Future<void> updateLogout() async {
    final db = await openDatabase(); 

    // Actualiza el registro vendedorActual en la tabla informacion
    await db.update(
      'informacion',
      {'valorText': 'N'},
      where: 'info = ?',
      whereArgs: ['logged'],
    );

    // Borra todo el contenido de la tabla clientes
    await db.delete('clientes');
  }

  Future<void> validarUsuarioActivo() async {
    final db = await openDatabase();
    String? usuario = await getUsuarioActual();
    
    //print ('ANTES DE HTTP VALIDAR USUARIO');
    // Realiza una consulta a la tabla "vendedores" filtrando por el código de vendedor
    final response = await http.get(
      Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/Usuarios/$usuario')
    );
    //print ('DESPUES DE HTTP VALIDAR USUARIO');
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      
      String estatus = data[0]['Estatus'].toString();
      //print ('200 DE HTTP VALIDAR USUARIO, ${estatus}');
      if (estatus == '0') {
        updateLogout();
        print ('salir login, ${estatus}');
      }
    }
  }

  Future<String?> versionDisponible() async {
    final db = await openDatabase();
    String? usuario = await getUsuarioActual();
    
    //print ('ANTES DE HTTP VALIDAR USUARIO');
    // Realiza una consulta a la tabla "vendedores" filtrando por el código de vendedor
    final response = await http.get(
      Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/VersionDisponible')
    );
    //print ('DESPUES DE HTTP VALIDAR USUARIO');
    
    if (response.statusCode == 200) {
      final data = json.decode(response.body);
      
      String estatus = data[0]['Numero'].toString();
      return estatus;
    } else {
      return 'Ver no';
    }
  }
  
  Future<void> updateContador(String documento) async {
    final db = await openDatabase();

    // Obtener el contador actual
    final List<Map<String, dynamic>> result = await db.rawQuery(
      "SELECT contador FROM contadores WHERE documento = ? LIMIT 1",
      [documento],
    );

    if (result.isNotEmpty) {
      // Obtener el contador actual y convertirlo a un entero
      final int currentCount = int.parse(result[0]['contador'].toString());

      // Incrementar el contador en 1
      final int newCount = currentCount + 1;

      // Formatear el nuevo contador con ceros a la izquierda
      final String formattedCount = newCount.toString().padLeft(5, '0');

      // Actualizar el campo contador en la base de datos
      await db.rawUpdate(
        "UPDATE contadores SET contador = ? WHERE documento = ?",
        [formattedCount, documento],
      );
    }
  }

  Future<void> insertPedidosEspera(PedidoEspera pedidoEspera) async {
    final db = await openDatabase();
    if (kIsWeb) {
      // Lógica para la web
      await db.insert(
        'pedidosEspera',
        pedidoEspera.toMap(),
        conflictAlgorithm: sqlWeb.ConflictAlgorithm.replace,
      );
    } else {
      // Lógica para otras plataformas
      await db.insert(
        'pedidosEspera',
        pedidoEspera.toMap(),
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
    }
  }
  
  Future<void> insertPedidosEsperaTemp(PedidoEspera pedidoEspera) async {
    final db = await openDatabase();
    if (kIsWeb) {
      // Lógica para la web
      await db.insert(
        'pedidosEsperaTemp',
        pedidoEspera.toMap(),
        conflictAlgorithm: sqlWeb.ConflictAlgorithm.replace,
      );
    } else {
      // Lógica para otras plataformas
      await db.insert(
        'pedidosEsperaTemp',
        pedidoEspera.toMap(),
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
    }
  }

  Future<List<PedidoEspera>> getPedidosEsperaAll() async {
    final db = await openDatabase();

    // Realiza una consulta a la tabla "pedidosEspera"
    final List<Map<String, dynamic>> result = await db.query('pedidosEspera', orderBy: 'fecha DESC');

    // Convierte cada mapa en un objeto pedidosEspera
    final List<PedidoEspera> pedidosEspera =
        result.map((map) => PedidoEspera.fromMap(map)).toList();

    // Retorna los productos obtenidos
    return pedidosEspera;
  }

  Future<PedidoEspera> getPedidosEspera(String numero) async {
    final db = await openDatabase();

    // Realiza una consulta a la tabla "pedidosEspera"
    final List<Map<String, dynamic>> result = await db.rawQuery(
      "SELECT * FROM pedidosEspera WHERE numero = ?",
      [numero],
    );

    // Convierte cada mapa en un objeto pedidosEspera
    final List<PedidoEspera> pedidosEspera =
        result.map((map) => PedidoEspera.fromMap(map)).toList();

    // Retorna los productos obtenidos
    return pedidosEspera[0];
  }

  Future<PedidoEspera> getPedidosEsperaTemp(String numero) async {
    final db = await openDatabase();

    // Realiza una consulta a la tabla "pedidosEspera"
    final List<Map<String, dynamic>> result = await db.rawQuery(
      "SELECT * FROM pedidosEsperaTemp WHERE numero = ?",
      [numero],
    );

    // Convierte cada mapa en un objeto pedidosEspera
    final List<PedidoEspera> pedidosEspera =
        result.map((map) => PedidoEspera.fromMap(map)).toList();

    // Retorna los productos obtenidos
    return pedidosEspera[0];
  }

  Future<bool> hayPedidosEsperaTemp() async {
    final db = await openDatabase();

    // Realiza una consulta a la tabla "pedidosEsperaTemp"
    final List<Map<String, dynamic>> result =
        await db.rawQuery("SELECT * FROM pedidosEsperaTemp");

    // Convierte cada mapa en un objeto pedidosEspera
    final List<PedidoEspera> pedidosEspera =
        result.map((map) => PedidoEspera.fromMap(map)).toList();

    // Retorna true si hay al menos un pedido en espera, false de lo contrario
    return pedidosEspera.isNotEmpty;
  }

  Future<void> insertPedidosRenglonesEspera(PedidoRenglonEspera pedidoRenglonEspera) async {
    final db = await openDatabase();
    if (kIsWeb) {
      // Lógica para la web
      await db.insert(
        'pedidosRenglonesEspera',
        pedidoRenglonEspera.toMap(),
        conflictAlgorithm: sqlWeb.ConflictAlgorithm.replace,
      );
    } else {
      // Lógica para otras plataformas
      await db.insert(
        'pedidosRenglonesEspera',
        pedidoRenglonEspera.toMap(),
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
    }
  }

  Future<void> insertPedidosRenglonesEsperaTemp(PedidoRenglonEspera pedidoRenglonEspera) async {
    final db = await openDatabase();
    if (kIsWeb) {
      // Lógica para la web
      await db.insert(
        'pedidosRenglonesEsperaTemp',
        pedidoRenglonEspera.toMap(),
        conflictAlgorithm: sqlWeb.ConflictAlgorithm.replace,
      );
    } else {
      // Lógica para otras plataformas
      await db.insert(
        'pedidosRenglonesEsperaTemp',
        pedidoRenglonEspera.toMap(),
        conflictAlgorithm: sqflite.ConflictAlgorithm.replace,
      );
    }
  }

  Future<List<PedidoRenglonEspera>> getPedidosRenglonesEspera(String numero) async {
    final db = await openDatabase();

    // Realiza una consulta a la tabla "pedidosEspera"
    final List<Map<String, dynamic>> result = await db.rawQuery(
      "SELECT * FROM pedidosRenglonesEspera WHERE numero = ? ORDER BY indice ASC",
      [numero],
    );

    // Convierte cada mapa en un objeto pedidosEspera
    final List<PedidoRenglonEspera> pedidosEspera =
        result.map((map) => PedidoRenglonEspera.fromMap(map)).toList();

    // Retorna los productos obtenidos
    return pedidosEspera;
  }

  Future<List<PedidoRenglonEspera>> getPedidosRenglonesEsperaTemp(String numero) async {
    final db = await openDatabase();

    // Realiza una consulta a la tabla "pedidosEspera"
    final List<Map<String, dynamic>> result = await db.rawQuery(
      "SELECT * FROM pedidosRenglonesEsperaTemp WHERE numero = ? ORDER BY indice ASC",
      [numero],
    );

    // Convierte cada mapa en un objeto pedidosEspera
    final List<PedidoRenglonEspera> pedidosEspera =
        result.map((map) => PedidoRenglonEspera.fromMap(map)).toList();

    // Retorna los productos obtenidos
    return pedidosEspera;
  }

  Future<List<PedidoRenglonEspera>> getPedidosRenglonesEsperaAll() async {
    final db = await openDatabase();

    // Realiza una consulta a la tabla "pedidosEspera"
    final List<Map<String, dynamic>> result = await db.query('pedidosRenglonesEspera');

    // Convierte cada mapa en un objeto pedidosEspera
    final List<PedidoRenglonEspera> pedidosEspera =
        result.map((map) => PedidoRenglonEspera.fromMap(map)).toList();

    // Retorna los productos obtenidos
    return pedidosEspera;
  }

  Future<void> eliminarPedido(String numeroPedido) async {
    final db = await openDatabase();

    // Eliminar el pedido de la tabla "pedidosEspera"
    await db.delete(
      'pedidosEspera',
      where: 'numero = ?',
      whereArgs: [numeroPedido],
    );

    // Eliminar los renglones del pedido de la tabla "pedidosRenglonesEspera"
    await db.delete(
      'pedidosRenglonesEspera',
      where: 'numero = ?',
      whereArgs: [numeroPedido],
    );
  }

  Future<void> eliminarPedidoTemp(String numeroPedido) async {
    final db = await openDatabase();

    // Eliminar el pedido de la tabla "pedidosEspera"
    await db.delete(
      'pedidosEsperaTemp',
      where: 'numero = ?',
      whereArgs: [numeroPedido],
    );

    // Eliminar los renglones del pedido de la tabla "pedidosRenglonesEspera"
    await db.delete(
      'pedidosRenglonesEsperaTemp',
      where: 'numero = ?',
      whereArgs: [numeroPedido],
    );
  }

  Future<bool> checkInternetConnectivity() async {
    try {
      var response = await http.get(Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/online')).timeout(Duration(seconds: 5));
      
      if (response.statusCode == 200) {
        return true; // Hay conexión a Internet
      } else {
        return false; // No hay conexión a Internet
      }
    } catch (error) {
      return false; // Hubo un error en la solicitud (puede ser por falta de conexión)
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

  Future<bool> _requestLocationPermission() async {
    var status = await Permission.location.status;
    if (status.isDenied || status.isRestricted) {
      status = await Permission.location.request();
    }
    return status.isGranted;  
  }
  
  Future<Map<String, dynamic>> enviarPedido(String numeroPedido, String ubicacionActual) async {
    
    
    bool hayInternet = await checkInternetConnectivity();
    String numeroPedidoApi;

    List<PedidoRenglonEspera> pedidoRenglonEspera = await getPedidosRenglonesEspera(numeroPedido);
    PedidoEspera pedidoEspera = await getPedidosEspera(numeroPedido);
    int exitoRenglones = 0;
    List<Map<String, dynamic>> renglonesLista = [];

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


    if (hayInternet==true) {
      numeroPedidoApi = "AS-";

      //inicio pedido completo
          
      int indice = 1;

      for (PedidoRenglonEspera articulo in pedidoRenglonEspera) {
        final pedidoRenglon = {
          'numero': numeroPedidoApi,
          'almacen': articulo.almacen,
          'cantidad': articulo.cantidad,
          'precioMoneda': articulo.precioMoneda,
          'totalRenglon': articulo.totalRenglon,
          'indice': indice,
          'tarifa': articulo.tarifa,
          'codigoProducto': articulo.codigoProducto,
          'descuento': articulo.descuento,
        };

        renglonesLista.add(pedidoRenglon);
        indice++;        
      }

      final pedidocompleto = {
        'numero': numeroPedidoApi,
        'codigoCliente': pedidoEspera.codigoCliente,
        'totalNeto': pedidoEspera.totalNeto,
        'totalImpuesto': pedidoEspera.totalImpuesto,
        'totalPedido': pedidoEspera.totalPedido,
        'vendedor': pedidoEspera.vendedor,
        //'comentario': pedidoEspera.comentario,
        'comentario': '${pedidoEspera.comentario} / Días de Crédito: ${pedidoEspera.diasCredito}',
        'renglones': renglonesLista,
        'latitud': ubicacionActual=='SI' ? (position?.latitude ?? 0.0) : pedidoEspera.latitud,
        'longitud': ubicacionActual=='SI' ? (position?.longitude ?? 0.0) : pedidoEspera.longitud,
      };

      final response = await http.post(
        Uri.parse('https://nodejs-mysql-railway-t-production.up.railway.app/CrearPedido2'),
        headers: {'Content-Type': 'application/json'},
        body: json.encode(pedidocompleto),
      ).timeout(Duration(seconds: 60));

      renglonesLista.clear(); 
      // fin pedido completo
      
      final numeroPedidoEnviado;
      // Verifica si la respuesta no es nula antes de acceder a su cuerpo
      if (response != null) {
        final jsonResponse = json.decode(response.body);

        // Accede al valor nuevoContador de la respuesta JSON
        numeroPedidoEnviado = jsonResponse['nuevoContador'];

      } else {
        numeroPedidoEnviado = '';
      }
      
      //if (response.statusCode == 200 && exitoRenglones == 0) {
      if (response != null && response.statusCode == 200) {
        eliminarPedido(numeroPedido);
        return {'exito': true, 'mensaje': numeroPedidoEnviado};    
      } else {
        return {'exito': false, 'mensaje': ' '};
      }
      
    } else {
      return {'exito': false, 'mensaje': ' '};
    }
  }

  Future<void> refrescarInfo() async {
    bool? hasInternet = await checkInternetConnectivity();

    // Obtiene la fecha actual
    DateTime fechaActual = DateTime.now();

    // Resta un día a la fecha actual
    DateTime fechaMenosUnDia = fechaActual.subtract(Duration(days: 1));

    // Formatea la fecha en el formato deseado
    String fechaFormateada = DateFormat('yyyy-MM-dd HH:mm:ss').format(fechaMenosUnDia);

    // Muestra la fecha formateada
    print('Fecha actual menos un día: $fechaFormateada');


    try {
      if (hasInternet != null && hasInternet){
        await validarUsuarioActivo();
        await cargaVendedores(fechaFormateada);
        await cargaClientes(fechaFormateada);
        await cargaProductos(fechaFormateada);
      }
      if (hasInternet != null && hasInternet){
        await updateFechaSync();
      }
    } catch (error) {
    }

  }
}

double roundDouble(double value, int places){ 
  num mod = pow( 10, places); 
  return ((value * mod).round().toDouble() / mod); 
}