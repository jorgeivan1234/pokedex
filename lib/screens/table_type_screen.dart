import 'package:flutter/material.dart';
import 'package:pokedex/shared/widget/widget.dart';

import '../shared/infraestructure/service/services.dart';
import '../shared/utils/pokemon_type_color.dart';

class TableTypeScreen extends StatefulWidget {
  const TableTypeScreen({super.key});

  @override
  State<TableTypeScreen> createState() => _TableTypeScreenState();
}

class _TableTypeScreenState extends State<TableTypeScreen> {
  static const _types = [
    'normal',
    'fire',
    'water',
    'grass',
    'fighting',
    'flying',
    'poison',
    'ground',
    'electric',
    'ice',
    'psychic',
    'bug',
    'rock',
    'ghost',
    'dragon',
    'dark',
    'steel',
    'fairy',
  ];

  static const _typeLabels = <String, String>{
    'normal': 'Normal',
    'fire': 'Fuego',
    'water': 'Agua',
    'grass': 'Planta',
    'fighting': 'Lucha',
    'flying': 'Volador',
    'poison': 'Veneno',
    'ground': 'Tierra',
    'electric': 'Eléctrico',
    'ice': 'Hielo',
    'psychic': 'Psíquico',
    'bug': 'Bicho',
    'rock': 'Roca',
    'ghost': 'Fantasma',
    'dragon': 'Dragón',
    'dark': 'Siniestro',
    'steel': 'Acero',
    'fairy': 'Hada',
  };

  String _selectedType = 'fire';
  late Future<Map<String, dynamic>> _relations;

  @override
  void initState() {
    super.initState();
    _relations = obtenerRelacionTipos(_selectedType);
  }

  void _selectType(String type) {
    if (type == _selectedType) return;

    setState(() {
      _selectedType = type;
      _relations = obtenerRelacionTipos(type);
    });
  }

