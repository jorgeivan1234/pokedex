import 'package:shared_preferences/shared_preferences.dart';

class FavoritosService {
  static const _key = 'pokemon_favoritos';

  static Future<List<String>> obtenerNombres() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getStringList(_key) ?? <String>[];
  }

  static Future<bool> esFavorito(String nombre) async {
    final nombres = await obtenerNombres();
    return nombres.contains(nombre.toLowerCase());
  }

  static Future<bool> alternar(String nombre) async {
    final prefs = await SharedPreferences.getInstance();
    final nombres = prefs.getStringList(_key) ?? <String>[];
    final nombreNormalizado = nombre.toLowerCase();
    final esFavorito = nombres.contains(nombreNormalizado);

    if (esFavorito) {
      nombres.remove(nombreNormalizado);
    } else {
      nombres.add(nombreNormalizado);
    }

    await prefs.setStringList(_key, nombres);
    return !esFavorito;
  }
}
