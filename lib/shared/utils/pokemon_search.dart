const pokemonTypeLabels = <String, String>{
  'normal': 'Normal',
  'fire': 'Fuego',
  'water': 'Agua',
  'electric': 'Eléctrico',
  'grass': 'Planta',
  'ice': 'Hielo',
  'fighting': 'Lucha',
  'poison': 'Veneno',
  'ground': 'Tierra',
  'flying': 'Volador',
  'psychic': 'Psíquico',
  'bug': 'Bicho',
  'rock': 'Roca',
  'ghost': 'Fantasma',
  'dragon': 'Dragón',
  'dark': 'Siniestro',
  'steel': 'Acero',
  'fairy': 'Hada'
};


List<Map<String, dynamic>> filterPokemon(
    List<Map<String, dynamic>> pokemon, {
    String? type,
    String query = '',
  }) {

    final normalizedQuery = query.trim().toLowerCase();

    return pokemon.where((item) {
      final name = item['name']?.toString().toLowerCase() ?? '';
      final number = item['id']?.toString() ?? '';

      final matchesQuery = normalizedQuery.isEmpty ||
          name.contains(normalizedQuery) ||
          number.contains(normalizedQuery);

      final rawTypes = item['types'];
      final matchesType = type == null ||
          (rawTypes is List &&
              rawTypes.whereType<Map>().any((entry) {
                final typeData = entry['type'];
                return typeData is Map && typeData['name'] == type;
              }));

              return matchesQuery && matchesType;
    }).toList();
  }