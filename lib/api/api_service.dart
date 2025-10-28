import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:movie_database/config/configSerive.dart';
import 'dart:async';
import 'package:movie_database/objet/serie.dart';
import 'package:movie_database/objet/film.dart';
import 'package:shared_preferences/shared_preferences.dart';

String? api_key = ConfigService.apiKey;

Future<List<Film>> fetchFilms(String query) async {
  query.replaceAll(' ', '-');
  final List<Film> Films = [];
  final url =
      'https://api.themoviedb.org/3/search/movie?query=$query&api_key=$api_key';
  final response = await http.get(Uri.parse(url));
  Film film;
  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonData = json.decode(response.body);
    final int totalPages = jsonData['total_pages'];
    for (int i = 1; i <= totalPages; i++) {
      final pageUrl = '$url&page=$i';
      final pageResponse = await http.get(Uri.parse(pageUrl));

      if (pageResponse.statusCode == 200) {
        final Map<String, dynamic> pageData = json.decode(pageResponse.body);

        final List<dynamic> items = pageData['results'];

        for (var item in items) {
          film = Film.fromJson(item as Map<String, dynamic>);
          Films.add(film);
        }
      } else {
        throw Exception('Erreur lors du chargement de la page $i');
      }
    }
    return Films;
  } else {
    throw Exception('Échec du chargement');
  }
}

Future<List<Serie>> fetchSeries(String query) async {
  final List<Serie> Series = [];
  final url =
      'https://api.themoviedb.org/3/search/tv?query=$query&api_key=$api_key';
  final response = await http.get(Uri.parse(url));
  String urlDetails = '';
  Serie serie;
  dynamic id;
  dynamic saisons;
  dynamic episodes;
  dynamic duree;
  if (response.statusCode == 200) {
    final Map<String, dynamic> jsonData = json.decode(response.body);
    int totalPages = jsonData['total_pages'];
    totalPages > 4 ? totalPages = 4 : totalPages;
    print(totalPages);
    for (int i = 1; i <= totalPages; i++) {
      final pageUrl = '$url&page=$i';
      final pageResponse = await http.get(Uri.parse(pageUrl));
      if (pageResponse.statusCode == 200) {
        final Map<String, dynamic> pageData = json.decode(pageResponse.body);
        final List<dynamic> items = pageData['results'];
        for (var item in items) {
          item as Map<String, dynamic>;
          id = item['id'];
          serie = Serie.fromJsonSansDetails(item);
          urlDetails =
              'https://api.themoviedb.org/3/search/tv/$id?api_key=$api_key';
          final response2 = await http.get(Uri.parse(urlDetails));
          print(item);
          if (response2.statusCode == 200) {
            final Map<String, dynamic> jsonData2 = json.decode(response2.body);
            saisons = jsonData2['saisons'];
            episodes = jsonData2['episodes'];
            duree = jsonData2['duree'];
            print(serie);
            serie.setDetails(saisons, episodes, duree);
          } else {
            serie.setDetails(0, 0, 0);
          }
          Series.add(serie);
        }
      } else {
        throw Exception('Erreur lors du chargement de la page $i');
      }
    }
    return Series;
  } else {
    throw Exception('Échec du chargement');
  }
}

Future<int> fetchSeasons(int tvShowId) async {
  final url =
      'https://api.themoviedb.org/3/tv/$tvShowId?api_key=$api_key&language=fr';
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    return data['number_of_seasons'] ?? 0;
  } else {
    throw Exception('Erreur lors de la récupération de saisons');
  }
}

Future<List<Map<String, dynamic>>> fetchEpisodes(
    int serieId, int seasonNumber) async {
  // Effectuer l'appel API pour récupérer les épisodes de la saison
  final response = await http.get(Uri.parse(
      'https://api.themoviedb.org/3/tv/$serieId/season/$seasonNumber?api_key=$api_key'));

  if (response.statusCode == 200) {
    // Récupérer la réponse JSON et extraire la liste des épisodes
    final data = json.decode(response.body);
    List<dynamic> episodesData = data['episodes'];
    return List<Map<String, dynamic>>.from(episodesData);
  } else {
    throw Exception('Erreur lors du chargement des épisodes');
  }
}

