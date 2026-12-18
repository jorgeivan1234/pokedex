import 'package:flutter/material.dart';
import 'package:pokedex/shared/infraestructure/service/poke_api_service.dart';

import '../shared/utils/pokemon_type_color.dart';
import '../shared/widget/widget.dart';

class MovesScreen extends StatefulWidget {
  final Map<String, dynamic> moves;
  final Map<String, dynamic> pokemon;

  const MovesScreen({super.key, required this.moves, required this.pokemon});

  @override
  State<MovesScreen> createState() => _MovesScreenState();
}

class _MovesScreenState extends State<MovesScreen> {
  late Future<Map<String, dynamic>> _movesFuture;

  @override
  void initState() {
    super.initState();
    _loadMove();
  }

  void _loadMove() {
    _movesFuture = obtenerMovimientoPorUrl(widget.moves['url'] as String);
  }

  void _retryLoading() {
    setState(_loadMove);
  }

  String _formatName(String name) {
    return name
        .replaceAll('-', ' ')
        .replaceAll('_', ' ')
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }

  Map<String, dynamic>? _findEntryLenguage(
    List<dynamic> entries,
    String lenguage,
  ) {
    for (final entry in entries.whereType<Map>()) {
      final entryLenguage = entry['language'];

      if (entryLenguage is Map && entryLenguage['name'] == lenguage) {
        return Map<String, dynamic>.from(entry);
      }
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      //color del fondo scafoold
      backgroundColor: Colors.blue,
      //cabeza del codigo
      appBar: AppBar(
        backgroundColor: Colors.blue,
        //llama el nombre del pokemon para el titulo desde la api
        title: Text(_formatName(widget.moves['name'] as String)),
        centerTitle: true,
      ),
      //trae el widget de podexnavigatio
      bottomNavigationBar: PokedexNavigationBar(
        currentIndex: 0,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/cynthia.gif',
              fit: BoxFit.fill,
              errorBuilder: (context, error, stackTrace) {
                return const ColoredBox(color: Colors.blue);
              },
            ),
          ),
          Positioned.fill(
            child: ColoredBox(color: Colors.black.withValues(alpha: 0.2)),
          ),

          FutureBuilder<Map<String, dynamic>>(
            future: _movesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          'No se pudo cargar el movimiento:\n${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _retryLoading,
                          child: const Text('Intenta de nuevo.'),
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (!snapshot.hasData) {
                return const Center(
                  child: Text(
                    'No se encontraron datos de este movimiento.',
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }

              final move = snapshot.data!;

              final moveType = move['type'] is Map
                  ? move['type']['name'].toString()
                  : 'Desconcido';

              final colorCard = pokemonTypeColor(moveType);

              final effectEntries = move['effect_entries'] as List? ?? [];

              final flavorEntries = move['flavor_text_entries'] as List? ?? [];

              final learnedByPokemon =
                  move['learned_by_pokemon'] as List? ?? [];

              final effect =
                  _findEntryLenguage(effectEntries, 'es') ??
                  _findEntryLenguage(effectEntries, 'en');

              final flavor =
                  _findEntryLenguage(flavorEntries, 'es') ??
                  _findEntryLenguage(flavorEntries, 'en');

              final description =
                  effect?['short_effect'] ??
                  effect?['effect'] ??
                  'Este movimiento no tiene una descripcion disponible.';

              final flavorText = flavor?['flavor_text'];

              final type = move['type'] is Map
                  ? move['type']['name'].toString()
                  : 'Desconocido';

              final damageClass = move['damage_class'] is Map
                  ? move['damage_class']['name'].toString()
                  : 'Desconcido';

              Widget sectionTitle(String label, IconData icon) {
                return Padding(
                  padding: const EdgeInsets.symmetric(vertical: 4),
                  child: Row(
                    children: [
                      Icon(icon, size: 20, color: Colors.black),
                      const SizedBox(width: 8),
                      Text(
                        label,
                        style: const TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                );
              }

              Widget statTile(String label, String value, IconData icon) {
                return Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.5),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Row(
                    children: [
                      Icon(icon, size: 20, color: Colors.black),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              label,
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              value,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      )
                    ],
                  ),
                );
              }

              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Card(
                  color: colorCard.withValues(alpha: 0.7),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _formatName(move['name'] as String),
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),

                        const SizedBox(height: 16),

                        Wrap(
                          spacing: 8,
                         runSpacing: 8,
                          children: [
                            Chip(
                              avatar: const Icon(Icons.category, size: 20),
                              label: Text(
                                'Tipo: ${_formatName(type)}',
                                style: const TextStyle(fontSize: 14),
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                            Chip(
                              avatar: const Icon(Icons.shield, size: 20),
                              label: Text(
                                'Categoria: ${_formatName(damageClass)}',
                                style: const TextStyle(fontSize: 14),
                              ),
                              visualDensity: VisualDensity.compact,
                            ),
                          ],
                        ),

                        const SizedBox(height: 24),

                        sectionTitle('Descripcion', Icons.note_outlined),

                        const SizedBox(height: 8),

                        Text(
                          description.toString(),
                          style: const TextStyle(
                            fontSize: 16, 
                            height: 1.5,
                          ),
                        ),

                        if (flavorText != null) ...[

                          const SizedBox(height: 20),

                          sectionTitle('Texto del juego', Icons.menu_book_outlined),

                          const SizedBox(height: 8),

                          Text(
                            flavorText.toString().replaceAll('\n', ' '),
                            style: const TextStyle(
                              fontSize: 16, 
                              height: 1.5,
                            ),
                          ),
                        ],

                        const SizedBox(height: 20),

                        sectionTitle('Estadisticas', Icons.bar_chart_rounded),

                        const SizedBox(height: 8),

                        GridView.count(
                          crossAxisCount: 2,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          childAspectRatio: 2,
                          children: [
                            statTile('Potencia', move['power']?.toString() ?? 'No aplica', Icons.flash_on),
                            statTile('Precision', move['accuracy']?.toString() ?? 'No aplica', Icons.gps_fixed),
                            statTile('PP', move['pp']?.toString() ?? 'No disponible', Icons.replay_rounded),
                            statTile('Prioridad', move['priority']?.toString() ?? '0', Icons.low_priority),
                          ],
                        ),

                        const SizedBox(height: 20),

                        sectionTitle(
                          'Pokemon que puede aprenderlo (${learnedByPokemon.length})', 
                          Icons.catching_pokemon
                        ),

                        const SizedBox(height: 8),

                        if (learnedByPokemon.isEmpty)
                          const Text(
                            'No hay Pokémon que puedan aprender este movimiento.',
                            style: TextStyle(fontSize: 16),
                          )
                        else
                          Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              for (final entry in learnedByPokemon.whereType<Map>())
                                if (entry['name'] is String)
                                  Chip(
                                    avatar: const Icon(Icons.catching_pokemon, size: 20),
                                    label: Text(
                                      _formatName(entry['name'] as String),
                                      style: const TextStyle(fontSize: 14),
                                    ),
                                    backgroundColor: Colors.white.withValues(alpha: 0.5),
                                    side: BorderSide.none,
                                  ),
                            ],
                          ),

                      ],
                    ),
                  ),
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}
