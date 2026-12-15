import 'package:flutter/material.dart';
import 'package:pokedex/shared/infraestructure/service/poke_api_service.dart';
import '../shared/widget/widget.dart';

class AbilitiesScreen extends StatefulWidget {

  final Map<String, dynamic> ability;

  const AbilitiesScreen({
    super.key,
    required this.ability,
  });

  @override
  State<AbilitiesScreen> createState() => _AbilitiesScreenState();
}

class _AbilitiesScreenState extends State<AbilitiesScreen> {

  late Future<Map<String, dynamic>> _abilityFuture;

  @override
  void initState() {
    super.initState();
    _loadAbility();
  }

  void _loadAbility() {
    _abilityFuture = obtenerHabilidadPorUrl(
      widget.ability['url'] as String
    );
  }

  void _retryLoading() {
    setState(_loadAbility);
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
    String lenguage
  ) {
    for (final entry in entries.whereType<Map>()) {
      final entryLenguage = entry['language'];

      if (entryLenguage is Map && entryLenguage ['name'] == lenguage) {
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
        backgroundColor: Color(0xFF1769AA),
        foregroundColor: Colors.white,
        //llama el nombre del pokemon para el titulo desde la api
        title: Text(
          _formatName(widget.ability['name'] as String)
        ),
        centerTitle: true,
        elevation: 0,
      ),
      //trae el widget de podexnavigatio
      bottomNavigationBar: PokedexNavigationBar(
        currentIndex: 0,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/down_bicicle.gif',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                return const ColoredBox(color: Colors.blue);
              },
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Colors.black.withOpacity(0.4),
                    Colors.black.withOpacity(0.4),
                  ],
                ),
              ),
            ),
          ),

          FutureBuilder<Map<String, dynamic>>(
            future: _abilityFuture, 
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
                          'No se pudo cargar la habilidad:\n${snapshot.error}',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: Colors.white),
                        ),
                        const SizedBox(height: 12),
                        FilledButton(
                          onPressed: _retryLoading,
                          child: const Text('Intenta de nuevo.')
                        ),
                      ],
                    ),
                  ),
                );
              }

              if (!snapshot.hasData) {
                return const Center(
                  child: Text(
                    'No se encontraron datos de esta habilidad.',
                    style: TextStyle(color: Colors.white),
                  ),
                );
              }

              final ability = snapshot.data!;

              final effectEntries = ability['effect_entries'] as List? ?? [];

              final flavorEntries = ability['flavor_text_entries'] as List? ?? [];
              
              final pokemonEntries = ability['pokemon'] as List? ?? [];

              final spanishEffect = _findEntryLenguage(effectEntries, 'es');

              final englishEffect = _findEntryLenguage(effectEntries, 'en');

              final spanishFlavor = _findEntryLenguage(flavorEntries, 'es');
                            
              final englishFlavor = _findEntryLenguage(flavorEntries, 'en');

              final description = spanishEffect?['effect'] ?? 
                                  englishEffect?['effect'] ?? 
                                 'Esta habilidad no tiene una descripcion disponible.';

              final flavorText = spanishFlavor?['flavor_text'] ?? englishFlavor?['flavor_text'];

              //whidget scroll con el fin de que no se desborden los pixeles
              return SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Colors.black.withOpacity(0.4),
                            Colors.black.withOpacity(0.4),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.5),
                            blurRadius: 8,
                            offset: const Offset(0, 4),
                          ),
                        ],
                      ),

                      child: Row(
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor: Colors.white.withOpacity(0.2),
                            child: Icon(
                              Icons.psychology_outlined,
                              size: 48,
                              color: Colors.white,
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Habilidad Pokemon',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 1.2,
                                  ),
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  _formatName(widget.ability['name'] as String),
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ), 
                          ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 16),
                
                  _infoCard(
                    icon: Icons.description_outlined,
                    title: 'Descripción',
                    child: Text(
                      description.toString(),
                      style: const TextStyle(
                        fontSize: 16, 
                        height: 1.5
                      ),
                    ),
                  ),

                  if (flavorText != null)
                    _infoCard(
                      icon: Icons.text_snippet_outlined,
                      title: 'Texto del juego',
                      child: Text(
                        flavorText.toString().replaceAll('\n', ' '),
                        style: const TextStyle(
                          fontSize: 16,
                          height: 1.5,
                        ),
                      ),
                    ),

                  const SizedBox(height: 16),

                  _infoCard(
                    icon: Icons.catching_pokemon_outlined,
                    title: 'Pokemon con esta habilidad: ${pokemonEntries.length}',
                    child: Column(
                      children: [
                        Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            'Pokemon con esta habilidad: ${pokemonEntries.length}',
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            ),
                          ),
                        ),

                        const SizedBox(height: 8),

                        for (final entry in pokemonEntries.whereType<Map>())
                          if (entry['pokemon'] is Map && entry['pokemon']['name'] is String)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: CircleAvatar(
                                backgroundColor: Colors.blue,
                                child: Icon(
                                  entry['is_hidden'] == true
                                      ? Icons.visibility_off
                                      :Icons.catching_pokemon,
                                  color: Colors.white,
                                ),
                              ),
                              title: Text(
                                _formatName(
                                  entry['pokemon']['name'] as String,
                                ),
                              ),

                              subtitle: entry['is_hidden'] == true
                                              ? const Text('Habilidad oculta')
                                              : null

                            ),
                      ],
                    ),
                  ),
                ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}


Widget _infoCard({
  required IconData icon,
  required String title,
  required Widget child,
}) {
  return Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: Colors.white.withValues(alpha: 0.9),
      borderRadius: BorderRadius.circular(16),
      boxShadow: [
        BoxShadow(
          color: Colors.black.withOpacity(0.5),
          blurRadius: 10,
          offset: const Offset(0, 4),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.blue.withOpacity(0.1),
              child: Icon(icon, color: Colors.blue.shade700),
            ),
            const SizedBox(width: 12),
            Text(
              title,
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        child,
      ],
    ),
  );
}