Future<List<Map<String, String>>> fetchActeurs(int id, String type) async {
  // Le type peut être 'movie' pour les films ou 'tv' pour les séries
  final url =
      'https://api.themoviedb.org/3/$type/$id/credits?api_key=$api_key&language=fr';
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    final List<dynamic> cast = data['cast'] ?? [];

    // Liste des acteurs avec leurs informations supplémentaires
    List<Map<String, String>> acteurs = [];

    for (var actor in cast.take(10)) {
      final String name = actor['name'] ?? 'Inconnu';
      final String profilePath = actor['profile_path'] ?? '';
      final String imageUrl = profilePath.isNotEmpty
          ? 'https://image.tmdb.org/t/p/w500$profilePath'
          : 'https://via.placeholder.com/150'; // Image par défaut si pas d'image

      // On va récupérer plus d'informations sur l'acteur
      final actorDetailsUrl =
          'https://api.themoviedb.org/3/person/${actor['id']}?api_key=$api_key&language=fr';
      final actorDetailsResponse = await http.get(Uri.parse(actorDetailsUrl));

      if (actorDetailsResponse.statusCode == 200) {
        final actorDetails = jsonDecode(actorDetailsResponse.body);

        final String biography =
            actorDetails['biography'] ?? 'Biographie non disponible';
        final String birthPlace =
            actorDetails['place_of_birth'] ?? 'Lieu de naissance inconnu';
        final String birthday =
            actorDetails['birthday'] ?? 'Date de naissance inconnue';

        // Ajout des informations dans la liste
        acteurs.add({
          'name': name,
          'imageUrl': imageUrl,
          'biography': biography,
          'birthPlace': birthPlace,
          'birthday': birthday,
        });
      } else {
        acteurs.add({
          'name': name,
          'imageUrl': imageUrl,
          'biography': 'Biographie non disponible',
          'birthPlace': 'Lieu de naissance inconnu',
          'birthday': 'Date de naissance inconnue',
        });
      }
    }

    return acteurs;
  } else {
    throw Exception('Erreur lors de la récupération des acteurs');
  }
}

Future<List<String>> fetchGenres(int Id, String type) async {
  final url =
      'https://api.themoviedb.org/3/$type/$Id?api_key=$api_key&language=fr';
  final response = await http.get(Uri.parse(url));

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    final List<dynamic> genres = data['genres'] ?? [];
    return genres.map<String>((genre) => genre['name'] ?? '').toList();
  } else {
    throw Exception('Erreur lors de la récupération des genres');
  }
}

Future<List<String>> fetchCritiques(int ID, String type) async {
  final response = await http.get(Uri.parse(
      'https://api.themoviedb.org/3/$type/$ID/reviews?api_key=$api_key'));
  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    List<String> critiquesList = [];
    for (var review in data['results']) {
      critiquesList.add(review['content'] ?? 'Pas de critique disponible');
    }
    return critiquesList;
  } else {
    throw Exception('Erreur lors de la récupération des critiques');
  }
}

Future<List<Film>> fetchFilmsFavori(List<int> ids) async {
  final List<Future<Film>> futures = ids.map((id) async {
    final url = 'https://api.themoviedb.org/3/movie/$id?api_key=$api_key';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = json.decode(response.body);
      return Film.fromJson(jsonData);
    } else {
      throw Exception('Erreur lors de la récupération du film avec ID $id');
    }
  }).toList();

  // Attendre toutes les requêtes en parallèle
  return await Future.wait(futures);
}

Future<List<Serie>> fetchSeriesFavori(List<int> ids) async {
  final List<Future<Serie>> futures = ids.map((id) async {
    final url = 'https://api.themoviedb.org/3/tv/$id?api_key=$api_key';
    final response = await http.get(Uri.parse(url));
    if (response.statusCode == 200) {
      final Map<String, dynamic> jsonData = json.decode(response.body);
      return Serie.fromJsonSansDetails(jsonData);
    } else {
      throw Exception('Erreur lors de la récupération de la série avec ID $id');
    }
  }).toList();

  // Attendre toutes les requêtes en parallèle
  return await Future.wait(futures);
}

