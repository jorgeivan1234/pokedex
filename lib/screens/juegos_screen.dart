import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/models/models.dart';
import '../data/data.dart';
import '../shared/widget/widget.dart';

class JuegosScreen extends StatefulWidget {

  final int? initialGeneration;

  const JuegosScreen({super.key, this.initialGeneration});

  @override
  State<JuegosScreen> createState() => _JuegosScreenState();
}

class _JuegosScreenState extends State<JuegosScreen> {

  static const generationNames = <int, String>{
    1: 'Primera Generacion',
    2: 'Segunda Generacion',
    3: 'Tercera Generacion',
    4: 'Cuarta Generacion',
    5: 'Quinta Generacion',
    6: 'Sexta Generacion',
    7: 'Septima Generacion',
    8: 'Octava Generacion',
    9: 'Novena Generacion',
  };

  static const generationNumbers = <String, int>{
    'Primera Generacion': 1,
    'Segunda Generacion': 2,
    'Tercera Generacion': 3,
    'Cuarta Generacion': 4,
    'Quinta Generacion': 5,
    'Sexta Generacion': 6,
    'Septima Generacion': 7,
    'Octava Generacion': 8,
    'Novena Generacion': 9,
  };
  
  String? selectedCategory;
  String? selectedPlatform;
  String _searchQuery = '';


  @override
  void initState() {
    super.initState();
    selectedCategory = generationNames[widget.initialGeneration];
  }

  final categories = pokemonGames
      .map((game) => game.generacion.split(',').first.trim())
      .toSet()
      .toList()
    ..sort(
      (a, b) => generationNumbers[a]!.compareTo(generationNumbers[b]!),
    );

  final platforms = pokemonGames
      .map((game) => game.plataforma)
      .toSet()
      .toList()
    ..sort();

  List<PokemonGameModel> get filteredGames {
    return pokemonGames.where((game) {
      final gameCategory = game.generacion.split(',').first.trim();
      final query = _searchQuery.trim().toLowerCase();

      final matchesCategory =
          selectedCategory == null || gameCategory == selectedCategory;
      final matchesPlatform =
          selectedPlatform == null || game.plataforma == selectedPlatform;
      final matchesSearch = query.isEmpty ||
          [
            game.title,
            game.description,
            game.plataforma,
            game.genero,
            game.generacion,
          ].any((value) => value.toLowerCase().contains(query));

      return matchesCategory && matchesPlatform && matchesSearch;
    }).toList();
  }

  bool get _hasActiveFilters =>
      selectedCategory != null ||
      selectedPlatform != null ||
      _searchQuery.trim().isNotEmpty;

  void _clearFilters() {
    setState(() {
      selectedCategory = null;
      selectedPlatform = null;
      _searchQuery = '';
    });
  }

