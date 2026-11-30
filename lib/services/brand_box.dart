import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:pharma/model/brand_model.dart';
import 'package:pharma/model/colors.dart';
import 'package:pharma/screens/list_marcas.dart';
import 'package:pharma/services/fetch_product.dart';

class BrandBox extends StatefulWidget {
  const BrandBox({super.key});

  @override
  State<BrandBox> createState() => _BrandBoxState();
}

class _BrandBoxState extends State<BrandBox> {
  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 100.0,
      child: FutureBuilder<List<BrandBanner>?>(
        future: fetchShowBrand(),
        builder: (context, featured) {
          if (featured.hasData) {
            if (featured.data!.isEmpty) {
              return const Center(child: Text("0 Marcas disponibles"));
            }
            return Container(
              width: double.infinity,
              color: Theme.of(context).brightness == Brightness.dark ? AppColors.blueBlak : Colors.white,
              child: CarouselSlider.builder(
                itemCount: featured.data!.length,
                options: CarouselOptions(
                  height: 100,
                  viewportFraction: 0.25,
                  autoPlay: true,
                  autoPlayInterval: const Duration(seconds: 2),
                  enlargeCenterPage: false,
                ),
                itemBuilder: (context, i, realIdx) {
                  final marca = featured.data![i];

                  return InkWell(
                    onTap: () {
                      final int brandIdToFilter = marca.brandId ?? marca.id;
                      Navigator.push(context, MaterialPageRoute(builder: (context) => ListMarcas(brandIdToFilter, marca.nombre)));
                    },
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          marca.imagen,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return const Center(child: Icon(Icons.broken_image_outlined));
                          },
                        ),
                      ),
                    ),
                  );
                },
              ),
            );
          } else if (featured.hasError) {
            return Center(child: Text(featured.error.toString()));
          } else {
            return const Center(child: CircularProgressIndicator());
          }
        },
      ),
    );
  }
}
