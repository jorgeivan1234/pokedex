import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:pokedex/shared/infraestructure/service/services.dart';

import '../shared/widget/widget.dart';

class AbilitieListScreen extends StatefulWidget {

  final int generation;

  const AbilitieListScreen({
    super.key, 
    required this.generation
  });

  @override
  State<AbilitieListScreen> createState() => _AbilitieListScreenState();
}

class _AbilitieListScreenState extends State<AbilitieListScreen> {

  late final Future<List<Map<String, dynamic>>> abilities;
  String searchText = '';
// abilities = obtenerHabilidadesPorGeneracion(widget.generation);
  @override
  void initState() {
    super.initState();
    abilities = obtenerHabilidadPorGeneracion(widget.generation);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista de Habilidades'),
        backgroundColor: const Color(0xFF1769AA),
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        titleTextStyle: TextStyle(
          color: Colors.black,
          fontSize: 25,
        ),
      ),
      //trae el widget de podexnavigatioa
      bottomNavigationBar: PokedexNavigationBar(
        currentIndex: 0,
      ),
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              'assets/images/charmander_pidgey.jpg',
              fit: BoxFit.cover,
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
          FutureBuilder<List<Map<String,dynamic>>>(
            future: abilities,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child:  CircularProgressIndicator()
                );
              }

              if (snapshot.hasError || !snapshot.hasData) {
                return Center(
                  child: Text(
                    'No se puede cargar la lista de habilidades.',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                    ),
                  ),
                );
              }

              final filteredAbilities = snapshot.data!.where((ability) {
                final name = ability['name'];
                return name is String &&
                    name.toLowerCase().contains(searchText.toLowerCase());
              }).toList();

              return Column(
                children: [
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: TextField(
                      style: const TextStyle(color: Colors.black),
                      decoration: InputDecoration(
                        labelText: 'Buscar habilidad',
                        labelStyle: TextStyle(
                          color: Colors.white
                        ),
                        prefixIcon: Icon(Icons.search),
                        prefixIconColor: Colors.white,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: BorderSide.none,
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(16),
                          borderSide: const BorderSide(
                            color: Color(0xFF64B5F6),
                            width: 2,
                          ),
                        ),
                        filled: true,
                        fillColor: Colors.white,
                      ),
                      onChanged: (value) {
                        setState(() {
                          searchText = value;
                        });
                      },
                    ),
                  ),
                  Expanded(
                    child: filteredAbilities.isEmpty 
                    ? Center(
                      child: Container(
                        margin: const EdgeInsets.all(16),
                        padding: const EdgeInsets.all(16),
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
                        child: const Text(
                          'Esta Generacion no implemento Habilidades (Hasta los remakes).',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 20,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                    : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                      itemCount: filteredAbilities.length,
                      separatorBuilder: (context, index) => const SizedBox(height: 8),
                      itemBuilder: (context, index) {
                        final ability = filteredAbilities[index];
                        return Card(
                          margin: EdgeInsets.zero,
                          elevation: 2,
                          clipBehavior: Clip.antiAlias,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, 
                              vertical: 8
                            ),
                            leading: CircleAvatar(
                              backgroundColor: Color(0xFFE3F2FD),
                              child: Icon(
                                Icons.psychology, 
                                color: Color(0xFF1769AA),
                              ),
                            ),
                            title: Text(
                              _formatName(ability['name'] as String),
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            trailing: const Icon(Icons.chevron_right),
                            onTap: () => context.push(
                              '/abilities',
                              extra: ability
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              );
            },
          ),
        ]
      )
    );
  }

  String _formatName(String name) {
    final formatted = name.replaceAll('-', ' ');
    return formatted.isEmpty
      ? formatted
      : '${formatted[0].toUpperCase()} ${formatted.substring(1)}';
  }
}