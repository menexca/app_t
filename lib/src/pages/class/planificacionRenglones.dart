import 'package:flutter/material.dart';

class PlanificacionRenglon {
  String numero;
  String codigoCliente;
  String nombreCliente;
  String direccion;
  String telefonos;
  double saldo; 
  double vencido;
  int proximoVencer;

  int promedioDiasPagoT;
  int promedioDiasPagoG;
  int promedioDiasPagoTyG;
  int proximoVencerT;
  int proximoVencerG;
  int proximoVencerTyG;
  double saldoMonedaTotalT;
  double saldoMonedaTotalG;
  double saldoMonedaTotalTyG;
  double saldoMonedaVencidoT;
  double saldoMonedaVencidoG;
  double saldoMonedaVencidoTyG;

  String estatus;
  String ultimoPago;
  String ultimoPedido;
  String ultimaCompra;
  String ultimaVisita;
  String comentario;
  int indice;
  int venta;
  int cobranza;
  String tieneUbicacion;
  bool visibilidadBoton;
  TextEditingController comentarioCausaController = TextEditingController();

  PlanificacionRenglon({
    required this.numero,
    required this.codigoCliente,
    required this.nombreCliente,
    required this.direccion,
    required this.telefonos,
    required this.saldo, 
    required this.vencido, 
    required this.proximoVencer,
    required this.promedioDiasPagoT,
    required this.promedioDiasPagoG,
    required this.promedioDiasPagoTyG,
    required this.proximoVencerT,
    required this.proximoVencerG,
    required this.proximoVencerTyG,
    required this.saldoMonedaTotalT,
    required this.saldoMonedaTotalG,
    required this.saldoMonedaTotalTyG,
    required this.saldoMonedaVencidoT,
    required this.saldoMonedaVencidoG,
    required this.saldoMonedaVencidoTyG,
    required this.estatus,
    required this.ultimoPago,
    required this.ultimoPedido,
    required this.ultimaCompra,
    required this.ultimaVisita,
    required this.comentario,
    required this.indice,
    required this.venta,
    required this.cobranza,
    required this.tieneUbicacion,
  }) : visibilidadBoton = false {
    comentarioCausaController.clear();
  }
  
  /*
  Map<String, dynamic> toMap() {
    return {
      'numero': numero,
      'fecha': fecha,
      'vendedor': vendedor,
      'nombreVendedor': nombreVendedor,
      'comentario': comentario,
      'estado': estado, 
      'cantidadClientes': cantidadClientes,
      'ventas': ventas,
      'cobranzas': cobranzas,
      'atendidos': atendidos,
    };
  }

  factory Planificacion.fromMap(Map<String, dynamic> map) {
    return Planificacion(
      numero: map['numero'],
      fecha: DateTime.parse(map['fecha']),
      vendedor: map['vendedor'],
      nombreVendedor: map['nombreVendedor'],
      comentario: map['comentario'],
      estado: map['estado'], 
      cantidadClientes: map['cantidadClientes'],
      ventas: map['ventas'],
      cobranzas: map['cobranzas'],
      atendidos: map['atendidos'],
    );
  }
  */
}
