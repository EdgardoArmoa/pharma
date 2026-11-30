import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:pharma/model/colors.dart';
import 'package:pharma/provider/auth_provider.dart';
import 'package:pharma/services/actualizar_usuario.dart';
import 'package:pharma/services/obtener_usuario.dart';
import 'package:provider/provider.dart';
import 'package:shimmer/shimmer.dart';

import '../services/perfil_service.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  ProfileScreenState createState() => ProfileScreenState();
}

class ProfileScreenState extends State<ProfileScreen> {
  String? _nombreUsuarioPerfil;
  String? _apellidoPerfil;
  String? _emailPerfil;
  String? _telefonoPerfil;
  String? _direccionPerfil;
  String? _ciudadPerfil;
  String? _barrioPerfil;
  String? _imagenPerfilUrl;
  String? _razonPerfil;
  String? _rucPerfil;

  @override
  void initState() {
    super.initState();
    // Cargar datos iniciales del perfil
    _cargarDatosPerfil();
  }

  Future<void> _cargarDatosPerfil() async {
    final datosPerfil = await obtenerUsuarioDesdeMySQL();
    // Rellenar los controladores con los datos obtenidos
    setState(() {
      _nombreUsuarioPerfil = datosPerfil?.name;
      _imagenPerfilUrl = datosPerfil?.photo;
      _apellidoPerfil = datosPerfil?.lastName;
      _emailPerfil = datosPerfil?.email;
      _direccionPerfil = datosPerfil?.address;
      _telefonoPerfil = datosPerfil?.phone;
      _ciudadPerfil = datosPerfil?.city;
      _barrioPerfil = datosPerfil?.barrio;
      _razonPerfil = datosPerfil?.razonsocial;
      _rucPerfil = datosPerfil?.ruc;
    });
  }

