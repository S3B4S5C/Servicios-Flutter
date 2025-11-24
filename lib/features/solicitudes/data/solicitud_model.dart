import 'package:servicios_ya/features/direcciones/data/direccion_model.dart';
import 'package:servicios_ya/features/solicitudes/data/oficio_model.dart';



class SolicitudTrabajo {
  final int id;
  final int cliente;
  final Direccion direccion;
  final Oficio oficio;
  final String descripcion;
  final String estado;
  final String fecha;
  final String hora;
  final String fechaLlegadaEstimada;
  final String horaLlegadaEstimada;

  SolicitudTrabajo({
    required this.id,
    required this.cliente,
    required this.direccion,
    required this.oficio,
    required this.descripcion,
    required this.estado,
    required this.fecha,
    required this.hora,
    required this.fechaLlegadaEstimada,
    required this.horaLlegadaEstimada,
  });

  factory SolicitudTrabajo.fromJson(Map<String, dynamic> json) {
    return SolicitudTrabajo(
      id: json['id'] as int,
      cliente: json['cliente'] as int,
      direccion: Direccion.fromJson(json['direccion'] ?? {}),
      oficio: Oficio.fromJson(json['oficio'] ?? {}),
      descripcion: json['descripcion'] ?? '',
      estado: json['estado'] ?? '',
      fecha: json['fecha'] ?? '',
      hora: json['hora'] ?? '',
      fechaLlegadaEstimada: json['fecha_llegada_estimada'] ?? '',
      horaLlegadaEstimada: json['hora_llegada_estimada'] ?? '',
    );
  }
}
