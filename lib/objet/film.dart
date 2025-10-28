class Film {
  final bool estAdulte;
  final String image;
  final int id;
  final String langue;
  final String titre;
  final String description;
  final double popularite;
  final String poster;
  final String dateSortie;
  final double note;
  final int nombreVote;

  Film({
    required this.id,
    required this.estAdulte,
    required this.image,
    required this.langue,
    required this.titre,
    required this.description,
    required this.popularite,
    required this.poster,
    required this.dateSortie,
    required this.note,
    required this.nombreVote,
  });

  factory Film.fromJson(Map<String, dynamic> json) {
    return Film(
      id: json['id'],
      estAdulte: json['adult'] ?? false,
      image: json['backdrop_path'] ?? '',
      langue: json['original_language'] ?? 'unknown',
      titre: json['title'] ?? 'No Title',
      description: json['overview'] ?? 'No Description',
      popularite: json['popularity']?.toDouble() ?? 0.0,
      poster: json['poster_path'] != null
          ? 'https://image.tmdb.org/t/p/w500${json['poster_path']}'
          : '',
      dateSortie: json['release_date'] ?? 'unknown',
      note: json['vote_average']?.toDouble() ?? 0.0,
      nombreVote: json['vote_count'] ?? 0,
    );
  }

  /*{"adult":false,"backdrop_path":"/2va32apQP97gvUxaMnL5wYt4CRB.jpg","genre_ids":[14,28,80],"id":268,"original_language":"en",
  "original_title":"Batman","overview":"Batman must face his most ruthless nemesis when a deformed madman calling himself \"The
   Joker\" seizes control of Gotham's criminal underworld.","popularity":42.895,"poster_path":"/cij4dd21v2Rk2YtUQbV5kW69WB2.jpg"
   ,"release_date":"1989-06-21","title":"Batman","video":false,"vote_average":7.23,"vote_count":7829},
  */
  void details() {
    print("Type : Film");
    print("Titre : $titre");
    print("Langue : $langue");
    print("Date de sortie : $dateSortie");
    print("Note : ${note.toString()}");
    print("Popularité : ${popularite.toString()}");
    print("Description : $description");
  }
}
