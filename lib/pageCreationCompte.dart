import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:movie_database/objet/utilisateur.dart';

class PageCreationCompte extends StatelessWidget {
  const PageCreationCompte({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Entrez vos informations'),
        backgroundColor: const Color.fromARGB(255, 18, 113, 160),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.go('/'); // Retour à la page d'accueil
          },
        ),
      ),
      body: const Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PageCreationCompteExtend(),
            ],
          ),
        ),
      ),
    );
  }
}

class PageCreationCompteExtend extends StatefulWidget {
  const PageCreationCompteExtend({super.key});

  @override
  State<PageCreationCompteExtend> createState() => _PageCreationCompteExtend();
}

class _PageCreationCompteExtend extends State<PageCreationCompteExtend> {
  final _formKey = GlobalKey<FormState>();

  // Contrôleurs pour chaque champ
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _mdpController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();

  // Fonction de validation de chaque champ
  String? _valide(String? str) {
    if (str == null || str.isEmpty) {
      return 'Ce champ est requis';
    }
    return null;
  }

  // Fonction pour sauvegarder l'utilisateur dans Hive
  Future<void> _saveUser(BuildContext context) async {
    try {
      final box = await Hive.openBox<Utilisateur>(
          'utilisateurs'); // Ouvre la boîte 'utilisateurs'

      // Vérifier si un utilisateur avec le même nom d'utilisateur existe déjà
      bool utilisateurExistant = box.values.any(
        (utilisateur) => utilisateur.username == _usernameController.text,
      );

      if (utilisateurExistant) {
        // Afficher une alerte si le nom d'utilisateur est déjà utilisé
        showDialog(
          context: context,
          builder: (BuildContext context) {
            return AlertDialog(
              title: Text('Erreur'),
              content: const Text(
                  'Le nom d\'utilisateur est déjà utilisé. Veuillez en choisir un autre.'),
              actions: <Widget>[
                TextButton(
                  onPressed: () {
                    Navigator.of(context).pop();
                  },
                  child: const Text('OK'),
                ),
              ],
            );
          },
        );
        return; // Arrêter l'ajout de l'utilisateur
      }

      // Créer un objet Utilisateur à partir des données du formulaire
      final utilisateur = Utilisateur(
        id: DateTime.now()
            .millisecondsSinceEpoch, // Utilisation de l'heure actuelle comme ID unique
        username: _usernameController.text,
        email: _emailController.text,
        mdp: Utilisateur.crypterMdp(_mdpController.text),
        age: int.parse(_ageController.text),
      );

      // Sauvegarder l'utilisateur dans la boîte
      await box.add(utilisateur);
      await utilisateur.saveUserSession(utilisateur);
      context.go('/home');
    } catch (e) {
      print('Erreur lors de l\'enregistrement de l\'utilisateur : $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(20.0),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize
              .min, // Empêche la Column de prendre tout l'espace vertical
          children: <Widget>[
            // Champ texte pour l'ID utilisateur
            TextFormField(
              controller: _usernameController,
              decoration: const InputDecoration(
                hintText: 'Nom d\'utilisateur',
              ),
              validator: _valide,
            ),
            const SizedBox(height: 16),
            // Champ texte pour l'email
            TextFormField(
              controller: _emailController,
              decoration: const InputDecoration(
                hintText: 'Email',
              ),
              validator: _valide,
            ),
            const SizedBox(height: 16),
            // Champ texte pour le mot de passe
            TextFormField(
              controller: _mdpController,
              decoration: const InputDecoration(
                hintText: 'Mot de passe',
              ),
              obscureText: true,
              validator: _valide,
            ),
            const SizedBox(height: 16),
            // Champ texte pour l'âge
            TextFormField(
              controller: _ageController,
              decoration: const InputDecoration(
                hintText: 'Âge',
              ),
              keyboardType: TextInputType.number,
              validator: _valide,
            ),
            const SizedBox(height: 30), // Espacement avant le bouton
            ElevatedButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  // Si la validation passe, vous pouvez soumettre les données ou naviguer
                  // Par exemple, vous pouvez enregistrer l'utilisateur dans la base de données
                  // Et naviguer vers une autre page
                  _saveUser(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(
                        content: Text('Création du compte en cours...')),
                  );
                }
              },
              child: const Text('Créer un Compte'),
            ),
          ],
        ),
      ),
    );
  }
}