  void _openGame(PokemonGameModel game) {
    context.push('/Game-Description', extra: game);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          'Juegos',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 25,
          ),
        ),
        backgroundColor: const Color(0xFF17202B),
        foregroundColor: Colors.white,
        centerTitle: true,
      ),
      drawer: const DrawerScreen(),
      backgroundColor: const Color.fromARGB(255, 26, 63, 109),
      bottomNavigationBar: BottomNavigationBar(
        type: BottomNavigationBarType.fixed,
        backgroundColor: const Color(0xFF17202B),
        selectedItemColor: const Color(0xFFFF5252),
        unselectedItemColor: Colors.white70,
        currentIndex: 0,
        onTap: (index) {
          if (index == 1) {
            context.go('/search');
          } else {
            context.go('/home');
          }
        }, items: [
          BottomNavigationBarItem(
            icon: Icon(Icons.catching_pokemon_rounded),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.search),
            label: 'Search',
          ),
        ],
      ),
      body: DecoratedBox(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color(0xFF1A3F6D),
              Color(0xFF102947),
            ],
          ),
        ),
        child: SafeArea(
          child: CustomScrollView(
          slivers: [

            // widget que agrega un widget normal en este caso Row pero en un ScrollView
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [Color(0xFF293F5B), Color(0xFF17202B)],
                        ),
                        borderRadius: BorderRadius.circular(22),
                        border: Border.all(
                          color: Colors.white.withOpacity(0.16),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 52,
                            height: 52,
                            decoration: BoxDecoration(
                              color: Colors.red.withOpacity(0.18),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.sports_esports_rounded,
                              color: Colors.red.shade200,
                              size: 28,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Explora el catálogo',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 21,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Encuentra tu próxima aventura Pokémon.',
                                  style: TextStyle(
                                    color: Colors.white.withOpacity(0.78),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      onChanged: (value) =>
                          setState(() => _searchQuery = value),
                      textInputAction: TextInputAction.search,
                      decoration: InputDecoration(
                        hintText: 'Buscar juego, género o consola...',
                        prefixIcon: const Icon(Icons.search),
                        suffixIcon: _searchQuery.isEmpty
                            ? null
                            : IconButton(
                                tooltip: 'Limpiar búsqueda',
                                onPressed: () =>
                                    setState(() => _searchQuery = ''),
                                icon: const Icon(Icons.close),
                              ),
                        filled: true,
                        fillColor: Colors.white,
                        contentPadding:
                            const EdgeInsets.symmetric(vertical: 14),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              const Icon(
                                Icons.tune_rounded,
                                color: Color(0xFF17202B),
                              ),
                              const SizedBox(width: 8),
                              const Expanded(
                                child: Text(
                                  'Filtrar juegos',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 16,
                                  ),
                                ),
                              ),
                              if (_hasActiveFilters)
                                TextButton(
                                  onPressed: _clearFilters,
                                  child: const Text('Limpiar'),
                                ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Generación',
                              prefixIcon: Icon(Icons.auto_awesome_outlined),
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                            hint: const Text('Todas las generaciones'),
                            value: selectedCategory,
                            items: categories.map((category) {
                              return DropdownMenuItem<String>(
                                value: category,
                                child: Text(category),
                              );
                            }).toList(),
                            onChanged: (category) {
                              setState(() => selectedCategory = category);
                            },
                          ),

                          const SizedBox(height: 12),

                          DropdownButtonFormField<String>(
                            isExpanded: true,
                            decoration: const InputDecoration(
                              labelText: 'Consola',
                              prefixIcon:
                                  Icon(Icons.videogame_asset_outlined),
                              border: OutlineInputBorder(),
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 10,
                              ),
                            ),
                            hint: const Text('Todas las consolas'),
                            value: selectedPlatform,
                            items: platforms.map((platform) {
                              return DropdownMenuItem<String>(
                                value: platform,
                                child: Text(platform),
                              );
                            }).toList(),
                            onChanged: (platform) {
                              setState(() => selectedPlatform = platform);
                            },
                          ),
                          const SizedBox(height: 12),
                          Text(
                            '${filteredGames.length} '
                            '${filteredGames.length == 1 ? 'juego encontrado' : 'juegos encontrados'}',
                            style: TextStyle(
                              color: Colors.blueGrey.shade700,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (filteredGames.isEmpty)
              SliverFillRemaining(
                hasScrollBody: false,
                child: Center(
                  child: Container(
                    margin: const EdgeInsets.all(24),
                    padding: const EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.search_off_rounded,
                          size: 42,
                          color: Colors.blueGrey.shade400,
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'No encontramos juegos',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Prueba otra búsqueda o limpia los filtros.',
                          textAlign: TextAlign.center,
                        ),
                        if (_hasActiveFilters) ...[
                          const SizedBox(height: 12),
                          OutlinedButton.icon(
                            onPressed: _clearFilters,
                            icon: const Icon(Icons.filter_alt_off),
                            label: const Text('Limpiar filtros'),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              )
            else
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                sliver: SliverList(
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      final game = filteredGames[index];
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: _PokemonGameTile(
                          game: game,
                          onTap: () => _openGame(game),
                        ),
                      );
                    },
                    childCount: filteredGames.length,
                  ),
                ),
              ),
          ],
          ),
        ),
      ),
    );
  }
}

class _PokemonGameTile extends StatelessWidget {

  final PokemonGameModel game;
  final VoidCallback onTap;

  const _PokemonGameTile({
    required this.game,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(18),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            border: Border.all(
              color: game.color.withOpacity(0.25),
            ),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: [
              // Imagen del juego
              Container(
                width: 7,
                height: 160,
                color: game.color,
              ),
              Container(
                width: 100,
                height: 160,
                padding: const EdgeInsets.all(8),
                color: game.color.withOpacity(0.1),
                child: Image.asset(
                  game.imagenAssets,
                  fit: BoxFit.contain,
                  errorBuilder: (context, error, stackTrace) => Icon(
                    Icons.videogame_asset_rounded,
                    size: 42,
                    color: game.color,
                  ),
                ),
              ),
              // Información del juego
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 14, 12, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        game.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF17202B),
                        ),
                      ),

                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          _GameTag(label: game.plataforma),
                          _GameTag(label: game.genero),
                        ],
                      ),

                      const SizedBox(height: 4),

                      Text(
                        game.description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12,
                          color: Colors.blueGrey.shade700,
                          height: 1.2,
                        ),
                      ),

                      const SizedBox(height: 6),

                      Text(
                        game.generacion,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: Colors.blueGrey.shade500,
                          height: 1.2,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Row(
                        children: [
                          Icon(
                            Icons.touch_app_outlined,
                            size: 14,
                            color: Colors.red.shade700,
                          ),

                          const SizedBox(width: 4),

                          Text(
                            'Toca para ver detalles',
                            style: TextStyle(
                              color: Colors.red.shade700,
                              fontSize: 10,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const Spacer(),
                          Icon(
                            Icons.arrow_forward_rounded,
                            size: 16,
                            color: Colors.red.shade700,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _GameTag extends StatelessWidget {

  final String label; 

  const _GameTag({
    required this.label
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: Color(0xFFF0F2F5),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 10,
          fontWeight: FontWeight.w600,
          color: Color(0xFF485563),
        ),
      ),
    );
  }
}