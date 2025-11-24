class HistorialTrabajo {
  final int id;
  final int solicitudId;
  final String oficio;
  final String clienteEmail;
  final String estado;
  final int? calificacion;
  final String comentario;
  final String fechaLlegada;
  final String horaLlegada;
  final String createdAt;
  final String updatedAt;

  HistorialTrabajo({
    required this.id,
    required this.solicitudId,
    required this.oficio,
    required this.clienteEmail,
    required this.estado,
    required this.calificacion,
    required this.comentario,
    required this.fechaLlegada,
    required this.horaLlegada,
    required this.createdAt,
    required this.updatedAt,
  });

  factory HistorialTrabajo.fromJson(Map<String, dynamic> json) {
    return HistorialTrabajo(
      id: json['id'] as int,
      solicitudId: json['solicitud_id'] as int,
      oficio: json['oficio'] as String,
      clienteEmail: json['cliente_email'] as String,
      estado: json['estado'] as String,
      calificacion: json['calificacion'] == null
          ? null
          : (json['calificacion'] as num).toInt(),
      comentario: (json['comentario'] ?? '') as String,
      fechaLlegada: json['fecha_llegada'] as String,
      horaLlegada: json['hora_llegada'] as String,
      createdAt: json['created_at'] as String,
      updatedAt: json['updated_at'] as String,
    );
  }
}