  Future<void> seleccionarYSubirImagen(BuildContext context) async {
    final ImagePicker picker = ImagePicker();
    final XFile? imagenSeleccionada = await picker.pickImage(source: ImageSource.gallery);

    if (imagenSeleccionada != null) {
      final usuarioEmail = Provider.of<AuthProvider>(context, listen: false).email;
      // print("Usuario email en seleccionarYSubirImagen: $usuarioEmail");

      if (usuarioEmail != null) {
        try {
          bool actualizado = await PerfilService().cargarImagenPerfil(usuarioEmail, imagenSeleccionada);

          if (actualizado) {
            await _cargarDatosPerfil(); // Recargar datos del perfil

            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Imagen de perfil actualizada exitosamente'), duration: Duration(seconds: 2)));
          } else {
            ScaffoldMessenger.of(
              context,
            ).showSnackBar(const SnackBar(content: Text('Error al actualizar la imagen.'), duration: Duration(seconds: 2)));
          }
        } catch (e) {
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al actualizar la imagen: $e')));
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Usuario no disponible. Inicia sesión nuevamente.')));
      }
    } else {
      // print('No se seleccionó ninguna imagen.');
    }
  }

  Future<void> _editarCampoPerfil({
    required String titulo,
    required String campoClave,
    required String valorActual,
    TextInputType keyboardType = TextInputType.text,
  }) async {
    final controller = TextEditingController(text: valorActual);

    final String? nuevoValor = await showDialog<String>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text("Editar $titulo"),
          content: TextField(
            controller: controller,
            keyboardType: keyboardType,
            autofocus: true,
            decoration: InputDecoration(hintText: "Ingresá $titulo", border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(dialogContext).pop(null), child: const Text("Cancelar")),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: AppColors.blueDark),
              onPressed: () => Navigator.of(dialogContext).pop(controller.text.trim()),
              child: const Text("Guardar", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    // Liberamos el controller después de que el frame actual termine de cerrar el diálogo
    WidgetsBinding.instance.addPostFrameCallback((_) {
      controller.dispose();
    });

    if (nuevoValor == null || nuevoValor.isEmpty || nuevoValor == valorActual) {
      return;
    }

    // Obtenemos el usuario completo para no pisar campos que no se editaron
    final datosActuales = await obtenerUsuarioDesdeMySQL();
    if (datosActuales == null) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text("No se pudieron obtener los datos actuales"), backgroundColor: Colors.red));
      }
      return;
    }

    final bool success = await actualizarUsuarioEnMySQL(
      campoClave == 'name' ? nuevoValor : datosActuales.name,
      campoClave == 'lastName' ? nuevoValor : datosActuales.lastName,
      campoClave == 'email' ? nuevoValor : datosActuales.email,
      campoClave == 'address' ? nuevoValor : datosActuales.address,
      campoClave == 'city' ? nuevoValor : datosActuales.city,
      campoClave == 'barrio' ? nuevoValor : datosActuales.barrio,
      campoClave == 'phone' ? nuevoValor : datosActuales.phone,
      campoClave == 'razonsocial' ? nuevoValor : datosActuales.razonsocial,
      campoClave == 'ruc' ? nuevoValor : datosActuales.ruc,
      campoClave == 'dateBirth' ? nuevoValor : datosActuales.dateBirth,
    );

    if (!mounted) return;

    if (success) {
      await _cargarDatosPerfil();
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text("$titulo actualizado correctamente"), duration: const Duration(seconds: 2)));
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Error al actualizar el dato"), duration: Duration(seconds: 2), backgroundColor: Colors.red),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    var subTitle = const TextStyle(fontSize: 14, fontWeight: FontWeight.w600);
    return SafeArea(
      top: false,
      left: false,
      right: false,
      bottom: true,
      child: Scaffold(
        backgroundColor: AppColors.blueLight,
        appBar: AppBar(title: const Text("Mi perfil")),
        body: Container(
          decoration: const BoxDecoration(
            borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20)),
            color: Color.fromARGB(255, 255, 255, 255),
          ),
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 20),
              child: Form(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SizedBox(
                          width: 132,
                          height: 132,
                          child: Stack(
                            clipBehavior: Clip.none,
                            children: [
                              Center(
                                child: Container(
                                  decoration: BoxDecoration(
                                    borderRadius: BorderRadius.circular(70),
                                    border: Border.all(color: const Color.fromARGB(255, 245, 216, 41), width: 2),
                                  ),
                                  child: Padding(
                                    padding: const EdgeInsets.all(3),
                                    child: CircleAvatar(
                                      radius: 60,
                                      backgroundImage: _imagenPerfilUrl != null ? NetworkImage(_imagenPerfilUrl!) : null,
                                      child:
                                          _imagenPerfilUrl == null
                                              ? Shimmer.fromColors(
                                                baseColor: Colors.grey[300]!,
                                                highlightColor: Colors.grey[100]!,
                                                child: CircleAvatar(radius: 60, backgroundColor: Colors.grey[300]),
                                              )
                                              : null,
                                    ),
                                  ),
                                ),
                              ),
                              Positioned(
                                top: 2,
                                right: 2,
                                child: Material(
                                  color: AppColors.blueDark,
                                  shape: CircleBorder(side: const BorderSide(color: Colors.white, width: 2)),
                                  elevation: 3,
                                  child: InkWell(
                                    customBorder: const CircleBorder(),
                                    onTap: () => seleccionarYSubirImagen(context),
                                    child: const SizedBox(
                                      width: 38,
                                      height: 38,
                                      child: Icon(Icons.camera_alt_rounded, color: Colors.white, size: 19),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const Padding(
                      padding: EdgeInsets.fromLTRB(10, 20, 0, 0),
                      child: Text("Datos Personales", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                    ),
                    const SizedBox(height: 10),
                    _nombreUsuarioPerfil != null
                        ? cardPerfil(subTitle, "Nombre del usuario", _nombreUsuarioPerfil, Icons.lock)
                        : const ShimmerWidget(),
                    const SizedBox(height: 10),

                    // NOMBRE Y APELLIDO
                    _nombreUsuarioPerfil != null
                        ? Card(
                          elevation: 0,
                          child: ListTile(
                            leading: const Icon(Icons.person),
                            title: const Text("Apellido", style: TextStyle(fontSize: 12)),
                            subtitle: Text(_apellidoPerfil.toString(), style: subTitle),
                          ),
                        )
                        : const ShimmerWidget(),
                    const SizedBox(height: 10),

                    // EMAIL
                    _nombreUsuarioPerfil != null ? cardPerfil(subTitle, "Correo", _emailPerfil, Icons.email) : const ShimmerWidget(),

                    const SizedBox(height: 10),

                    // TELEFONO
                    _nombreUsuarioPerfil != null
                        ? cardPerfil(
                          subTitle,
                          "Numero de celular",
                          _telefonoPerfil,
                          Icons.phone_android,
                          onEdit:
                              () => _editarCampoPerfil(
                                titulo: "Número de celular",
                                campoClave: "phone",
                                valorActual: _telefonoPerfil ?? '',
                                keyboardType: TextInputType.phone,
                              ),
                        )
                        : const ShimmerWidget(),
                    const SizedBox(height: 10),

                    // DIRECCION
                    _nombreUsuarioPerfil != null
                        ? cardPerfil(
                          subTitle,
                          "Dirección",
                          _direccionPerfil,
                          Icons.place,
                          onEdit:
                              () => _editarCampoPerfil(
                                titulo: "Dirección",
                                campoClave: "address",
                                valorActual: _direccionPerfil ?? '',
                                keyboardType: TextInputType.streetAddress,
                              ),
                        )
                        : const ShimmerWidget(),
                    const SizedBox(height: 10),
                    // CIUDAD
                    _nombreUsuarioPerfil != null
                        ? cardPerfil(
                          subTitle,
                          "Ciudad",
                          _ciudadPerfil,
                          Icons.location_city,
                          onEdit:
                              () => _editarCampoPerfil(
                                titulo: "Ciudad",
                                campoClave: "city",
                                valorActual: _ciudadPerfil ?? '',
                                keyboardType: TextInputType.text,
                              ),
                        )
                        : const ShimmerWidget(),
                    const SizedBox(height: 10),
                    // BARRIO
                    _nombreUsuarioPerfil != null
                        ? cardPerfil(
                          subTitle,
                          "Barrio",
                          _barrioPerfil,
                          Icons.map,
                          onEdit:
                              () => _editarCampoPerfil(
                                titulo: "Barrio",
                                campoClave: "barrio",
                                valorActual: _barrioPerfil ?? '',
                                keyboardType: TextInputType.text,
                              ),
                        )
                        : const ShimmerWidget(),
                    const SizedBox(height: 30),
                    // DATOS DE FACTURACION
                    const Padding(
                      padding: EdgeInsets.fromLTRB(10, 20, 0, 0),
                      child: Text("Datos de facturación", style: TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
                    ),
                    // NOMBRE O RAZÓN SOCIAL
                    _nombreUsuarioPerfil != null
                        ? cardPerfil(
                          subTitle,
                          "Nombre o Razón Social",
                          _razonPerfil,
                          Icons.info,
                          onEdit:
                              () => _editarCampoPerfil(
                                titulo: "Nombre o Razón Social",
                                campoClave: "razonsocial",
                                valorActual: _razonPerfil ?? '',
                                keyboardType: TextInputType.text,
                              ),
                        )
                        : const ShimmerWidget(),
                    const SizedBox(height: 10),

                    // C.I. / R.U.C.
                    _nombreUsuarioPerfil != null
                        ? cardPerfil(
                          subTitle,
                          "C.I. / R.U.C.",
                          _rucPerfil,
                          Icons.info_outline,
                          onEdit:
                              () => _editarCampoPerfil(
                                titulo: "C.I. / R.U.C.",
                                campoClave: "ruc",
                                valorActual: _rucPerfil ?? '',
                                keyboardType: TextInputType.text,
                              ),
                        )
                        : const ShimmerWidget(),
                    const SizedBox(height: 10),
                    // BOTON  ACTUALAR DATOS DE PERFIL
                    // Row(
                    //   children: [
                    //     Expanded(
                    //       child: ElevatedButton(
                    //         style: ElevatedButton.styleFrom(backgroundColor: AppColors.grayLight),
                    //         onPressed: () {
                    //           Navigator.push(context, MaterialPageRoute(builder: (context) => const ProfileUpdateScreen()));
                    //         },
                    //         child: const Padding(
                    //           padding: EdgeInsets.all(16),
                    //           child: Text('Actualizar datos', style: TextStyle(color: Colors.white)),
                    //         ),
                    //       ),
                    //     ),
                    //   ],
                    // ),
                    // const SizedBox(height: 10),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Card cardPerfil(TextStyle subTitle, String titulo, String? nombre, IconData icono, {VoidCallback? onEdit}) {
    return Card(
      elevation: 0,
      child: ListTile(
        leading: Icon(icono),
        title: Text(titulo, style: const TextStyle(fontSize: 12)),
        subtitle: Text(nombre ?? '', style: subTitle),
        trailing: onEdit != null ? IconButton(icon: const Icon(Icons.edit), onPressed: onEdit) : null,
      ),
    );
  }
}

class ShimmerWidget extends StatelessWidget {
  const ShimmerWidget({super.key});

  @override
  Widget build(BuildContext context) {
    return Shimmer.fromColors(
      baseColor: Colors.grey[300]!,
      highlightColor: Colors.grey[100]!,
      child: Card(
        elevation: 0,
        child: ListTile(
          leading: Container(width: 24, height: 24, color: Colors.grey[300]),
          title: Container(width: 100, height: 12, color: Colors.grey[300]),
          subtitle: Container(width: 150, height: 12, color: Colors.grey[300]),
        ),
      ),
    );
  }
}
