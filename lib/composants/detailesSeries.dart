import 'package:flutter/material.dart';
import 'package:movie_database/composants/vueButton.dart';
import 'package:movie_database/objet/serie.dart';
import 'package:movie_database/api/api_service.dart';
import 'package:movie_database/services/noter.dart';
import 'package:movie_database/services/suiviEpisodes.dart';

class DetailSeriePage extends StatefulWidget {
  final Serie serie;

  const DetailSeriePage({super.key, required this.serie});

  @override
  State<DetailSeriePage> createState() => _DetailSeriePageState();
}

class _DetailSeriePageState extends State<DetailSeriePage> {
  late Future<List<Map<String, String>>> acteursFuture;
  late Future<List<String>> critiques;
  late Future<List<String>> genres;
  late Future<int> session;
  late Future<Map<String, dynamic>> episodes;
  final SuiviepisodesService suiviepisodesService = SuiviepisodesService();
  final NoterService noterService = NoterService();
  late double note;
  Set<int> episodesVueIds = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _chargerContenus();
  }

  Future<void> _chargerContenus() async {
    acteursFuture = fetchActeurs(widget.serie.id, 'tv');
    critiques = fetchCritiques(widget.serie.id, 'tv');
    genres = fetchGenres(widget.serie.id, 'tv');
    session = fetchSeasons(widget.serie.id);
    _chargerEpidsodesVue();
    await _getNote();
    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _getNote() async {
    note = await noterService.recupererNoteSerie(widget.serie.id) ?? 0.0;
  }

  Future<void> _sendUserRating(int serieId, double rating) async {
    try {
      // Créer une session de type invité
      String? sessionId = await getGuestSessionId();
      int status = 404;
      sessionId ??= await createGuestSession();

      if (sessionId != null) {
        status = await sendUserRating(serieId, 'tv', rating, sessionId);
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

  // Charger les favoris depuis le service au démarrage
  void _chargerEpidsodesVue() async {
    final favoris =
        await suiviepisodesService.obtenirEpisodesVusPourSerie(widget.serie.id);
    setState(() {
      episodesVueIds = favoris.toSet();
    });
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

  // Fonction pour afficher les épisodes de la saison
  void _showEpisodesDialog(int seasonNumber) {
    showDialog(
      context: context,
      builder: (context) {
        return FutureBuilder<List<Map<String, dynamic>>>(
          future: fetchEpisodes(widget.serie.id, seasonNumber),
          builder: (context, snapshot) {
            // Affichage de Circular de progress pendant le chargement des données
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const Center(child: CircularProgressIndicator());
            }
            if (snapshot.hasError) {
              return AlertDialog(
                title: const Text('Erreur'),
                content: const Text('Impossible de charger les épisodes.'),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Fermer'),
                  ),
                ],
              );
            }

            // Vérification si des épisodes sont présents
            if (snapshot.hasData && snapshot.data!.isNotEmpty) {
              final episodes = snapshot.data!;
              return AlertDialog(
                title: Text('Épisodes de la saison $seasonNumber'),
                content: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: episodes.map((episode) {
                      final episodeId = episode['id'] as int;
                      final episodeName = episode['name'] as String;
                      final airDate = episode['air_date'] ?? 'Inconnue';
                      return ListTile(
                        title: Text(episodeName),
                        subtitle: Text('Date de diffusion: $airDate'),
                        trailing: ViewedButton(
                          episodeId: episodeId,
                          isSeenNotifier:
                              ValueNotifier(episodesVueIds.contains(episodeId)),
                          onToggle: (isSeen) async {
                            setState(() {
                              if (isSeen) {
                                suiviepisodesService.marquerEpisodeCommeVu(
                                    episodeId, widget.serie.id);
                                episodesVueIds.add(episodeId);
                              } else {
                                suiviepisodesService
                                    .retirerEpisodeSuivi(episodeId);
                                episodesVueIds.remove(episodeId);
                              }
                            });
                          },
                        ),
                      );
                    }).toList(),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Fermer'),
                  ),
                ],
              );
            }

            // Si aucun épisode n'est trouvé
            return AlertDialog(
              title: const Text('Aucun épisode trouvé'),
              content:
                  const Text('Il n\'y a pas d\'épisodes pour cette saison.'),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Fermer'),
                ),
              ],
            );
          },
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
      appBar: AppBar(title: Text(widget.serie.titre)),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (widget.serie.poster.isNotEmpty)
              Center(
                child: Image.network(
                  widget.serie.poster,
                  height: 300,
                  fit: BoxFit.cover,
                ),
              ),
            const SizedBox(height: 16),
            Text(
              widget.serie.titre,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            Text(
              'Date de sortie : ${widget.serie.dateSortie}',
              style: const TextStyle(fontSize: 16, fontStyle: FontStyle.italic),
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Popularité : ${widget.serie.popularite.toStringAsFixed(1)}',
                  style: const TextStyle(fontSize: 16),
                ),
                Text(
                  'Note : ${widget.serie.note.toStringAsFixed(1)} / 10',
                  style: const TextStyle(fontSize: 16),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const Text(
              'Synopsis :',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 5),
            Text(
              widget.serie.description,
              style: const TextStyle(fontSize: 16),
            ),
            const SizedBox(height: 20),
            const Text(
              'Saisons :',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 10),
            FutureBuilder<int>(
              future: session,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snapshot.hasError) {
                  return const Text(
                    'Erreur lors du chargement des saisons.',
                    style: TextStyle(fontSize: 16, color: Colors.red),
                  );
                }
                if (snapshot.hasData && snapshot.data! > 0) {
                  final seasonCount = snapshot.data!;
                  return SizedBox(
                    height: 150, // Ajustez la hauteur selon votre besoin
                    child: ListView.builder(
                      scrollDirection: Axis.horizontal,
                      itemCount: seasonCount,
                      itemBuilder: (context, index) {
                        return GestureDetector(
                          onTap: () {
                            _showEpisodesDialog(index + 1);
                          },
                          child: Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: Column(
                              children: [
                                CircleAvatar(
                                  backgroundColor: const Color.fromARGB(
                                      255,
                                      248,
                                      187,
                                      210), // Couleur de fond de l'avatar
                                  child: Text(
                                    (index + 1).toString(),
                                    style: const TextStyle(
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                      color: Colors.white,
                                    ),
                                  ),
                                  radius: 40, // Ajustez le rayon de l'avatar
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Saison ${index + 1}',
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
                  'Aucune saison disponible.',
                  style: TextStyle(fontSize: 16),
                );
              },
            ),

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
                noterService.ajouterNoteSerie(value, widget.serie.id);
              },
            ),

            const SizedBox(height: 10),
            ElevatedButton(
              onPressed: () {
                _sendUserRating(widget.serie.id, note);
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
