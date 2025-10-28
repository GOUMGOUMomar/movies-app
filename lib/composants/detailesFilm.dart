import 'package:flutter/material.dart';
import 'package:movie_database/objet/film.dart';
import 'package:movie_database/api/api_service.dart';
import 'package:movie_database/services/noter.dart';

class DetailFilmPage extends StatefulWidget {
  final Film film;

  const DetailFilmPage({super.key, required this.film});

  @override
  State<DetailFilmPage> createState() => _DetailFilmPageState();
}

class _DetailFilmPageState extends State<DetailFilmPage> {
  late Future<List<Map<String, String>>> acteursFuture;
  late Future<List<String>> critiques;
  late Future<List<String>> genres;
  final NoterService noterService = NoterService();
  late double note;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _chargerContenus();
  }

  Future<void> _chargerContenus() async {
    acteursFuture = fetchActeurs(widget.film.id, 'movie');
    critiques = fetchCritiques(widget.film.id, 'movie');
    genres = fetchGenres(widget.film.id, 'movie');
    await _getNote();
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _getNote() async {
    note = await noterService.recupererNoteFilm(widget.film.id) ?? 0.0;
  }

  Future<void> _sendUserRating(int serieId, double rating) async {
    try {
      // Créer une session de type invité
      String? sessionId = await getGuestSessionId();
      int status = 404;
      sessionId ??= await createGuestSession();

      if (sessionId != null) {
        status = await sendUserRating(serieId, 'movie', rating, sessionId);
      }

      // Envoyer la note
      if (status == 201) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Votre note a été enregistrée')),
        );
      } else {
        throw Exception('Erreur lors de l\'envoi de la note');
      }
    } catch (e) {
      print('Erreur : $e');
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Erreur lors de l\'enregistrement de la note')),
      );
    }
  }

  void _showActorDetails(Map<String, String> acteur) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(acteur['name']!),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Image.network(acteur['imageUrl']!),
                const SizedBox(height: 10),
                Text('Biographie: ${acteur['biography']}'),
                const SizedBox(height: 5),
                Text('Lieu de naissance: ${acteur['birthPlace']}'),
                const SizedBox(height: 5),
                Text('Date de naissance: ${acteur['birthday']}'),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop();
              },
              child: const Text('Fermer'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }
    return Scaffold(
      appBar: AppBar(title: Text(widget.film.titre)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.film.poster.isNotEmpty)
              Center(
                child: Image.network(
                  widget.film.poster,
                  height: 300,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            // Titre
            Text(
              widget.film.titre,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            // Date de sortie
            Text(
              'Date de sortie : ${widget.film.dateSortie}',
              style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 10),
            // Popularité et note
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Popularité : ${widget.film.popularite.toStringAsFixed(1)}',
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  'Note : ${widget.film.note.toStringAsFixed(1)} / 10',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 20),
            // Description
            const Text(
              'Synopsis :',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              widget.film.description,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            // Acteurs principaux
            const Text(
              'Acteurs principaux :',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            FutureBuilder<List<Map<String, String>>>(
              future: acteursFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return const Text(
                    'Erreur lors du chargement des acteurs.',
                    style: TextStyle(fontSize: 16, color: Colors.red),
                  );
                }
                if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                  final acteurs = snapshot.data!;
                  return SizedBox(
                    height: 150,
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: acteurs.length,
                      itemBuilder: (context, index) {
                        final acteur = acteurs[index];
                        return GestureDetector(
                          onTap: () => _showActorDetails(acteur),
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  backgroundImage:
                                      NetworkImage(acteur['imageUrl']!),
                                  radius: 40,
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  acteur['name']!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(fontSize: 14),
                                ),
                              ],
                            ),
                          ),
                        );
                      },
                    ),
                  );
                }
                return const Text(
                  'Aucun acteur trouvé.',
                  style: TextStyle(fontSize: 16),
                );
              },
            ),
            const SizedBox(height: 20),
            // Note de l'utilisateur
            const Text(
              'Votre note :',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            Slider(
              value: note,
              min: 0,
              max: 10,
              divisions: 10,
              label: note.toStringAsFixed(
                  1), // Utiliser la variable note pour l'affichage du label
              onChanged: (double value) {
                setState(() {
                  note = value; // Met à jour la valeur du slider
                });
                noterService.ajouterNoteFilm(value, widget.film.id);
              },
            ),
            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                _sendUserRating(widget.film.id, note);
              },
              child: const Text('Envoyer votre note'),
            ),
            const SizedBox(height: 20),
            // Genres
            const Text(
              'Genres :',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            FutureBuilder<List<String>>(
              future: genres,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const CircularProgressIndicator();
                }
                if (snapshot.hasError) {
                  return const Text(
                    'Erreur lors du chargement des genres.',
                    style: TextStyle(fontSize: 16, color: Colors.red),
                  );
                }
                if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                  final genresList = snapshot.data!;
                  return Text(
                    genresList.join(', '),
                    style: const TextStyle(fontSize: 16),
                  );
                }
                return const Text(
                  'Aucun genre disponible.',
                  style: TextStyle(fontSize: 16),
                );
              },
            ),

            const SizedBox(height: 20),
            // Critiques
            const Text(
              'Critiques :',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            FutureBuilder<List<String>>(
              future: critiques,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return const Text(
                    'Erreur lors du chargement des critiques.',
                    style: TextStyle(fontSize: 16, color: Colors.red),
                  );
                }
                if (snapshot.hasData && snapshot.data!.isNotEmpty) {
                  final critiquesList = snapshot.data!;
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: critiquesList.map((critique) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 8.0),
                        child: Text(
                          critique,
                          style: const TextStyle(fontSize: 16),
                        ),
                      );
                    }).toList(),
                  );
                }
                return const Text(
                  'Aucune critique disponible pour le moment.',
                  style: TextStyle(fontSize: 16),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
