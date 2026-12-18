//estoy prometiendo demasiado para lo poco que llevo
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

class DrawerScreen extends StatelessWidget {
  const DrawerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    //crea el drawer
    return Drawer(      
      //en el crea una lista
      child: Stack(
        children: [
          SizedBox.expand(
            child: Image.asset(
              'assets/images/may.gif',
              fit: BoxFit.cover
            ),
          ),
          SizedBox.expand(
            child: Container(
              color: Colors.black.withValues(alpha: 0.3),
            ),
          ),
          ListView(
            children: [
              DrawerHeader(
                decoration: BoxDecoration(color: Colors.red),
                child: Align(
                  alignment: Alignment.bottomLeft,
                  child: Text(
                    'Pokedex',
                    style: TextStyle(
                      color: Colors.black,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
              //boton a inicio o home
              ListTile(
                leading: const Icon(Icons.catching_pokemon_outlined),
                title: const Text('Inicio'),
                textColor: Colors.white,
                iconColor: Colors.white,
                onTap: () => context.go('/home'),
              ),

              ListTile(
                leading: const Icon(Icons.person),
                title: const Text('Perfil'),
                textColor: Colors.white,
                iconColor: Colors.white,
                onTap: () => context.go('/perfil'),
              ),

              //Generacional
              ListTile(
                leading: const Icon(Icons.map_outlined),
                title: const Text('Generaciones'),
                textColor: Colors.white,
                iconColor: Colors.white,
                onTap: () => context.go('/generation'),
              ),

              ListTile(
                leading: const Icon(Icons.newspaper),
                title: const Text('Noticias'),
                textColor: Colors.white,
                iconColor: Colors.white,
                onTap: () => context.go('/noticias'),
              ),

              ListTile(
                leading: const Icon(Icons.gamepad_outlined),
                title: const Text('Juegos'),
                textColor: Colors.white,
                iconColor: Colors.white,
                onTap: () => context.go('/juego'),
              ),

              ListTile(
                leading: const Icon(Icons.class_outlined),
                title: const Text('Tabla de tipos'),
                textColor: Colors.white,
                iconColor: Colors.white,
                onTap: () => context.go('/table_type'),
              ),

              ListTile(
                leading: const Icon(Icons.present_to_all),
                title: const Text(
                  'estrategias',
                  style: TextStyle(
                    fontSize: 12, 
                    fontStyle: FontStyle.normal,
                    color: Colors.white
                  ),
                ),
                subtitle: const Text(
                  'Proximamente',
                  style: TextStyle(
                    fontSize: 12, 
                    fontStyle: FontStyle.normal,
                    color: Colors.white
                  )
                ),
                enabled: false,
                textColor: Colors.white,
                iconColor: Colors.white,
                // onTap: () => context.go('/strategy'),
              ),

              ListTile(
                leading: const Icon(Icons.data_object),
                title: const Text(
                  'Objetos',
                  style: TextStyle(
                    fontSize: 12, 
                    fontStyle: FontStyle.normal,
                    color: Colors.white
                  )
                ),
                subtitle: const Text(
                  'Proximamente',
                  style: TextStyle(
                    fontSize: 12, 
                    fontStyle: FontStyle.normal,
                    color: Colors.white
                  )
                ),
                enabled: false,
                textColor: Colors.white,
                iconColor: Colors.white,
                // onTap: () => context.go('/items'),
              ),

              ListTile(
                leading: const Icon(Icons.move_down),
                title: const Text('Movimientos'),
                textColor: Colors.white,
                iconColor: Colors.white,
                onTap: () => context.go('/generation'),
                subtitle: const Text('Elige de una generacion'),
              ),

              ListTile(
                leading: const Icon(Icons.settings),
                title: const Text('Configuracion'),
                textColor: Colors.white,
                iconColor: Colors.white,
                onTap: () => context.go('/config'),
              ),

              Padding(
                padding: EdgeInsets.symmetric(horizontal: 20),
                child: FilledButton(
                  onPressed:(){
                    context.go('/login');
                  },
                  child: Text('Cerrar sesion'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}