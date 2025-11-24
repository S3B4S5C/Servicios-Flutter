class Direccion {
  final int id;
  final String titulo;
  final String latitud;
  final String longitud;
  final String direccionFormateada;
  final String referencia;
  final bool esPrincipal;

  Direccion({
    required this.id,
    required this.titulo,
    required this.latitud,
    required this.longitud,
    required this.direccionFormateada,
    required this.referencia,
    required this.esPrincipal,
  });

  factory Direccion.fromJson(Map<String, dynamic> json) {
    return Direccion(
      id: json['id'] as int,
      titulo: json['titulo'] ?? '',
      latitud: json['latitud'] ?? '',
      longitud: json['longitud'] ?? '',
      direccionFormateada: json['direccion_formateada'] ?? '',
      referencia: json['referencia'] ?? '',
      esPrincipal: json['es_principal'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'titulo': titulo,
      'latitud': latitud,
      'longitud': longitud,
      'direccion_formateada': direccionFormateada,
      'referencia': referencia,
      'es_principal': esPrincipal,
    };
  }

  Direccion copyWith({
    int? id,
    String? titulo,
    String? latitud,
    String? longitud,
    String? direccionFormateada,
    String? referencia,
    bool? esPrincipal,
  }) {
    return Direccion(
      id: id ?? this.id,
      titulo: titulo ?? this.titulo,
      latitud: latitud ?? this.latitud,
      longitud: longitud ?? this.longitud,
      direccionFormateada:
          direccionFormateada ?? this.direccionFormateada,
      referencia: referencia ?? this.referencia,
      esPrincipal: esPrincipal ?? this.esPrincipal,
    );
  }
}
