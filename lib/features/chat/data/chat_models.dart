class Mensaje {
  final int id;
  final int solicitud;
  final int remitenteId;
  final String remitenteNombre;
  final String remitenteApellido;
  final int trabajadorId;
  final String texto;
  final String fecha; // YYYY-MM-DD
  final String hora;  // HH:MM:SS

  Mensaje({
    required this.id,
    required this.solicitud,
    required this.remitenteId,
    required this.remitenteNombre,
    required this.remitenteApellido,
    required this.trabajadorId,
    required this.texto,
    required this.fecha,
    required this.hora,
  });

  factory Mensaje.fromJson(Map<String, dynamic> json) => Mensaje(
        id: json['id'] as int,
        solicitud: json['solicitud'] as int,
        remitenteId: json['remitente_id'] as int,
        remitenteNombre: json['remitente_nombre'] as String,
        remitenteApellido: json['remitente_apellido'] as String,
        trabajadorId: json['trabajador_id'] as int,
        texto: json['texto'] as String,
        fecha: json['fecha'] as String,
        hora: json['hora'] as String,
      );

  static List<Mensaje> listFromResponse(dynamic data) {
    if (data is List) {
      return data.map((e) => Mensaje.fromJson(e as Map<String, dynamic>)).toList();
    }
    return const <Mensaje>[];
  }
}
