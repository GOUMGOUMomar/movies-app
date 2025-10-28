class Serie {
  final bool adult;
  final String image;
  final int id;
  final String pays;
  final String langue;
  final String titre;
  final String description;
  final double popularite;
  final String poster;
  final String dateSortie;
  final double note;
  final int nombreVote;
  late int? saisons;
  late int? episodes;
  late int? duree;

  Serie({
    required this.id,
    required this.adult,
    required this.image,
    required this.pays,
    required this.langue,
    required this.titre,
    required this.description,
    required this.popularite,
    required this.poster,
    required this.dateSortie,
    required this.note,
    required this.nombreVote,
  });

  void setDetails(int saisons, int episodes, int duree) {
    this.saisons = saisons;
    this.episodes = episodes;
    this.duree = duree;
  }

  factory Serie.fromJsonSansDetails(Map<String, dynamic> json) {
    return Serie(
      id: json['id'],
      adult: json['adult'] ?? false,
      image: json['backdrop_path'] ?? '',
      pays: json['origin_country']?.join(', ') ?? '',
      langue: json['original_language'] ?? 'unknown',
      titre: json['name'] ?? 'No Title',
      description: json['overview'] ?? 'No Description',
      popularite: json['popularity']?.toDouble() ?? 0.0,
      poster: json['poster_path'] != null
          ? 'https://image.tmdb.org/t/p/w500${json['poster_path']}'
          : '',
      dateSortie: json['first_air_date'] ?? 'unknown',
      note: json['vote_average']?.toDouble() ?? 0.0,
      nombreVote: json['vote_count'] ?? 0,
    );
  }

  /*{"adult":false,"backdrop_path":"/c4zV2ysi5Qlns4CPjRJj3hBGMSx.jpg","genre_ids":[10765,35,10759],"id":2287,"origin_country":["US"],
  "original_language":"en","original_name":"Batman","overview":"Wealthy entrepreneur Bruce Wayne and his ward Dick Grayson lead a double life:
   they are actually crime fighting duo Batman and Robin. A secret Batpole in the Wayne mansion leads to the Batcave, where Police Commissioner 
   Gordon often calls with the latest emergency threatening Gotham City. Racing to the scene of the crime in the Batmobile, Batman and Robin must
    (with the help of their trusty Bat-utility-belt) thwart the efforts of a variety of master criminals, including The Riddler, The Joker, Catwoman,
     and The Penguin.","popularity":138.429,"poster_path":"/1ZEJuuDh0Zpi5ELM3Zev0GBhQ3R.jpg","first_air_date":"1966-01-12","name":"Batman","vote_average":7.3,"vote_count":533}
  */
  void details() {
    print("Type : Série");
    print("Titre : $titre");
    print("Pays : $pays");
    print("Langue : $langue");
    print("Date de sortie : $dateSortie");
    print("Note : ${note.toString()}");
    print("Popularité : ${popularite.toString()}");
    print("Saisons : ${saisons ?? 'Inconnu'}");
    print("Épisodes : ${episodes ?? 'Inconnu'}");
    print("Durée : ${duree ?? 'Inconnue'} minutes");
    print("Description : $description");
  }
}
