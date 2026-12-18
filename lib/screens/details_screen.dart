import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/mappers/caracteristicas_mapper.dart';
import '../data/data.dart';
import '../models/models.dart';
import '../shared/infraestructure/service/services.dart';
import '../shared/utils/pokemon_type_color.dart';
import '../shared/widget/widget.dart';

class DetailsScreen extends StatefulWidget {
  final Map<String, dynamic> pokemon;
  final Map<String, dynamic> pokemonSpecies;

  const DetailsScreen({
    super.key,
    required this.pokemon,
    required this.pokemonSpecies,
  });

  @override
  State<DetailsScreen> createState() => _DetailsScreenState();
}

class _DetailsScreenState extends State<DetailsScreen> {
  bool _esFavorito = false;
  final AudioPlayer _player = AudioPlayer();
  bool _mostrarTodosMovimientos = false;
  final _abilitiesKey = GlobalKey();
  final _statsKey = GlobalKey();
  final _movesKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    _cargarFavorito();
  }

  void _scrollToSection(GlobalKey key) {
    final sectionContext = key.currentContext;
    if (sectionContext == null) return;

    Scrollable.ensureVisible(
      sectionContext,
      duration: const Duration(milliseconds: 500),
      curve: Curves.easeInOut,
      alignment: 0.5,
    );
  }

  Future<void> _cargarFavorito() async {
    final nombre = widget.pokemon['name'].toString();
    final esFavorito = await FavoritosService.esFavorito(nombre);

    if (!mounted) return;

    setState(() {
      _esFavorito = esFavorito;
    });
  }

  Future<void> _alternarFavorito() async {
    final nombre = widget.pokemon['name'].toString();
    final nuevoEstado = await FavoritosService.alternar(nombre);

    if (!mounted) return;

    setState(() {
      _esFavorito = nuevoEstado;
    });
  }

  Future<void> _playCry(String version) async {
    final id = widget.pokemon['id'];
    final url =
        'https://raw.githubusercontent.com/PokeAPI/cries/main/cries/pokemon/$version/$id.ogg';

    await _player.stop();
    await _player.play(UrlSource(url));
  }

  int _sumaBaseStats(dynamic rawStats) {
    if (rawStats is! List) return 0;

    return rawStats.whereType<Map>().fold<int>(0, (total, stat) {
      final value = stat['base_stat'];
      return total + (value is num ? value.toInt() : 0);
    });
  }

  String _formatStatName(String name) {
    const labels = <String, String>{
      'hp': 'HP',
      'attack': 'Ataque',
      'defense': 'Defensa',
      'special-attack': 'Ataque Especial',
      'special-defense': 'Defensa Especial',
      'speed': 'Velocidad',
    };

    return labels[name] ?? name.replaceAll('-', ' ');
  }

  String _formatApiName(String value) {
    return value
        .replaceAll('-', ' ')
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  Future<void> _openForm(String name) async {
    try {
      final pokemon = await obtenerPokemonPorNombre(name);

      if (!mounted) return;

      context.push('/details', extra: {
        'pokemon': pokemon,
        'pokemonSpecies': widget.pokemonSpecies,
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al obtener los datos del Pokémon: $e')),
      );
    }
  }

  static const _apiVersionToGameId = <String, String> {
    'red': 'red',
    'blue': 'blue',
    'yellow': 'yellow',
  };

  void _openGaemeVersion(String versionName) {
    final gameId = _apiVersionToGameId[versionName];

    PokemonGameModel? localGame;

    for (final game in pokemonGames) {
      if (game.id == gameId) {
        localGame = game;
        break;
      }
    }

    if (localGame == null) {
      context.push('/juego');
      return;
    }

    context.push('/game-Description', extra: localGame);
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final abilities = widget.pokemon['abilities'];
    final type = widget.pokemon['types'];
    final stats = widget.pokemon['stats'];
    // final gameGenerational = widget.pokemon['game_indices'];
    final heightMeters = (widget.pokemon['height']) / 10;
    final weightKg = (widget.pokemon['weight']) / 10;
    final items = widget.pokemon['held_items'];
    // final moves = widget.pokemon['moves'];

    final description =
        widget.pokemonSpecies['flavor_text_entries'] as List? ?? [];
    final evolutionData = widget.pokemonSpecies['evolution_chain'];
    final evolutionUrl = evolutionData is Map
        ? evolutionData['url'] as String?
        : null;
    final number = widget.pokemonSpecies['pokedex_numbers'];

    final entradaEs = description
        .where((item) => item['language']['name'] == 'es')
        .toList();

    final textoDescription = entradaEs.isEmpty
        ? 'Descripcion en español'
        : entradaEs.first['flavor_text'].toString().replaceAll('\n', '');

    final typePrincipal = type.isNotEmpty
        ? type.first['type']['name'].toString()
        : '';

    final colorCard = pokemonTypeColor(typePrincipal);
    // final colorCard2 = pokemonTypeColor2(typePrincipal);

    final rawStats = widget.pokemon['stats'];
    final statItems = rawStats is List ? rawStats : const <dynamic> [];
    final totalStats = _sumaBaseStats(rawStats);

    final rawMoves = widget.pokemon['moves'];
    final moves = rawMoves is List ? rawMoves : const <dynamic>[];
    final visibleMoves = _mostrarTodosMovimientos
        ? moves
        : moves.take(5).toList();

    final rawVarieties = widget.pokemonSpecies['varieties'];
    final varieties = rawVarieties is List 
        ? rawVarieties 
        : const <dynamic>[];
    
    final rawGameIndices = widget.pokemon['game_indices'];
    final gameGenerational = rawGameIndices is List
        ? rawGameIndices
        : const <dynamic>[];

    return Scaffold(
      //color del fondo scafoold
      backgroundColor: Colors.blue,
      //cabeza del codigo
      appBar: AppBar(
        backgroundColor: colorCard,
        //llama el nombre del pokemon para el titulo desde la api
        title: Text(widget.pokemon['name']),
        titleTextStyle: TextStyle(
          color: Colors.black,
          fontSize: 24,
          fontWeight: FontWeight.bold,
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: _esFavorito ? 'Quitar de favoritos' : 'Agregar a favoritos',
            onPressed: _alternarFavorito,
            icon: Icon(
              _esFavorito ? Icons.favorite : Icons.favorite_border,
            ),
          )
        ]
      ),
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => context.go('/home'),
      ),
      body: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset(
              'assets/images/arcanite_gold.gif',
              fit: BoxFit.cover,
            ),
          ),
          SizedBox.expand(
            child: Container(color: Colors.black.withValues(alpha: 0.4)),
          ),
          SafeArea(
            child: Center(
              //widget scroll con el fin de que no se desborden los pixeles
              child: SingleChildScrollView(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      Card(
                        color: colorCard.withValues(alpha: 0.8),
                        margin: const EdgeInsets.all(20),
                        child: Padding(
                          padding: EdgeInsets.all(12),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.start,
                            children: [
                              PokemonHero(
                                name: widget.pokemon['name'].toString(),
                                id: int.parse(widget.pokemon['id'].toString()),
                                imageUrl:
                                    widget.pokemon['sprites']['front_default']
                                        ?.toString() ??
                                    '',
                                types: [
                                  for (final item in type)
                                    item['type']['name'].toString(),
                                ],
                                color: colorCard,
                                onCry: () => _playCry('legacy'),
                                onLongpress: () => context.push(
                                  '/sprites',
                                  extra: widget.pokemon,
                                ),
                              ),

                              Wrap(
                                spacing: 8,
                                runSpacing: 8,
                                alignment: WrapAlignment.center,
                                children: [
                                  ActionChip(
                                    label: Text('Habilidades'),
                                    onPressed: () => _scrollToSection(_abilitiesKey),
                                  ),
                                  ActionChip(
                                    label: Text('Estadisticas'),
                                    onPressed: () => _scrollToSection(_statsKey),
                                  ),
                                  ActionChip(
                                    label: Text('Movimientos'),
                                    onPressed: () => _scrollToSection(_movesKey),
                                  ),
                                ],
                              ),

                              const SizedBox(height: 10),

                              _DetailsSection(
                                title: 'Descripcion',
                                icon: Icons.menu_book_outlined,
                                child: Text(
                                  textoDescription,
                                  style: TextStyle(fontSize: 15, height: 1.5),
                                ),

                              ),

                              _DetailsSection(
                                title: 'Datos principales',
                                icon: Icons.info_outline_rounded,
                                child: Wrap(
                                  spacing: 10,
                                  runSpacing: 10,
                                  children: [
                                    _InfoBadge(
                                      label: 'Altura',
                                      value:
                                          '${heightMeters.toStringAsFixed(1)} M',
                                    ),
                                    _InfoBadge(
                                      label: 'Peso',
                                      value:
                                          '${weightKg.toStringAsFixed(1)} Kg',
                                    ),
                                    _InfoBadge(
                                      label: 'Experiencia',
                                      value:
                                          '${widget.pokemon['base_experience']} EXP',
                                    ),
                                    _InfoBadge(
                                      label: 'R.Captura',
                                      value:
                                          '${widget.pokemonSpecies['capture_rate']}',
                                    ),
                                    _InfoBadge(
                                      label: 'Felicidad Base',
                                      value:
                                          '${widget.pokemonSpecies['base_happiness']}',
                                    ),
                                    _InfoBadge(
                                      label: 'Eclosiones',
                                      value:
                                          '${widget.pokemonSpecies['hatch_counter']}',
                                    ),
                                  ],
                                ),
                              ),

                              _DetailsSection(
                                title: 'Caracteristicas',
                                icon: Icons.auto_awesome_rounded,
                                child: Column(
                                  children: [
                                    _FactRow(
                                      label: 'Legendario',
                                      value:
                                          CaracteristicasMapper.booleanLabels(
                                            widget
                                                .pokemonSpecies['is_legendary'],
                                          ),
                                    ),
                                    _FactRow(
                                      label: 'Mitico',
                                      value:
                                          CaracteristicasMapper.booleanLabels(
                                            widget
                                                .pokemonSpecies['is_mythical'],
                                          ),
                                    ),
                                    _FactRow(
                                      label: 'Diferencia de genero',
                                      value: CaracteristicasMapper.booleanLabels(
                                        widget
                                            .pokemonSpecies['has_gender_differences'],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              KeyedSubtree(
                                key: _abilitiesKey,
                                child: _DetailsSection(
                                  title: 'Habilidades',
                                  icon: Icons.bolt_rounded,
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 4,
                                    children: [
                                      for (final item in abilities)
                                        ActionChip(
                                          avatar: Icon(
                                            item['is_hidden'] == true
                                                ? Icons.visibility_off_rounded
                                                : Icons.bolt_rounded,
                                            size: 18,
                                          ),
                                          label: Text(
                                            '${item['ability']['name']}'
                                            '${item['is_hidden'] == true ? ' (oculta)' : ''}',
                                          ),
                                          onPressed: () => context.push(
                                            '/abilities',
                                            extra: item['ability'],
                                          ),
                                        ),
                                    ],
                                  ),
                                ),
                              ),
                              KeyedSubtree(
                                key: _statsKey,
                                child: _DetailsSection(
                                  title: 'Estadisticas',
                                  icon: Icons.bar_chart_rounded,
                                  child: Column(
                                    children: [
                                      Container(
                                        width: double.infinity,
                                        margin: const EdgeInsets.only(bottom: 10),
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: colorCard.withValues(alpha: 0.2),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              'Total de Estadisticas',
                                              style: TextStyle(fontWeight: FontWeight.bold),
                                            ),
                                            Text(
                                              'No incluye los IVs, EVs ni naturaleza.',
                                              style: Theme.of(context).textTheme.bodySmall,
                                            ),
                                          ],
                                        ),
                                      ),
                                
                                      Text(
                                        'Total: $totalStats',
                                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                
                                      for (final item in statItems)
                                        if(item is Map && item['stat'] is Map)
                                        _StatsRow(
                                          name: _formatStatName(
                                            item['stat']['name']?.toString() ?? '',
                                          ),
                                          value: item['base_stat'] is num
                                              ? (item['base_stat'] as num).toInt()
                                              : 0,
                                          color: colorCard,
                                        ),
                                    ],
                                  ),
                                ),
                              ),

                              KeyedSubtree(
                                key: _movesKey,
                                child: _ExpandableDetails(
                                  title: 'Movimientos (${moves.length})',
                                  icon: Icons.flash_on_rounded, 
                                  child: moves.isEmpty
                                      ? const Text(
                                          'No hay movimientos disponibles.',
                                        )
                                      : Column(
                                          children: [
                                            for(final entry in visibleMoves)
                                              if(entry is Map && entry['move'] is Map)
                                              _PokemonMoveCard(
                                                move: Map<String, dynamic>.from(
                                                  entry['move'] as Map,
                                                ),
                                                label: _formatApiName(
                                                  entry['move']['name']?.toString() ?? 'Movimiento',
                                                ),
                                                onTap: () {
                                                  final moveData = Map<String, dynamic>.from(
                                                    entry['move'] as Map,
                                                  );
                                                  context.push('/move', extra: moveData);
                                                },
                                              ),
                                
                                            if (moves.length > 8)
                                              TextButton(
                                                onPressed: () {
                                                  setState(() {
                                                    _mostrarTodosMovimientos = !_mostrarTodosMovimientos;
                                                  });
                                                },
                                                child: Text(
                                                  _mostrarTodosMovimientos
                                                      ? 'Mostrar menos'
                                                      : 'ver todos (${moves.length})',
                                                ),
                                              ),
                                          ],
                                        ),
                                ),
                              ),

                              _ExpandableDetails(
                                title: 'Evoluciones',
                                icon: Icons.alt_route_rounded,
                                child: evolutionUrl == null
                                    ? const Text(
                                        'No hay datos de evolucion disponible.',
                                      )
                                    : EvolutionSelected(url: evolutionUrl),
                              ),

                              _ExpandableDetails(
                                title: 'Megaevoluciones',
                                icon: Icons.auto_awesome_rounded,
                                child: MegaEvolutionSection(
                                  pokemonName: widget.pokemon['name']
                                      .toString(),
                                ),
                              ),

                              if (varieties.whereType<Map>().length > 1)
                                _ExpandableDetails(
                                  title: 'Formas aleternativas',
                                  icon: Icons.auto_awesome_rounded,
                                  child: Wrap(
                                    spacing: 8,
                                    runSpacing: 8,
                                    children: [
                                      for (final variety in varieties)
                                        if (variety is Map && 
                                            variety['pokemon'] is Map &&
                                            variety['pokemon']['name'] is String)
                                        ActionChip(
                                          avatar: Icon(
                                            variety['is_default'] == true
                                                ? Icons.check_circle_rounded
                                                : Icons.auto_awesome_rounded,
                                          ),
                                          label: Text(
                                            _formatApiName(
                                              variety['pokemon']['name'].toString(),
                                            ),
                                          ),
                                          onPressed: ()  => _openForm(
                                            variety['pokemon']['name'].toString(),
                                          ),
                                        ),
                                    ],
                                  ),
                                ),

                              _ExpandableDetails(
                                title: 'Juegos y Generaciones',
                                icon: Icons.videogame_asset_rounded,
                                child: Column(
                                  children: [
                                    for (final item in gameGenerational)
                                      if (item is Map && item['version'] is Map)
                                        Card(
                                          child: ListTile(
                                            leading: Icon(
                                              Icons.videogame_asset_rounded,
                                              color: colorCard,
                                            ),
                                            title: Text(
                                              _formatApiName(
                                                item['version']['name'].toString(),
                                              ),
                                            ),
                                            subtitle: Text(
                                              'Indice en el juego: ${item['game_index']}',
                                            ),
                                            trailing: const Icon(Icons.chevron_right_outlined),
                                            onTap: () => _openGaemeVersion(
                                              item['version']['name'].toString(),
                                            ),
                                          ),
                                        )
                                  ],
                                ),
                              ),

                              _ExpandableDetails(
                                title: 'Objetos que pueden llevar',
                                icon: Icons.inventory_2_rounded,
                                child: Wrap(
                                  spacing: 8,
                                  runSpacing: 8,
                                  children: [
                                    for (final item in items)
                                      Chip(
                                        label: Text(
                                          item['item']['name'].toString(),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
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

class _DetailsSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _DetailsSection({
    required this.title,
    required this.icon,
    required this.child, 
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.only(top: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsetsGeometry.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, size: 20),

                const SizedBox(width: 10),

                Text(
                  title,
                  style: Theme.of(context).textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
                
              ],
            ),

            const SizedBox(height: 10),

            child,
          ],
        ),
      ),
    );
  }
}

class _InfoBadge extends StatelessWidget {
  final String label;
  final String value;

  const _InfoBadge({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      constraints: BoxConstraints(minWidth: 105),
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: Theme.of(context).textTheme.titleMedium),

          const SizedBox(width: 6),

          Text(value, style: const TextStyle(fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }
}

class _FactRow extends StatelessWidget {
  final String label;
  final dynamic value;

  const _FactRow({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    final displayValue = value is bool ? (value ? 'Si' : 'No') : '$value';
    return Padding(
      padding: const EdgeInsetsGeometry.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(label),
          Text(
            displayValue,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  final String name;
  final int value;
  final Color color;

  const _StatsRow({
    required this.name,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final progress = (value / 255).clamp(0.0, 1.0).toDouble();

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(child: Text(name.replaceAll('-', ' '))),

              Text(
                '$value',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ],
          ),

          const SizedBox(height: 5),

          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 8,
              color: color,
              backgroundColor: color.withValues(alpha: 0.18),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandableDetails extends StatelessWidget {
  final String title;
  final IconData icon;
  final Widget child;

  const _ExpandableDetails({
    required this.title,
    required this.icon,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(top: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadiusGeometry.circular(20),
      ),
      clipBehavior: Clip.antiAlias,
      child: ExpansionTile(
        leading: Icon(icon),
        title: Text(title, style: TextStyle(fontWeight: FontWeight.bold)),
        childrenPadding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        children: [child],
      ),
    );
  }
}

class _PokemonMoveCard extends StatefulWidget {

  final Map<String, dynamic> move;
  final String label;
  final VoidCallback onTap;

  const _PokemonMoveCard({
    required this.move, 
    required this.label, 
    required this.onTap
  });

  @override
  State<_PokemonMoveCard> createState() => _PokemonMoveCardState();
}

class _PokemonMoveCardState extends State<_PokemonMoveCard> {
  late Future<Map<String,dynamic>> _moveFuture;

  @override
  void initState() {
    super.initState();
    _loadMove();
  }

  @override
  void didUpdateWidget(covariant _PokemonMoveCard oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (oldWidget.move['url'] != widget.move['url']) {
      _loadMove();
    }
  }

  void _loadMove() {
    _moveFuture = obtenerMovimientoPorUrl(widget.move['url'] as String);
  }


  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, dynamic>>(
      future: _moveFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Card(
            child: ListTile(
              title: Text(widget.label),
              subtitle: const Text('Cargando...'),
              trailing: const CircularProgressIndicator(),
            ),
          );
        }

        if (snapshot.hasError || !snapshot.hasData) {
          return Card(
            child: ListTile(
              title: Text(widget.label),
              subtitle: const Text('Error al cargar los datos del movimiento'),
              onTap: widget.onTap,
            )
          );
        }

        final typeData = snapshot.data!['type'];
        final typeName = typeData is Map 
            ? typeData['name']?.toString() ?? 'unknown' 
            : 'unknown';
        final color = pokemonTypeColor(typeName);

        return Card(
          color: color.withValues(alpha: 0.2),
          child: ListTile(
            title: Text(widget.label),
            trailing: const Icon(Icons.chevron_right_outlined),
            leading: Icon(Icons.bolt_rounded, color: color),
            onTap: widget.onTap,
          ),
        );
      },
    );
  }
}