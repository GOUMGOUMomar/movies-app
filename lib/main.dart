import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_database/config/configSerive.dart';
import 'package:movie_database/objet/utilisateur.dart';
import 'package:movie_database/pageConnexion.dart';
import 'package:movie_database/pageCreationCompte.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'barreNav.dart';

void main() async {
  //Assurer que les bindings (liaisons) de l'infrastructure Flutter sont initialisés avant d'exécuter tout autre code.
  WidgetsFlutterBinding.ensureInitialized();
  // Chargé la clé de l'API depuis le fichier de configuration
  await ConfigService.loadConfig();
  // Initialize Hive
  await Hive.initFlutter();
  // Enregistrement de l'adaptateur pour la classe Utilisateur
  Hive.registerAdapter(UtilisateurAdapter());

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  MyApp({
    super.key,
  });

  // Initialisation du GoRouter
  GoRouter router = GoRouter(
    initialLocation: '/', // Route initiale
    routes: [
      GoRoute(
        path: '/', // Route pour la page d'accueil
        builder: (context, state) => const MyHomePage(title: 'Movie Data Base'),
      ),
      GoRoute(
        path: '/connexion', // Route pour la page de connexion
        builder: (context, state) => const PageConnexion(),
      ),
      GoRoute(
        path: '/creation-compte', // Route pour la page de création de compte
        builder: (context, state) => const PageCreationCompte(),
      ),
      GoRoute(
        path: '/home', // Route pour la page de création de compte
        builder: (context, state) => MainNavigation(),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color.fromARGB(255, 0, 0, 0),
        ),
        useMaterial3: true,
      ),
      routerConfig: router, // Utilisation de GoRouter ici
      debugShowCheckedModeBanner: false,
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        backgroundColor: const Color.fromARGB(255, 18, 113, 160),
      ),
      body: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const Text(
            'Bienvenue sur Movie Data Base',
            style: TextStyle(
              color: Color.fromARGB(255, 18, 113, 160),
              fontSize: 41,
            ),
          ),
          const SizedBox(
            height: 50,
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              ElevatedButton(
                onPressed: () {
                  GoRouter.of(context)
                      .go('/connexion'); // Navigation vers la page de connexion
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 18, 113, 160),
                  foregroundColor: const Color.fromARGB(255, 255, 255, 255),
                ),
                child: const Text('Connexion'),
              ),
              const SizedBox(width: 10), // Espacement entre les boutons
              ElevatedButton(
                onPressed: () {
                  GoRouter.of(context).go(
                      '/creation-compte'); // Navigation vers la page de création de compte
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color.fromARGB(255, 18, 113, 160),
                  foregroundColor: const Color.fromARGB(255, 255, 255, 255),
                ),
                child: const Text('Créer un compte'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
