KIFOUCHE Nadim	
GOUM GOUM Omar

L'API utilisé dans ce projet est celui de The Movie Database (TMDb)
Remarque : Pour que le projet fonctionne correctement, il est nécessaire de placer le fichier config.json et le dossier images au même niveau que le répertoire lib.

Les limitations de projet par rapport à l’énoncé:

- L'utilisateur peut rechercher un film ou une série en utilisant des mots-clés. L'application affiche alors des informations sur les résultats,
notamment le titre, la date de sortie et l'affiche du film ou de la série.

- En sélectionnant un film ou une série parmi les résultats de recherche, l'utilisateur accède à une page contenant des détails sur le choix sélectionné,
tels que le synopsis, les acteurs principaux, les critiques, le genre, la note du film, ainsi que la possibilité pour l'utilisateur de donner sa propre note.

- En sélectionnant un acteur, une fenêtre popup s'affiche avec des informations sur l'acteur,
incluant sa biographie, sa date et son lieu de naissance.

- L’utilisateur a la possibilité d'ajouter un film ou une série à ses favoris.

- L'utilisateur peut attribuer sa propre note et évaluation aux films et séries soit ceux qu'il a ajoutés à ses favoris ou les autre films ou séries hors le favori.

- L'utilisateur peut marquer un épisode de série comme "vu", ce qui lui permet de suivre son avancement dans la série.

- La page d'accueil propose des recommandations basées sur les favoris de l'utilisateur, ainsi qu'une sélection des films et séries populaires.

Quelques spécificités :

- Nous avons mis en place un système d'authentification, ce qui permet au système de réagir en fonction des préférences de chaque utilisateur.

- La note de l'utilisateur est réellement envoyée à l'API pour être prise en compte dans la note générale.

-Nous avons essayé de respecter les bonnes pratiques, telles que la déclaration de la clé API dans un fichier de configuration (et non dans le code), 
la création de widgets pour éviter la répétition de code, le cryptage des mots de passe, etc.

- La page d'accueil propose des films et des séries populaires fournis par l'API.

- Les propositions de films et de séries sont faites en fonction de l'importance de chaque genre par rapport aux préférences de l'utilisateur.
