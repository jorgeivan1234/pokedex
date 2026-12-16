import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/shared/infraestructure/service/poke_species_api_service.dart';
import 'package:pokedex/shared/utils/pokemon_type_color.dart';
import 'package:pokedex/shared/widget/widget.dart';

import '../shared/infraestructure/service/poke_api_service.dart';

class HomeScreen extends StatefulWidget {

  const HomeScreen({
    super.key,
    // required this.pageIndex
  });

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _types = [
    'normal',
    'fighting',
    'flying',
    'poison',
    'ground',
    'rock',
    'bug',
    'ghost',
    'steel',
    'fire',
    'water',
    'grass',
    'electric',
    'psychic',
    'ice',
    'dragon',
    'dark',
    'fairy'
  ];

  static const _typeLabels = <String, String> {
    'normal': 'Normal',
    'fighting': 'Lucha',
    'flying': 'Volador',
    'poison': 'Veneno',
    'ground' : 'Tierra',
    'rock' : 'Roca',
    'bug': 'Bicho',
    'ghost': 'Fantasma',
    'steel': 'Acero',
    'fire': 'Fuego',
    'water': 'Agua',
    'grass': 'Planta',
    'electric': 'Eléctrico',
    'psychic': 'Psíquico',
    'ice': 'Hielo',
    'dragon': 'Dragón',
    'dark': 'Siniestro',
    'fairy': 'Hada'
  };

  //guardara lista de cantidades de pokemon mas grandes
  late Future<List<Map<String, dynamic>>> _pokemonFuture;
  late Future<List<Map<String, dynamic>>> _pokemonSpeciesFuture;
  late final TextEditingController _searchController;


  String? _selectedType;
  String _searchQuery = '';

  //aqui guardaremos en pokemonFuture los pokemon obtenidos de la api
  void _retryLoadingPokemon() {
    setState(() {
      _pokemonFuture = obtenerPokemon();
    });
  }

  void _retryLoadingPokemonSpecies() {
    setState(() {
      _pokemonSpeciesFuture = obtenerPokemonSpecies();
    });
  }

