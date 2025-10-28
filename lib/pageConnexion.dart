import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:hive/hive.dart';
import 'package:movie_database/objet/utilisateur.dart';

class PageConnexion extends StatelessWidget {
  const PageConnexion({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Connexion'),
        backgroundColor: const Color.fromARGB(255, 18, 113, 160),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () {
            context.go('/'); // Bouton retour pour revenir à l'écran précédent
          },
        ),
      ),
      body: const Center(
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              PageConnexionExtend(),
            ],
          ),
        ),
      ),
    );
  }
}

class PageConnexionExtend extends StatefulWidget {
  const PageConnexionExtend({super.key});

  @override
  State<PageConnexionExtend> createState() => _PageConnexionExtend();
}

class _PageConnexionExtend extends State<PageConnexionExtend> {
  final _formKey = GlobalKey<FormState>();
  //final Map<String, String> users = {'admin': '1234'};
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _mdpController = TextEditingController();
  var _errorMessage = '';

  @override
  void initState() {
    super.initState();
    isConnected();
  }

  Future<void> isConnected() async {
    Utilisateur? utilisateur = await Utilisateur.getUserSession();
    if (utilisateur != null) {
      context.go('/home');
    }
  }

  String? _valide(String? str) {
    if (str == null || str.isEmpty) {
      return 'Entrez un champ';
    }
    return null;
  }

  _connexion() async {
    String user = _usernameController.text;
    String mdp = Utilisateur.crypterMdp(_mdpController.text);
    print(mdp);

    // Ouvrir le box 'utilisateurs' pour récupérer les utilisateurs
    var box = await Hive.openBox<Utilisateur>('utilisateurs');

    // Vérifier si l'utilisateur existe dans la base de données Hive
    Utilisateur? utilisateur;
    try {
      utilisateur = box.values.firstWhere(
        (element) => element.username == user,
      );
    } catch (e) {
      utilisateur = null; // Si aucune valeur n'est trouvée
    }

    if (utilisateur != null && utilisateur.mdp == mdp) {
      // Connexion réussie
      await utilisateur.saveUserSession(utilisateur);
      context.go('/home');
    } else {
      setState(() {
        _errorMessage = 'Nom d’utilisateur ou mot de passe incorrect';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            TextFormField(
              controller: _usernameController,
              decoration: const InputDecoration(
                hintText: 'Nom utilisateur',
              ),
              validator: _valide,
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _mdpController,
              decoration: const InputDecoration(
                hintText: 'Mot de passe',
              ),
              obscureText: true,
              validator: _valide,
            ),
            if (_errorMessage.isNotEmpty) ...[
              const SizedBox(height: 16),
              Text(
                _errorMessage,
                style: const TextStyle(color: Colors.red),
              ),
            ],
            const SizedBox(height: 30),
            ElevatedButton(
              onPressed: () {
                if (_formKey.currentState!.validate()) {
                  _connexion();
                }
              },
              child: const Text('Connexion'),
            ),
          ],
        ),
      ),
    );
  }
}
