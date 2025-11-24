class Oficio {
  final int id;
  final String nombre;

  Oficio({required this.id, required this.nombre});

  factory Oficio.fromJson(Map<String, dynamic> json) {
    return Oficio(
      id: json['id'] as int,
      nombre: json['nombre'] ?? '',
    );
  }
}