  @override
  void initState() {
    super.initState();
      _pokemonFuture = obtenerPokemon();
      _pokemonSpeciesFuture = obtenerPokemonSpecies();
      _searchController = TextEditingController();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  List<String> _getTypes(Map<String, dynamic> pokemon) {
    final rawTypes = pokemon['types'];
    if (rawTypes is! List) return [];

    return rawTypes
        .whereType<Map>()
        .map((entry) {
          final type = entry['type'];
          return type is Map ? type['name']?.toString() ?? '' : '';
        })
        .where((type) => type.isNotEmpty)
        .toList();
  }

  List<Map<String, dynamic>> _filterPokemonByType(
    List<Map<String, dynamic>> pokemon,
  ) {
    final query = _searchQuery.trim().toLowerCase();

    return pokemon.where((item) {
      final name = item['name']?.toString().toLowerCase() ?? '';
      final number = item['id']?.toString() ?? '';
      final matchesSearch = query.isEmpty || name.contains(query) || number.contains(query);

      final matchesType = _selectedType == null || _getTypes(item).contains(_selectedType);
      return matchesSearch && matchesType;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //color del fondo scafoold
      backgroundColor: const Color(0xFFF5F6FA),
      //cabeza del codigo
      appBar: AppBar(
        //titulo de el app bar
        title: const Text(
          'Pokedex',
          style: TextStyle(
            fontWeight: FontWeight.bold
          ),
        ),
        elevation: 0,
        backgroundColor: Colors.red,
        //color de letra e icono
        foregroundColor: const Color(0xFF202633),
        //centra el titulo
        centerTitle: true,
      ),
      //llamada al draweScreen
      drawer: const DrawerScreen(),

      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset(
              'assets/images/pikachu_vulpix.gif',
              fit: BoxFit.cover,
            ),
          ),
          SafeArea(
            child: Center(
              //trae toda la informacion de la api almacenada en obtenerPokemon
              child: FutureBuilder<List<Map<String, dynamic>>> (
                future: _pokemonFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator()
                    );
                  }

                  //en caso de que no pueda cargar la informacion
                  if (snapshot.hasError ) {
                    return _MessageState(
                      message: 'no pudo cargarse los pokemon',
                      buttonText: 'intentar de nuevo',
                      onPressed: _retryLoadingPokemon,
                    );
                  }

                  final pokemon = _filterPokemonByType(snapshot.data ?? []);

                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Padding(
                        padding: EdgeInsets.fromLTRB(20, 20, 20, 14),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'TY AVENTURA COMIENZA AQUI',
                              style: TextStyle(
                                fontSize: 11,
                                color: Color(0xFFE94B4B),
                                fontWeight: FontWeight.bold,
                                letterSpacing: 1.5,
                              ),
                            ),

                            SizedBox(height: 5),

                            Text(
                              'Busca tu pokemon favorito',
                              style: TextStyle(
                                color: Color(0xFF202633),
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),

                            SizedBox(height: 10),

                            Text(
                              'Busca tu pokemon por nombre, número o tipo.',
                              style: TextStyle(
                                color: Color(0xFF747C8A),
                                fontSize: 14,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: TextField(
                          controller: _searchController,
                          onChanged: (value) {
                            setState(() {
                              _searchQuery = value;
                            });
                          },
                          decoration: InputDecoration(
                            hintText: 'Buscar pokemon',
                            prefixIcon: const Icon(Icons.search),
                            suffixIcon: _searchQuery.isEmpty
                                ? null
                                : IconButton(
                                    tooltip: 'Limpiar búsqueda',
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      setState(() {
                                        _searchQuery = '';
                                        _searchController.clear();
                                      });
                                    },
                                  ),
                            filled: true,
                            fillColor: Colors.white,
                            contentPadding: const EdgeInsets.symmetric(vertical: 14),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(16),
                              borderSide: BorderSide.none,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 20),

                      SizedBox(
                        height: 50,
                        child: ListView(
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          scrollDirection: Axis.horizontal,
                          children: [
                            _TypeChip(
                              label: 'Todos',
                              isSelected: _selectedType == null,
                              onSelected: () => setState(() => _selectedType =  null),
                            ),
                            ..._types.map(
                              (type) => _TypeChip(
                                label: _typeLabels[type] ?? type,
                                isSelected: _selectedType == type,
                                color: pokemonTypeColor(type),
                                onSelected: () {
                                  setState(() => _selectedType =  type);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 6),
                        child: Text(
                          '${pokemon.length} Pokémon encontrados',
                          style: const TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                      Expanded(
                        child: _buildSpeciesGrid(pokemon),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSpeciesGrid(List<Map<String, dynamic>> pokemon) {
    return FutureBuilder<List<Map<String, dynamic>>>(
      future: _pokemonSpeciesFuture,
      builder: (context, speciesSnapshot) {
        if (speciesSnapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        if (speciesSnapshot.hasError) {
          return _MessageState(
            message: 'No se pudieron cargar las descripciones de los Pokémon',
            buttonText: 'Intentar de nuevo',
            onPressed: _retryLoadingPokemonSpecies,
          );
        }

        if (pokemon.isEmpty) {
          return const Center(
            child: Text(
              'No se encontraron Pokémon que coincidan con los filtros.',
            ),
          );
        }

        final speciesByName = <String, Map<String, dynamic>>{
          for (final species
              in speciesSnapshot.data ?? <Map<String, dynamic>>[])
            species['name']?.toString() ?? '': species,
        };

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(18, 8, 16, 20),
          gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
            maxCrossAxisExtent: 200,
            mainAxisSpacing: 12,
            crossAxisSpacing: 12,
            childAspectRatio: 0.7,
          ),
          itemCount: pokemon.length,
          itemBuilder: (context, index) {
            final item = pokemon[index];
            final speciesRef = item['species'];
            final speciesName =
                speciesRef is Map ? speciesRef['name']?.toString() : null;
            final species =
                speciesByName[speciesName] ?? <String, dynamic>{};

            return _PokemonCard(
              pokemon: item,
              pokemonSpecies: species,
              types: _getTypes(item),
            );
          },
        );
      },
    );
  }
}


class _PokemonCard extends StatelessWidget {
  final Map<String, dynamic> pokemon;
  final Map<String, dynamic> pokemonSpecies;
  final List<String> types;

  const _PokemonCard({
    required this.pokemon,
    required this.pokemonSpecies,
    required this.types,
  });

  String get _imageUrl {
    final sprites = pokemon['sprites'];
    if (sprites is! Map) return '';

    final other = sprites['other'];
    if (other is Map) {
      final artwork = other['official-artwork'];
      if (artwork is Map && artwork['front_default'] is String) {
        return artwork['front_default'] as String;
      }
    }
    return sprites['front_default']?.toString() ?? '';
  }

  String get _displayName {
    final name = pokemon['name']?.toString() ?? '';
    if (name.isEmpty) return name;
    return '${name[0].toUpperCase()}${name.substring(1)}';
  }

  @override
  Widget build(BuildContext context) {
    final primaryType = types.isEmpty ? 'normal' : types.first;
    final typeColor = pokemonTypeColor(primaryType);
    final number = pokemon['id']?.toString().padLeft(3, '0') ?? '???';

    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: number == '???'
            ? null
            : () => context.push(
                  '/details',
                  extra: {
                    'pokemon': pokemon,
                    'pokemonSpecies': pokemonSpecies,
                  },
                ),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: typeColor.withValues(alpha: 0.2),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Image.network(
                    _imageUrl,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Icon(
                      Icons.catching_pokemon,
                      size: 50,
                      color: typeColor,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 8),

              Text(
                '#$number',
                style: const TextStyle(
                  color: Color(0xFF8A929F),
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              Text(
                _displayName,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Color(0xFF202633),
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 4),

              Wrap(
                alignment: WrapAlignment.center,
                spacing: 4,
                children: types.take(2).map((type) {
                  return Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4
                    ),
                    decoration: BoxDecoration(
                      color: pokemonTypeColor(type).withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      type,
                      style: TextStyle(
                        color: pokemonTypeColor(type),
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  );
                }).toList(),
              ),
            ],
          )
        ),
      ),
    );
  }
}

class _TypeChip extends StatelessWidget {
  final String label;
  final bool isSelected;
  final Color? color;
  final VoidCallback onSelected;

  const _TypeChip({
    required this.label,
    required this.isSelected,
    this.color,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final chipColor = color ?? const Color(0xFFE94B4B);

    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: isSelected,
        onSelected: (_) => onSelected(),
        selectedColor: chipColor,
        backgroundColor: Colors.white,
        labelStyle: TextStyle(
          color: isSelected ? Colors.white : const Color(0xFF626B79),
          fontWeight: FontWeight.w600,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        showCheckmark: false,
      ),
    );
  }
}


class _MessageState extends StatelessWidget {
  final String message;
  final String buttonText;
  final VoidCallback onPressed;

  const _MessageState({
    required this.message,
    required this.buttonText,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(message),
          const SizedBox(height: 10),
          TextButton(
            onPressed: onPressed,
            child: Text(buttonText),
          ),
        ],
      ),
    );
  }
}