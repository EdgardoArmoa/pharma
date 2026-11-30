class BrandBanner {
  final int id;
  final String nombre;
  final String imagen;
  final int? brandId;

  BrandBanner({required this.id, required this.nombre, required this.imagen, this.brandId});

  factory BrandBanner.fromJson(Map<String, dynamic> json) {
    return BrandBanner(
      id: int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      nombre: json['nombre']?.toString() ?? '',
      imagen: json['imagen']?.toString() ?? '',
      brandId: json['brand_id'] != null ? int.tryParse(json['brand_id'].toString()) : null,
    );
  }
}