// Recupérer les IDs de genres
Future<Map<String, int>> getGenresMap() async {
  // URL des deux API
  final url1 = Uri.parse(
      'https://api.themoviedb.org/3/genre/movie/list?api_key=$api_key');
  final url2 =
      Uri.parse('https://api.themoviedb.org/3/genre/tv/list?api_key=$api_key');

  // Appels simultanés aux deux API
  final response1 = await http.get(url1);
  final response2 = await http.get(url2);

  // Vérification des statuts de réponse des deux requêtes
  if (response1.statusCode == 200 && response2.statusCode == 200) {
    // Décode les réponses JSON
    final data1 = json.decode(response1.body);
    final data2 = json.decode(response2.body);

    // Extraire les genres des deux réponses
    final List<dynamic> genresData1 = data1['genres'];
    final List<dynamic> genresData2 = data2['genres'];

    // Fusionner les deux listes de genres et créer une map
    final Map<String, int> genresMap = {
      for (var genre in [...genresData1, ...genresData2])
        genre['name']: genre['id'],
    };

    return genresMap;
  } else {
    throw Exception('Failed to load genres from one or both APIs');
  }
}

Future<List<List<dynamic>>> fetchFilmsSerieRecommande(
    Map<int, int> genres) async {
  List<Film> recommendedFilms = [];
  List<Serie> recommendedSeries = [];

  for (int genreId in genres.keys) {
    int importance = genres[genreId]! * 2;

    final filmsUrl = Uri.parse(
        'https://api.themoviedb.org/3/discover/movie?api_key=$api_key&with_genres=$genreId&page=1');
    final seriesUrl = Uri.parse(
        'https://api.themoviedb.org/3/discover/tv?api_key=$api_key&with_genres=$genreId&page=1');

    try {
      final filmsResponse = await http.get(filmsUrl);
      if (filmsResponse.statusCode == 200) {
        final filmsData = json.decode(filmsResponse.body);
        final List<dynamic> filmsResults = filmsData['results'];

        recommendedFilms.addAll(
            filmsResults.take(importance).map((film) => Film.fromJson(film)));
      }

      final seriesResponse = await http.get(seriesUrl);
      if (seriesResponse.statusCode == 200) {
        final seriesData = json.decode(seriesResponse.body);
        final List<dynamic> seriesResults = seriesData['results'];

        recommendedSeries.addAll(seriesResults
            .take(importance)
            .map((serie) => Serie.fromJsonSansDetails(serie)));
      }
    } catch (e) {
      print(
          'Erreur lors de la récupération des données pour le genre $genreId: $e');
    }
  }

  return [recommendedFilms, recommendedSeries];
}

Future<List<Film>> fetchFilmsPopulair() async {
  final url = Uri.parse(
      'https://api.themoviedb.org/3/movie/popular?api_key=$api_key&language=fr-FR&page=1');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final List<dynamic> results = data['results'];
    return results.map((movie) => Film.fromJson(movie)).toList();
  } else {
    throw Exception('Erreur lors de la récupération des films populaires');
  }
}

Future<List<Serie>> fetchSeriesPopulair() async {
  final url = Uri.parse(
      'https://api.themoviedb.org/3/tv/popular?api_key=$api_key&language=fr-FR&page=1');
  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = json.decode(response.body);
    final List<dynamic> results = data['results'];
    return results.map((serie) => Serie.fromJsonSansDetails(serie)).toList();
  } else {
    throw Exception('Erreur lors de la récupération des séries populaires');
  }
}

Future<int> sendUserRating(
    int id, String type, double rating, String sessionId) async {
  final url = Uri.parse(
      'https://api.themoviedb.org/3/$type/$id/rating?api_key=$api_key&guest_session_id=$sessionId');
  final response = await http.post(
    url,
    headers: {'Content-Type': 'application/json'},
    body: json.encode({'value': rating}),
  );

  return response.statusCode;
}

Future<String?> createGuestSession() async {
  final url = Uri.parse(
      'https://api.themoviedb.org/3/authentication/guest_session/new?api_key=$api_key');

  final response = await http.get(url);

  if (response.statusCode == 200) {
    final data = jsonDecode(response.body);
    if (data['success'] == true) {
      return data['guest_session_id'];
    }
  }
  return null;
}

Future<void> saveGuestSessionId(String sessionId) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString('guest_session_id', sessionId);
}

// Récupérer la session
Future<String?> getGuestSessionId() async {
  final prefs = await SharedPreferences.getInstance();
  return prefs.getString('guest_session_id');
}

// Supprimer la session
Future<void> clearGuestSession() async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.remove('guest_session_id');
}
