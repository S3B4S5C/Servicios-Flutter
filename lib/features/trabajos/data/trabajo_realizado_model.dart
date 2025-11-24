import 'package:servicios_ya/features/solicitudes/data/solicitud_model.dart';

class TrabajoRealizado {
  final int id;
  final SolicitudTrabajo solicitud;
  final int? calificacion;
  final String? comentario;
  final String estado;
  final String fechaLlegada;
  final String horaLlegada;

  TrabajoRealizado({
    required this.id,
    required this.solicitud,
    required this.estado,
    required this.fechaLlegada,
    required this.horaLlegada,
    this.calificacion,
    this.comentario,
  });

  factory TrabajoRealizado.fromJson(Map<String, dynamic> json) {
    return TrabajoRealizado(
      id: json['id'] as int,
      solicitud:
          SolicitudTrabajo.fromJson(json['solicitud'] as Map<String, dynamic>),
      estado: json['estado'] as String,
      fechaLlegada: json['fecha_llegada'] as String,
      horaLlegada: json['hora_llegada'] as String,
      calificacion: json['calificacion'],
      comentario: json['comentario'],
    );
  }
}
