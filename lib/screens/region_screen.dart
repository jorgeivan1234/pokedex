import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/screens/specie_generation_screen.dart';
import '../shared/widget/widget.dart';

class RegionScreen extends StatefulWidget {

  final String name;
  final int generation;

  const RegionScreen({
    super.key, 
    required this.name, 
    required this.generation
  });

  @override
  State<RegionScreen> createState() => _RegionScreenState();
}

class _RegionScreenState extends State<RegionScreen> {

  final mapasPorRegion = <String, dynamic> {
    'kanto': 'assets/images/mapas/kanto.webp',
    'johto': 'assets/images/mapas/johto.png',
    'hoenn': 'assets/images/mapas/hoenn.png',
    'sinnoh': 'assets/images/mapas/Sinnoh.webp',
    'unova': 'assets/images/mapas/unova.png',
    'kalos': 'assets/images/mapas/kalos.jpg',
    'alola': 'assets/images/mapas/alola.webp',
    'galar': 'assets/images/mapas/galar.jpg',
    'paldea': 'assets/images/mapas/paldea.jpg',
  };

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.name),
        titleTextStyle: TextStyle(
          fontSize: 24,
          fontWeight: FontWeight.bold
        ),
        backgroundColor: Colors.red,
        centerTitle: true,
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => context.go('/generation'), 
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            elevation: 2,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Generacion ${widget.generation} - Region de ${widget.name}',
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      color: Colors.red,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Expora mapas, pokemon, movimientos y mas.',
                    style: TextStyle(fontSize: 16),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 16),

          _regionOption(
            icon: Icons.map_outlined,
            title: 'Mapa de la region',
            subtitle: 'Explora el mapa de la region ${widget.name}',
            onTap: () {
              final ruta = mapasPorRegion[widget.name.toLowerCase()];
              if (ruta == null) return;

              showDialog<void>(
                context: context,
                builder: (context) => AlertDialog(
                  title: Text('Mapa de la region ${widget.name}'),
                  content: InteractiveViewer(
                    child: Image.asset(ruta, fit: BoxFit.contain),
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: const Text('Cerrar'),
                    ),
                  ],
                ),
              );
            },
          ),
          _regionOption(
            icon: Icons.psychology_outlined,
            title: 'Habilidades',
            subtitle: 'Explora las habilidades de la generacion.',
            onTap: () => context.push(
              '/abilitiesList', 
              extra: widget.generation
            ),
          ),
          _regionOption(
            icon: Icons.swap_calls_rounded,
            title: 'Movimientos',
            subtitle: 'Consulta sus movimientos.',
            onTap: () => context.push(
              '/movesList', 
              extra: widget.generation
            ),
          ),
          _regionOption(
            icon: Icons.catching_pokemon_rounded,
            title: 'Pokemon',
            subtitle: 'Explora las especies de la region.',
            onTap: () {
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (context) => SpecieGenerationScreen(
                    generation: widget.generation, 
                    name: widget.name,
                  ),
                ),
              );
            },
          ),
          _regionOption(
            icon: Icons.category_outlined,
            title: 'Tipos',
            subtitle: 'Revisa los tipos disponibles.',
            onTap: () => context.push(
              '/typeList', 
              extra: widget.generation
            ),
          ),
          _regionOption(
            icon: Icons.videogame_asset_outlined,
            title: 'Juegos',
            subtitle: 'Conoce los juegos de esta generacion.',
            onTap: () => context.push(
              '/juego', 
              extra: widget.generation
            ),
          ),
        ],
      ),
      drawer: const DrawerScreen(),
      backgroundColor: Colors.blue,
      bottomNavigationBar: PokedexNavigationBar(
        currentIndex: 0,
      ),
    );
  }
}


Widget _regionOption({
  required IconData icon,
  required String title,
  required String subtitle,
  required VoidCallback onTap,
}) {
  return Card(
    margin: const EdgeInsets.symmetric(vertical: 10),
    elevation: 1,
    child: ListTile(
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16, 
        vertical: 8
      ),
      leading: CircleAvatar(
        backgroundColor: Colors.red.withValues(alpha: 0.1),
        child: Icon(icon, color: Colors.red.shade700),
      ),
      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
          fontSize: 16,
        )
      ),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    ),
  );
}