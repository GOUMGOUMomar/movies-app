import 'package:flutter/material.dart';
import 'package:movie_database/objet/utilisateur.dart';

class AfficherProfil extends StatefulWidget {
  const AfficherProfil({super.key});

  @override
  _AfficherProfilState createState() => _AfficherProfilState();
}

class _AfficherProfilState extends State<AfficherProfil> {
  Utilisateur? _utilisateur;

  @override
  void initState() {
    super.initState();
    _getUserSession();
  }

  // Récuperer les info de l'utilisateur pour les afficher
  Future<void> _getUserSession() async {
    Utilisateur? utilisateur = await Utilisateur.getUserSession();
    setState(() {
      _utilisateur = utilisateur;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profil Utilisateur'),
        backgroundColor: const Color.fromARGB(255, 18, 113, 160),
      ),
      body: Padding(
        padding: const EdgeInsets.all(30),
        child: _utilisateur == null
            ? const Center(child: CircularProgressIndicator())
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 30),
                  const Text('Profil Utilisateur',
                      style: TextStyle(fontSize: 40)),
                  const SizedBox(height: 30),
                  Text('Pseudo : ${_utilisateur?.username}',
                      style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 30),
                  Text('Email : ${_utilisateur?.email}',
                      style: const TextStyle(fontSize: 20)),
                  const SizedBox(height: 30),
                  const Text('Mot de pass : ***',
                      style: TextStyle(fontSize: 20)),
                  const SizedBox(height: 30),
                  Text('Age : ${_utilisateur?.age}',
                      style: const TextStyle(fontSize: 20)),
                ],
              ),
      ),
    );
  }
}
