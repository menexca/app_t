class Cliente {
  String codigoCliente;
  String nombre;
  String nombreBusqueda;
  String razonSocial;
  String direccion;
  int diasVisita;
  String telefonos;
  double limiteCredito;
  double saldoMonedaTotal;
  double saldoMonedaVencido;
  DateTime ultimoPago;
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
  String tarifa;
  DateTime ultimoPedido;
  DateTime ultimaCompra;
  DateTime ultimaVisita;

  DateTime fechaSync;

  DateTime proximoVencerViewTFecha;
  DateTime proximoVencerViewGFecha;
  DateTime proximoVencerViewTyGFecha;
  double descuentoPromedio;
  double ultimoDescuento;
  int diasCreditoPromedio;
  int ultimoDiasCredito;
  int diasPagoTyGPromedio;
  int ultimoDiasPagoTyG;
  double pagoBolivares;
  double pagoDolares;
  double ventaToresca;
  double ventaGrupo;
  int mesesConsulta;
  int periodoVenta;
  int ultimaVenta;
  DateTime ultimaVentaFecha;
  int frecuenciaVenta;
  
  Cliente({
    required this.codigoCliente,
    required this.nombre,
    required this.nombreBusqueda,
    required this.razonSocial,
    required this.direccion,
    required this.diasVisita,
    required this.telefonos,
    required this.limiteCredito,
    required this.saldoMonedaTotal,
    required this.saldoMonedaVencido,
    required this.ultimoPago,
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
    required this.tarifa,
    required this.ultimoPedido,
    required this.ultimaCompra,
    required this.ultimaVisita,
    required this.fechaSync,

    required this.proximoVencerViewTFecha,
    required this.proximoVencerViewGFecha,
    required this.proximoVencerViewTyGFecha,
    required this.descuentoPromedio,
    required this.ultimoDescuento,
    required this.diasCreditoPromedio,
    required this.ultimoDiasCredito,
    required this.diasPagoTyGPromedio,
    required this.ultimoDiasPagoTyG,
    required this.pagoBolivares,
    required this.pagoDolares,
    required this.ventaToresca,
    required this.ventaGrupo,
    required this.mesesConsulta,
    required this.periodoVenta,
    required this.ultimaVenta,
    required this.ultimaVentaFecha,
    required this.frecuenciaVenta,

  });

  Map<String, dynamic> toMap() {
    return {
      'codigoCliente': codigoCliente,
      'nombre': nombre,
      'nombreBusqueda': nombreBusqueda,
      'razonSocial': razonSocial,
      'direccion': direccion,
      'diasVisita': diasVisita,
      'telefonos': telefonos,
      'limiteCredito': limiteCredito,
      'saldoMonedaTotal': saldoMonedaTotal,
      'saldoMonedaVencido': saldoMonedaVencido,
      'ultimoPago': ultimoPago.toIso8601String(),
      'proximoVencer': proximoVencer,
      
      'promedioDiasPagoT': promedioDiasPagoT,
      'promedioDiasPagoG': promedioDiasPagoG,
      'promedioDiasPagoTyG': promedioDiasPagoTyG,
      'proximoVencerT': proximoVencerT,
      'proximoVencerG': proximoVencerG,
      'proximoVencerTyG': proximoVencerTyG,
      'saldoMonedaTotalT': saldoMonedaTotalT,
      'saldoMonedaTotalG': saldoMonedaTotalG,
      'saldoMonedaTotalTyG': saldoMonedaTotalTyG,
      'saldoMonedaVencidoT': saldoMonedaVencidoT,
      'saldoMonedaVencidoG': saldoMonedaVencidoG,
      'saldoMonedaVencidoTyG': saldoMonedaVencidoTyG,

      'estatus': estatus,
      'tarifa': tarifa,
      'ultimoPedido': ultimoPedido.toIso8601String(),
      'ultimaCompra': ultimaCompra.toIso8601String(),
      'ultimaVisita': ultimaVisita.toIso8601String(),

      'fechaSync': fechaSync.toIso8601String(),

      'proximoVencerViewTFecha': proximoVencerViewTFecha.toIso8601String(),
      'proximoVencerViewGFecha': proximoVencerViewGFecha.toIso8601String(),
      'proximoVencerViewTyGFecha': proximoVencerViewTyGFecha.toIso8601String(),
      'descuentoPromedio': descuentoPromedio,
      'ultimoDescuento': ultimoDescuento,
      'diasCreditoPromedio': diasCreditoPromedio,
      'ultimoDiasCredito': ultimoDiasCredito,
      'diasPagoTyGPromedio': diasPagoTyGPromedio,
      'ultimoDiasPagoTyG': ultimoDiasPagoTyG,
      'pagoBolivares': pagoBolivares,
      'pagoDolares': pagoDolares,
      'ventaToresca': ventaToresca,
      'ventaGrupo': ventaGrupo,
      'mesesConsulta': mesesConsulta,
      'periodoVenta': periodoVenta,
      'ultimaVenta': ultimaVenta,
      'ultimaVentaFecha': ultimaVentaFecha.toIso8601String(),
      'frecuenciaVenta': frecuenciaVenta,

    };
  }

  factory Cliente.fromMap(Map<String, dynamic> map) {
    return Cliente(
      codigoCliente: map['codigoCliente'],
      nombre: map['nombre'],
      nombreBusqueda: map['nombreBusqueda'],
      razonSocial: map['razonSocial'],
      direccion: map['direccion'],
      diasVisita: map['diasVisita'],
      telefonos: map['telefonos'],
      limiteCredito: map['limiteCredito'],
      saldoMonedaTotal: map['saldoMonedaTotal'],
      saldoMonedaVencido: map['saldoMonedaVencido'],
      ultimoPago: DateTime.parse(map['ultimoPago']),
      proximoVencer: map['proximoVencer'],
      
      promedioDiasPagoT: map['promedioDiasPagoT'],
      promedioDiasPagoG: map['promedioDiasPagoG'],
      promedioDiasPagoTyG: map['promedioDiasPagoTyG'],
      proximoVencerT: map['proximoVencerT'],
      proximoVencerG: map['proximoVencerG'],
      proximoVencerTyG: map['proximoVencerTyG'],
      saldoMonedaTotalT: map['saldoMonedaTotalT'],
      saldoMonedaTotalG: map['saldoMonedaTotalG'],
      saldoMonedaTotalTyG: map['saldoMonedaTotalTyG'],
      saldoMonedaVencidoT: map['saldoMonedaVencidoT'],
      saldoMonedaVencidoG: map['saldoMonedaVencidoG'],
      saldoMonedaVencidoTyG: map['saldoMonedaVencidoTyG'],

      estatus: map['estatus'],
      tarifa: map['tarifa'],
      ultimoPedido: DateTime.parse(map['ultimoPedido']),
      ultimaCompra: DateTime.parse(map['ultimaCompra']),
      ultimaVisita: DateTime.parse(map['ultimaVisita']),

      fechaSync: DateTime.parse(map['fechaSync']), 

      proximoVencerViewTFecha: DateTime.parse(map['proximoVencerViewTFecha']),
      proximoVencerViewGFecha: DateTime.parse(map['proximoVencerViewGFecha']),
      proximoVencerViewTyGFecha: DateTime.parse(map['proximoVencerViewTyGFecha']),
      descuentoPromedio: map['descuentoPromedio'],
      ultimoDescuento: map['ultimoDescuento'],
      diasCreditoPromedio: map['diasCreditoPromedio'],
      ultimoDiasCredito: map['ultimoDiasCredito'],
      diasPagoTyGPromedio: map['diasPagoTyGPromedio'],
      ultimoDiasPagoTyG: map['ultimoDiasPagoTyG'],
      pagoBolivares: map['pagoBolivares'],
      pagoDolares: map['pagoDolares'],
      ventaToresca: map['ventaToresca'],
      ventaGrupo: map['ventaGrupo'],
      mesesConsulta: map['mesesConsulta'],
      periodoVenta: map['periodoVenta'],
      ultimaVenta: map['ultimaVenta'],
      ultimaVentaFecha: DateTime.parse(map['ultimaVentaFecha']),
      frecuenciaVenta: map['frecuenciaVenta'],
    );
  }
}
