class Planificacion {
  String numero;
  String fecha;
  String vendedor;
  String nombreVendedor;
  String comentario;
  String estado; 
  int cantidadClientes;
  int ventas;
  int cobranzas;
  int atendidos;
  int totales;
  int porcentajeEfectividad;
  int indicadorEfectividad;
  bool visibilidadBoton;

  Planificacion({
    required this.numero,
    required this.fecha,
    required this.vendedor,
    required this.nombreVendedor,
    required this.comentario,
    required this.estado, 
    required this.cantidadClientes,
    required this.ventas,
    required this.cobranzas,
    required this.atendidos,
    required this.totales,
    required this.porcentajeEfectividad,
    required this.indicadorEfectividad,
  }) : visibilidadBoton = false;
  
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
