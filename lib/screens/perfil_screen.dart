import 'dart:io';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:path_provider/path_provider.dart';
import '../shared/infraestructure/service/services.dart';
import '../shared/widget/widget.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({
    super.key
  });

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {

  String _nombreEntrenador = 'Fas';
  String? _fotoPath;
  late Future<List<Map<String, dynamic>>> _favoritosFuture;

  @override
  void initState() {
    super.initState();
    _cargarPerfil();
    _favoritosFuture = _cargarFavoritos();
  }
  
  Future<List<Map<String, dynamic>>> _cargarFavoritos() async {
    final nombres = await FavoritosService.obtenerNombres();

    return Future.wait(
      nombres.map(obtenerPokemonPorNombre),
    );
  }
  
  Future<void> _cargarPerfil() async{
    final prefs = await SharedPreferences.getInstance();
    final nombre = prefs.getString('perfil_nombre') ?? 'Fas';
    final fotoGuardada = prefs.getString('perfil_foto');

    final fotoExiste = fotoGuardada != null && await File(fotoGuardada).exists();

    if (fotoGuardada != null && !fotoExiste) {
      await prefs.remove('perfil_foto');
    } 

    if ( !mounted) return;
    setState(() {
      _nombreEntrenador = nombre;
      _fotoPath = fotoExiste ? fotoGuardada : null;
    });
  }

  Future <void> _editarNombre() async{
    final controller = TextEditingController(text: _nombreEntrenador);
    final nuevoNombre = await showDialog<String>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Editar nombre'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLength: 20,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(
            hintText: 'Ingrese su nombre'
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancelar')
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(dialogContext, controller.text.trim());
            },
            child: const Text('Guardar')
          )
        ],
      )
    );

    controller.dispose();

    if (nuevoNombre == null || nuevoNombre.isEmpty) return;
  
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('perfil_nombre', nuevoNombre);
    if (!mounted) return;
    setState(() {
      _nombreEntrenador = nuevoNombre;
    });
  }


  Future<void> _elegirFoto() async{
    final imagen = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: 1000,
      maxHeight: 1000,
      imageQuality: 80,
    );

    if (imagen == null) return;

    final directorio = await getApplicationDocumentsDirectory();
    final extension = imagen.name.contains('.')
        ? imagen.name.substring(imagen.name.lastIndexOf('.'))
        : '.jpg';

    final destino = '${directorio.path}${Platform.pathSeparator}foto_perfil$extension';

    await File(imagen.path).copy(destino);

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('perfil_foto', destino);

    if (!mounted) return;

    setState(() {
      _fotoPath = destino;
    });
  }

  Widget _seccionLogros(int cantidadFavoritos) {
    const logros = 
      <({String titulo, String descripcion, int meta, IconData icono})>[
        (
          titulo: 'Primer favorito',
          descripcion: 'Agregaste tu primer Pokémon a favoritos.',
          meta: 1,
          icono: Icons.star,
        ),
        (
          titulo: 'Equipo completo',
          descripcion: 'Conseguige seis Pokemon favoritos.',
          meta: 6,
          icono: Icons.groups,
        ),
        (
          titulo: 'Maestro Pokemon',
          descripcion: 'Reune los 150 Pokemon de kanto.',
          meta: 150,
          icono: Icons.emoji_events,
        )
      ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Padding(
          padding: EdgeInsets.symmetric(vertical: 10),
          child: Text(
            'Logros del entrenador',
            style: TextStyle(
              fontSize: 20, 
              fontWeight: FontWeight.bold
            ),
          ),
        ),
        ...logros.map((logro) {
          final desbloqueado = cantidadFavoritos >= logro.meta;
          final progreso = (cantidadFavoritos / logro.meta)
              .clamp(0.0, 1.0)
              .toDouble();

          return Card(
            color: Colors.white.withValues(alpha: 0.4),
            child: ListTile(
              leading: Icon(
                logro.icono,
                color: desbloqueado ? Colors.amber : Colors.grey,
              ),
              title: Text(logro.titulo),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(logro.descripcion),
                  const SizedBox(height: 8),
                  LinearProgressIndicator(
                    value: progreso,
                    minHeight: 6,
                    color: desbloqueado ? Colors.amber : Colors.grey,
                    backgroundColor:
                        Colors.grey.withValues(alpha: 0.3),
                  ),
                  Text(
                    '${cantidadFavoritos} / ${logro.meta} favoritos',
                    style: const TextStyle(fontSize: 12),
                  ),
                ],
              ),
              trailing: Icon(
                desbloqueado ? Icons.check_circle : Icons.lock,
                color: desbloqueado ? Colors.green : Colors.grey,
              ),
            ),
          );
        })
      ],          
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Entrenador'),
        titleTextStyle: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold
        ),
        centerTitle: true,
        backgroundColor: Colors.red,
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => context.go('/home'), 
      ),
      backgroundColor: Colors.blue,
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset(
              'assets/images/lapras.gif',
              fit: BoxFit.cover
            ),
          ),
          SizedBox.expand(
            child: Container(
              color: Colors.black.withValues(alpha: 0.1)
            ),
          ),
          SafeArea(
            child:  SingleChildScrollView(
              padding: const EdgeInsetsDirectional.all(20),
              child: Center(
                child: Column(
                  children: [
                    GestureDetector(
                      onTap: _elegirFoto,
                      child: CircleAvatar(
                        radius: 80,
                        backgroundImage: _fotoPath == null
                          ? null
                          : FileImage(File(_fotoPath!)),
                        child: _fotoPath == null
                          ? const Icon(Icons.person, size: 50)
                          : null,
                      ),
                    ),

                    SizedBox(height: 10),

                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _nombreEntrenador,
                          style: const TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold
                          ),
                        ),
                        IconButton(
                          onPressed: _editarNombre,
                          icon: const Icon(Icons.edit),
                          tooltip: 'Editar nombre',
                        )
                      ],
                    ),
              

                    SizedBox(height: 15),

                    FutureBuilder<List<Map<String, dynamic>>>(
                      future: _favoritosFuture,
                      builder: (context, snapshot) {
                        final favoritos = snapshot.data ?? [];

                        return Column(
                          children: [
                            Card(
                              color: Colors.white.withValues(alpha: 0.4),
                              child: ListTile(
                                leading: const Icon(
                                  Icons.favorite,
                                  color: Colors.yellow,
                                ),
                                title: const Text('Pokemon Favoritos'),
                                subtitle: const Text('Lista de pokemons favoritos'),
                                trailing: Text('${favoritos.length}'),
                              ),
                            ),
                            if (snapshot.connectionState == ConnectionState.waiting)
                              const CircularProgressIndicator()
                            else if (snapshot.hasError)
                              Text('No se pudo cargar tus favoritos.')
                            else if (favoritos.isEmpty)
                              const Text('No hay favoritos')
                            else 
                              ...favoritos.map((pokemon) {
                                final nombre = pokemon['name'].toString();
                                final imagen = pokemon['sprites']['front_default']?.toString() ?? '';
                              
                                return Card(
                                  color: Colors.white.withValues(alpha: 0.4),
                                  child: ListTile(
                                    leading: Image.network(
                                      imagen,
                                      width: 50,
                                      height: 50,
                                      errorBuilder: (context, error, stackTrace) {
                                        return const Icon(Icons.error);
                                      },
                                    ),
                                    title: Text(nombre.toUpperCase()),
                                    subtitle: Text('ID: ${pokemon['id']}'),
                                    trailing: IconButton(
                                      tooltip: 'Quitar de favoritos',
                                      icon: const Icon(
                                        Icons.favorite, 
                                        color: Colors.red
                                      ),
                                      onPressed: () async {
                                        await FavoritosService.alternar(nombre);

                                        if (!mounted) return;

                                        setState(() {
                                          _favoritosFuture = _cargarFavoritos();
                                        });
                                      }
                                    ),
                                    onTap: () => context.go('/details', extra: pokemon),
                                  )
                                );
                              }),
                            if (snapshot.connectionState == ConnectionState.done && !snapshot.hasError) 
                              _seccionLogros(favoritos.length),

                          ]
                        );
                      }
                    ),
                    Card(
                      color: Colors.white.withValues(alpha: 0.4),
                      child: ListTile(
                        leading: Icon(
                          Icons.catching_pokemon,
                          color: Colors.red,
                        ),
                        title: Text('Pokemon Capturados'),
                        trailing: Text('0'),
                        onTap: (){},
                      ),
                    ),

                    Card(
                      color: Colors.white.withValues(alpha: 0.4),
                      child: ListTile(
                        leading: Icon(
                          Icons.catching_pokemon,
                          color: Colors.green,
                        ),
                        title: Text('Pokemon Vistos'),
                        trailing: Text('0'),
                        onTap: (){},
                      ),
                    ),

                    Card(
                      color: Colors.white.withValues(alpha: 0.4),
                      child: ListTile(
                        leading: Icon(
                          Icons.catching_pokemon,
                          color: Colors.blue,
                        ),
                        title: Text('Victorias'),
                        trailing: Text('0'),
                        onTap: (){},
                      ),
                    ),

                    Card(
                      color: Colors.white.withValues(alpha: 0.4),
                      child: ListTile(
                        leading: Icon(
                          Icons.catching_pokemon,
                          color: Colors.black,
                        ),
                        title: Text('Derrotas'),
                        trailing: Text('0'),
                        onTap: (){},
                      ),
                    ),

                    Card(
                      color: Colors.white.withValues(alpha: 0.4),
                      child: ListTile(
                        leading: Icon(
                          Icons.catching_pokemon,
                          color: Colors.grey,
                        ),
                        title: Text('Amigos'),
                        trailing: Text('0'),
                        onTap: (){},
                      ),
                    ),

                    // Card(
                    //   color: Colors.white.withValues(alpha: 0.4),
                    //   child: ListTile(
                    //     leading: Icon(
                    //       Icons.catching_pokemon,
                    //       color: Colors.grey,
                    //     ),
                    //     title: Text('Regitro de entrenador'),
                    //     trailing: Text('0'),
                    //     onTap: () => context.go('/register'),
                    //   ),
                    // ),
                  ],
                ),
              ),
            ),
          )
        ]
      ),
      //trae el drawer a details
      drawer: const DrawerScreen(),
      //trae el widget de podexnavigatio
      bottomNavigationBar: PokedexNavigationBar(
        currentIndex: 0,
      ),
    );
  }
}