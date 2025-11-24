class InvitacionTrabajo {
  final int id;
  final int solicitud;
  final int trabajadorOficio;
  final int orden;
  final String estado;
  final String fechaOferta;
  final String horaOferta;
  final String? fechaRespuesta;
  final String? horaRespuesta;
  final String? motivoRechazo;

  InvitacionTrabajo({
    required this.id,
    required this.solicitud,
    required this.trabajadorOficio,
    required this.orden,
    required this.estado,
    required this.fechaOferta,
    required this.horaOferta,
    this.fechaRespuesta,
    this.horaRespuesta,
    this.motivoRechazo,
  });

  factory InvitacionTrabajo.fromJson(Map<String, dynamic> json) {
    return InvitacionTrabajo(
      id: json['id'] as int,
      solicitud: json['solicitud'] as int,
      trabajadorOficio: json['trabajador_oficio'] as int,
      orden: json['orden'] as int,
      estado: json['estado'] ?? '',
      fechaOferta: json['fecha_oferta'] ?? '',
      horaOferta: json['hora_oferta'] ?? '',
      fechaRespuesta: json['fecha_respuesta'],
      horaRespuesta: json['hora_respuesta'],
      motivoRechazo: json['motivo_rechazo'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'solicitud': solicitud,
      'trabajador_oficio': trabajadorOficio,
      'orden': orden,
      'estado': estado,
      'fecha_oferta': fechaOferta,
      'hora_oferta': horaOferta,
      'fecha_respuesta': fechaRespuesta,
      'hora_respuesta': horaRespuesta,
      'motivo_rechazo': motivoRechazo,
    };
  }
}

class InvitacionRechazoRequest {
  final String motivo;

  InvitacionRechazoRequest({required this.motivo});

  Map<String, dynamic> toJson() => {'motivo': motivo};
}