  void _retryLoading() {
    setState(() {
      _relations = obtenerRelacionTipos(_selectedType);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tabla de tipos',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        backgroundColor: const Color(0xFF17202B),
        foregroundColor: Colors.white,
      ),
      drawer: const DrawerScreen(),
      bottomNavigationBar: const PokedexNavigationBar(currentIndex: 0),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/arcanite_gold.gif',
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) =>
                  const ColoredBox(color: Color(0xFF17202B)),
            ),
          ),
          Positioned.fill(
            child: DecoratedBox(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [Color(0x9917202B), Color(0xCC17202B)],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                  child: Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.96),
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(
                        color: pokemonTypeColor(_selectedType)
                            .withValues(alpha: 0.5),
                      ),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.18),
                          blurRadius: 16,
                          offset: const Offset(0, 6),
                        ),
                      ],
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: pokemonTypeColor(_selectedType)
                                  .withValues(alpha: 0.14),
                              child: Icon(
                                Icons.catching_pokemon_rounded,
                                color: pokemonTypeColor(_selectedType),
                              ),
                            ),
                            const SizedBox(width: 12),
                            const Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'Explora las defensas',
                                    style: TextStyle(
                                      fontSize: 17,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 3),
                                  Text(
                                    'Elige un tipo para ver sus relaciones.',
                                    style: TextStyle(
                                      color: Colors.black54,
                                      fontSize: 12,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        DropdownButtonFormField<String>(
                          initialValue: _selectedType,
                          isExpanded: true,
                          decoration: InputDecoration(
                            labelText: 'Tipo Pokémon',
                            prefixIcon: Icon(
                              Icons.category_outlined,
                              color: pokemonTypeColor(_selectedType),
                            ),
                            filled: true,
                            fillColor: const Color(0xFFF6F7FA),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Color(0xFFE2E5EC),
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14),
                              borderSide: const BorderSide(
                                color: Color(0xFFE2E5EC),
                              ),
                            ),
                          ),
                          items: _types.map((type) {
                            return DropdownMenuItem(
                              value: type,
                              child: Text(_formatName(type)),
                            );
                          }).toList(),
                          onChanged: (type) {
                            if (type != null) _selectType(type);
                          },
                        ),
                      ],
                    ),
                  ),
                ),
                Expanded(
                  child: FutureBuilder<Map<String, dynamic>>(
                    future: _relations,
                    builder: (context, snapshot) {
                      if (snapshot.connectionState == ConnectionState.waiting) {
                        return Center(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 24,
                              vertical: 20,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.95),
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                CircularProgressIndicator(
                                  color: pokemonTypeColor(_selectedType),
                                ),
                                const SizedBox(height: 12),
                                const Text('Cargando relaciones...'),
                              ],
                            ),
                          ),
                        );
                      }

                      if (snapshot.hasError) {
                        return Center(
                          child: Container(
                            margin: const EdgeInsets.all(24),
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.cloud_off_outlined,
                                  color: Colors.red,
                                  size: 40,
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'No pudimos cargar la tabla.',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 17,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Revisa tu conexión e inténtalo de nuevo.',
                                  textAlign: TextAlign.center,
                                ),
                                const SizedBox(height: 12),
                                FilledButton.icon(
                                  onPressed: _retryLoading,
                                  icon: const Icon(Icons.refresh),
                                  label: const Text('Reintentar'),
                                ),
                              ],
                            ),
                          ),
                        );
                      }

                      if (!snapshot.hasData) {
                        return const Center(
                          child: Text('No hay relaciones disponibles.'),
                        );
                      }

                      final relations = snapshot.data!;
                      final typeColor = pokemonTypeColor(_selectedType);
                      return ListView(
                        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
                        children: [
                          Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [
                                  typeColor,
                                  typeColor.withValues(alpha: 0.78),
                                ],
                              ),
                              borderRadius: BorderRadius.circular(22),
                              boxShadow: [
                                BoxShadow(
                                  color: typeColor.withValues(alpha: 0.28),
                                  blurRadius: 14,
                                  offset: const Offset(0, 6),
                                ),
                              ],
                            ),
                            child: Row(
                              children: [
                                CircleAvatar(
                                  radius: 29,
                                  backgroundColor: Colors.white.withValues(
                                    alpha: 0.22,
                                  ),
                                  child: const Icon(
                                    Icons.shield_rounded,
                                    color: Colors.white,
                                    size: 31,
                                  ),
                                ),
                                const SizedBox(width: 14),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        'DEFENSAS DEL TIPO',
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontWeight: FontWeight.w600,
                                          fontSize: 11,
                                          letterSpacing: 1,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        _formatName(_selectedType),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 24,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(
                                  Icons.auto_awesome,
                                  color: Colors.white70,
                                ),
                              ],
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(4, 18, 4, 4),
                            child: Text(
                              'Toca un tipo para consultar sus defensas.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.9),
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                          _relationSection(
                            'Débil contra',
                            relations['double_damage_from'],
                            Colors.red,
                            Icons.warning_amber_rounded,
                            _selectType,
                          ),
                          _relationSection(
                            'Resiste',
                            relations['half_damage_from'],
                            Colors.green,
                            Icons.verified_user_outlined,
                            _selectType,
                          ),
                          _relationSection(
                            'Inmune a',
                            relations['no_damage_from'],
                            Colors.blueGrey,
                            Icons.block_outlined,
                            _selectType,
                          ),
                        ],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _relationSection(
    String title,
    dynamic data,
    Color color,
    IconData icon,
    ValueChanged<String> onTypeTap,
  ) {
    final names = data is List
        ? data
              .whereType<Map>()
              .map((item) => item['name'])
              .whereType<String>()
              .toList()
        : <String>[];

    return Card(
      elevation: 0,
      margin: const EdgeInsets.symmetric(vertical: 7),
      color: Colors.white.withValues(alpha: 0.97),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(color: Color(0xFFE8EAF0)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: 17,
                  backgroundColor: color.withValues(alpha: 0.12),
                  child: Icon(icon, color: color, size: 20),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                    ),
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '${names.length}',
                    style: TextStyle(color: color, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            if (names.isEmpty)
              const Text(
                'Ningún tipo afecta esta categoría.',
                style: TextStyle(color: Colors.black54),
              )
            else
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: names.map((name) {
                  final typeColor = pokemonTypeColor(name);

                  return ActionChip(
                    tooltip: 'Explorar ${_formatName(name)}',
                    onPressed: () => onTypeTap(name),
                    avatar: CircleAvatar(radius: 6, backgroundColor: typeColor),
                    label: Text(_formatName(name)),
                    backgroundColor: typeColor.withValues(alpha: 0.12),
                    side: BorderSide(color: typeColor.withValues(alpha: 0.4)),
                    labelStyle: const TextStyle(
                      color: Color(0xFF17202B),
                      fontWeight: FontWeight.bold,
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }

  String _formatName(String name) {
    final normalized = name.replaceAll('-', ' ').trim().toLowerCase();
    final translated = _typeLabels[normalized];
    if (translated != null) return translated;

    return normalized
        .split(' ')
        .where((word) => word.isNotEmpty)
        .map((word) => '${word[0].toUpperCase()}${word.substring(1)}')
        .join(' ');
  }
}
