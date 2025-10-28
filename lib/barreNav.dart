import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:movie_database/accueil.dart';
import 'package:movie_database/objet/utilisateur.dart';
import 'package:movie_database/profil.dart';
import 'package:movie_database/rechercheFilm.dart';
import 'package:movie_database/rechercheSerie.dart';
import 'favoris.dart';

class MainNavigation extends StatefulWidget {
  @override
  _MainNavigationState createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  // Garde la trace de l'index sélectionné pour le BottomNavigationBar
  int _selectedIndex = 0;

  // Liste des pages pour chaque élément de navigation
  final List<Widget> _pages = [
    const AccueilPage(),
    const FavorisPage(),
    const RechercheFilm(),
    const RechercheSerie(),
    const AfficherProfil(),
  ];

  // Fonction appelée lorsque l'utilisateur clique sur un élément du BottomNavigationBar
  Future<void> _onItemTapped(int index) async {
    if (index == 5) {
      // Suppression des information de l'utilisateur connecté lors de la déconnexion
      // C'est similaire à la suppression de Session en devlopement web
      await Utilisateur.clearUserSession();
      // Redirection vers la page de connexion
      context.go('/');
    } else {
      // Mise à jour de l'index pour les autres pages
      setState(() {
        _selectedIndex = index;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(),
      body: _pages[_selectedIndex], // Affiche la page correspondante
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped, // Met à jour l'index lorsque l'utilisateur clique
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            backgroundColor: const Color.fromARGB(255, 18, 113, 160),
            label: 'Accueil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite),
            backgroundColor: const Color.fromARGB(255, 18, 113, 160),
            label: 'Favoris',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.movie),
            backgroundColor: const Color.fromARGB(255, 18, 113, 160),
            label: 'Film',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.tv),
            backgroundColor: const Color.fromARGB(255, 18, 113, 160),
            label: 'Série',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.account_circle),
            backgroundColor: const Color.fromARGB(255, 18, 113, 160),
            label: 'Profil',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.logout),
            backgroundColor: const Color.fromARGB(255, 18, 113, 160),
            label: 'Déconnexion',
          ),
        ],
      ),
    );
  }
}
