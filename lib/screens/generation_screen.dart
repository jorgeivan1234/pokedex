import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../shared/widget/widget.dart';

class GenerationScreen extends StatelessWidget {

  const GenerationScreen({
    super.key
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.red,
        title: Text(
          'Generaciones',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 25,
          ),
        ),
        centerTitle: true,
      ),
      drawer: const DrawerScreen(),
      backgroundColor: Colors.blue,
      bottomNavigationBar: PokedexNavigationBar(
        currentIndex: 0,
      ),
    
      floatingActionButton: FloatingActionButton(
        child: Icon(Icons.arrow_back_ios_new_rounded),
        onPressed: () => context.go('/home'), 
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          Text(
            'Explora por region',
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.bold
            ),
          ),

          const SizedBox(height: 16),

          Text(
            'Elige una generacion para descubrir sus Pokemon y juegos.',
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              color: Colors.black,
              fontWeight: FontWeight.bold
            ),
          ),

          const SizedBox(height: 16),

          ..._generations.map(
            (generation) => _generationCard(context, generation)
          ),
        ],
      ),
    );
  }
}

class _Generation {

  const _Generation({
    required this.number, 
    required this.region, 
    required this.color,
    this.available = true
  });

  final int number;
  final String region;
  final Color color;
  final bool available;
}

const _generations = <_Generation>[
  _Generation(number: 1, region: 'Kanto', color: Color(0xFFE53935)),
  _Generation(number: 2, region: 'Johto', color: Color(0xFF1E88E5)),
  _Generation(number: 3, region: 'Hoenn', color: Color(0xFFCDDC39)),
  _Generation(number: 4, region: 'Sinnoh', color: Color(0xFF9C27B0)),
  _Generation(number: 5, region: 'Unova', color: Color(0xFF212121)),
  _Generation(number: 6, region: 'Kalos', color: Color( 0xFF4CAF50)),
  _Generation(number: 7, region: 'Alola', color: Color(0xFF00BCD4)),
  _Generation(number: 8, region: 'Galar', color: Color(0xFFFFEB3B)),  
  _Generation(number: 9, region: 'Paldea', color: Color(0xFFEF6C00)),
  _Generation(
    number: 10,
    region: 'Proximamente...',
    color: Color(0xFF9E9E9E),
    available: false,
  ),
];

Widget _generationCard(BuildContext context, _Generation generation) {
  return Card(
    margin: const EdgeInsets.only(bottom: 12),
    clipBehavior: Clip.antiAlias,
    elevation: 2,
    child: InkWell(
      onTap: generation.available
        ? () => context.push(
          '/region',
          extra: {
            'name': generation.region, 
            'generation': generation.number
          },
        )
        : null,
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            CircleAvatar(
              radius: 24,
              backgroundColor: generation.color.withValues(alpha: 0.2),
              child: Icon(
                Icons.catching_pokemon,
                color: generation.color,
                size: 24,
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Generacion ${generation.number}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(generation.region),
                ],
              ),
            ),
            Icon(
              generation.available
                ? Icons.chevron_right
                : Icons.lock_outline,
              color: Colors.black,
            ),
          ],
        ),
      ),
    ),
  );
}
