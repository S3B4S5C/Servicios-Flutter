class SolicitudTrabajoCreateRequest {
  final int direccionId;
  final int oficioId;
  final String descripcion;
  final DateTime fecha;
  final DateTime hora;
  final DateTime fechaLlegadaEstimada;
  final DateTime horaLlegadaEstimada;

  SolicitudTrabajoCreateRequest({
    required this.direccionId,
    required this.oficioId,
    required this.descripcion,
    required this.fecha,
    required this.hora,
    required this.fechaLlegadaEstimada,
    required this.horaLlegadaEstimada,
  });

  Map<String, dynamic> toJson() {
    String _fmtDate(DateTime d) =>
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}';

    String _fmtTime(DateTime d) =>
        '${d.hour.toString().padLeft(2, '0')}:'
        '${d.minute.toString().padLeft(2, '0')}:00';

    return {
      'direccion_id': direccionId,
      'oficio_id': oficioId,
      'descripcion': descripcion,
      'fecha': _fmtDate(fecha),
      'hora': _fmtTime(hora),
      'fecha_llegada_estimada': _fmtDate(fechaLlegadaEstimada),
      'hora_llegada_estimada': _fmtTime(horaLlegadaEstimada),
    };
  }
}
