# MIAGED - Application de vente de vêtements

## TP2 Développement Mobile 
### Fait par : **Hajar Belhachmi**
### Groupe  : **2**


MIAGED est une application Flutter qui propose des vêtements à acheter. L'utilisateur se connecte, parcourt la liste des vêtements, consulte leur détail, remplit un panier, gère son profil et peut ajouter de nouveaux vêtements. Lors de l'ajout, la **catégorie du vêtement est prédite automatiquement par un modèle d'IA entraîné pour ce projet**.

> **L'application s'exécute avec Google Chrome (Flutter Web).** C'est la plateforme sur laquelle elle a été développée et testée. La prédiction par IA fonctionne uniquement sur cette version web.

---

## Utilisateurs de test

| Login | Password |
|-------|----------|
| `user1` | `password1` |
| `user2` | `password2` |

---

## Images de test pour l'IA

Le dossier **[`ia/images_test/`](ia/images_test)** contient les images que j'ai utilisées pour tester mon modèle d'IA et que j'ai ajoutées dans l'application. Vous pouvez les réutiliser pour tester la prédiction de catégorie :

1. Lancer l'application dans **Google Chrome** et se connecter avec un utilisateur de test
2. Aller dans **Profil** puis ajouter un vêtement
3. Choisir une image du dossier `ia/images_test/` : la catégorie est prédite automatiquement par l'IA

> Le dossier `ia/` contient aussi le notebook d'entraînement du modèle (`MIAGED_entrainement_modele.ipynb`), la matrice de confusion et les courbes d'apprentissage.

---

## Lancer le projet

**Prérequis** : Flutter installé, navigateur Google Chrome, connexion internet (Firebase et TensorFlow.js sont chargés en ligne).

```bash
git clone https://github.com/Hajar0314/Miaged_Hajar_Belhachmi_G2.git
cd Miaged_Hajar_Belhachmi_G2
flutter pub get
flutter run -d chrome
```

La base de données Firebase (Firestore) est déjà configurée dans `lib/firebase_options.dart` : aucune configuration supplémentaire n'est nécessaire.

---

## Fonctionnalités réalisées

| User Story | Description | Statut |
|---|---|---|
| **US#1** [MVP] | Interface de login : header « MIAGED », champs Login et Password (masqué), bouton « Se connecter », vérification dans Firestore, application stable si l'utilisateur n'existe pas ou si les champs sont vides | Réalisé |
| **US#2** [MVP] | Liste déroulante des vêtements (image, titre, taille, prix) lue dans Firestore, `BottomNavigationBar` Acheter / Panier / Profil, onglet actif d'une couleur différente | Réalisé |
| **US#3** [MVP] | Détail d'un vêtement (image, titre, catégorie, taille, marque, prix), bouton « Retour », bouton « Ajouter au panier » (écriture en base) | Réalisé |
| **US#4** [MVP] | Panier de l'utilisateur, total général, croix à droite de chaque vêtement pour le retirer (total mis à jour), aucun autre bouton d'action | Réalisé |
| **US#5** [MVP] | Profil : login (lecture seule), password masqué, anniversaire, adresse, code postal (clavier numérique, chiffres uniquement), ville ; « Valider » (sauvegarde en base) et « Se déconnecter » | Réalisé |
| **US#6** | Ajout d'un vêtement depuis le profil : image, titre, **catégorie non éditable définie automatiquement par l'IA**, taille, marque, prix (clavier numérique) ; « Valider » enregistre en base | Réalisé |



## Partie IA (US#6)

### Objectif

Quand l'utilisateur choisit une image dans le formulaire d'ajout, l'application **prédit la catégorie du vêtement** (robe, pantalon, short...) et remplit automatiquement le champ « Catégorie », qui n'est pas modifiable. Le pourcentage de confiance du modèle est affiché.

### Modèle

- **Architecture** : MobileNetV2 pré-entraîné sur ImageNet (apprentissage par transfert), suivi d'une couche de pooling global, d'un `Dropout(0.3)` et d'une couche `Dense` à 10 sorties (softmax).
- **Entrées** : images redimensionnées en 224 × 224, prétraitement MobileNetV2 (pixels entre -1 et 1).
- **Entraînement** (notebook Google Colab : [`ia/MIAGED_entrainement_modele.ipynb`](ia/MIAGED_entrainement_modele.ipynb)) :
  1. entraînement de la tête de classification avec la base gelée (8 époques, Adam, taux d'apprentissage 1e-3) ;
  2. fine-tuning des 30 dernières couches de MobileNetV2 (6 époques, taux d'apprentissage 1e-5) ;
  3. augmentation de données : retournement horizontal, variations de luminosité et de contraste.
- **Évaluation** sur le jeu de test (372 images, jamais vues pendant l'entraînement).

### Jeu de données

*clothing-dataset-small* d'Alexey Grigorev (environ 3 800 photos de vêtements, déjà découpé en `train`, `validation` et `test`), 10 classes :

| Classe du dataset | Catégorie affichée dans l'application |
|---|---|
| dress | Robe |
| hat | Chapeau |
| longsleeve | Haut |
| outwear | Veste |
| pants | Pantalon |
| shirt | Chemise |
| shoes | Chaussures |
| shorts | Short |
| skirt | Jupe |
| t-shirt | T-shirt |

### Résultats

**Accuracy sur le jeu de test : 88,7 % (330 images bien classées sur 372).**

| Classe | Précision | Rappel | F1-score | Images de test |
|---|---|---|---|---|
| dress | 0,875 | 0,933 | 0,903 | 15 |
| hat | 1,000 | 0,917 | 0,957 | 12 |
| longsleeve | 0,866 | 0,806 | 0,835 | 72 |
| outwear | 0,912 | 0,816 | 0,861 | 38 |
| pants | 0,955 | 1,000 | 0,977 | 42 |
| shirt | 0,552 | 0,615 | 0,582 | 26 |
| shoes | 0,986 | 0,986 | 0,986 | 73 |
| shorts | 0,871 | 0,900 | 0,885 | 30 |
| skirt | 1,000 | 0,667 | 0,800 | 12 |
| t-shirt | 0,864 | 0,981 | 0,919 | 52 |
| **Moyenne (macro)** | 0,888 | 0,862 | 0,870 | 372 |

![Matrice de confusion](ia/matrice_confusion.png)

![Courbes d'apprentissage](ia/courbes_apprentissage.png)

**Analyse** :
- Les catégories les plus distinctes (pantalon, chaussures, t-shirt, robe, chapeau) sont reconnues avec un F1-score supérieur à 0,90.
- Les erreurs concernent surtout des classes visuellement proches : **chemise / manches longues / t-shirt** (la chemise est la classe la plus faible, F1 = 0,58, avec seulement 26 exemples de test) et **jupe / short**.
- Les courbes montrent un léger surapprentissage (environ 96 % d'accuracy en entraînement contre environ 87 % en validation), classique avec un jeu de données de cette taille.
- Pistes d'amélioration : davantage d'images pour les classes faibles, augmentation de données plus riche, regroupement des classes proches (par exemple chemise, manches longues et t-shirt en une seule catégorie « Haut »).

### Déploiement dans l'application

- Le modèle est exporté au format **TensorFlow.js** (`web/model/` : `model.json`, trois fichiers de poids `.bin` et `labels.json`).
- Il s'exécute **directement dans le navigateur**, sans serveur : `web/ai.js` charge le modèle (TensorFlow.js 4.22) et le code Dart l'appelle via `dart:js_interop`.
- Dans le même temps, l'image choisie est réduite (400 px maximum) et compressée en JPEG pour être stockée dans Firestore.

### Images utilisées pour l'IA

- Les 6 images du dossier `assets/images/` (jean, t-shirt, short, robe, veste, chaussures) servent de données de départ de la boutique.
- La prédiction a été testée avec des photos de vêtements ajoutées via l'application (par exemple une robe rouge et un t-shirt bleu, reconnus avec une forte confiance).

---

## Choix techniques

- **Plateforme** : Flutter (Dart), exécuté avec Chrome (Flutter Web).
- **Base de données** : Cloud Firestore.
  - `users/<login>` : `password`, `birthday`, `address`, `postalCode`, `city`
  - `users/<login>/cart/<id du vêtement>` : copie du vêtement ajouté au panier
  - `clothes/<id>` : `titre`, `categorie`, `taille`, `marque`, `prix`, `image`
- **Images** : deux sources coexistent (assets du projet et images en **base64** stockées dans Firestore), affichées de façon uniforme grâce à une détection automatique du type d'image. Voir la section « Gestion des images » ci-dessous.
- **Import conditionnel** : `image_ai_service.dart` choisit l'implémentation web (TensorFlow.js) ou une version sans IA pour les autres plateformes.

### Gestion des images : stockage en base64 et détection automatique du type

**Pourquoi le base64 ?** Pour l'US#6, une image ajoutée depuis l'application doit être enregistrée « en base de données ». Firebase Storage exige un forfait payant (Blaze), alors que Firestore est gratuit. L'image est donc **convertie en texte (base64)** et enregistrée directement dans le champ `image` du document `clothes`. Comme un document Firestore est limité à 1 Mo, l'image est d'abord réduite et compressée.

**Ajout d'une image (US#6)** :
1. L'image choisie est lue en octets par `image_picker`, puis transformée en *data URL* (`data:image/jpeg;base64,...`).
2. `web/ai.js` la **redimensionne** (400 px maximum sur le plus grand côté) et la **compresse en JPEG** (qualité 0,75, abaissée progressivement jusqu'à 0,4 si besoin) jusqu'à ce que le texte fasse moins de 700 000 caractères. Les PNG transparents sont posés sur un fond blanc.
3. Dans le même temps, le modèle d'IA prédit la catégorie à partir de la même image.
4. Le texte base64 obtenu est enregistré dans le champ `image` du document, avec les autres informations du vêtement.

**Affichage : un même widget pour toutes les sources.** Le champ `image` d'un vêtement peut contenir trois types de valeurs. Le widget `ClothingImage` (`lib/widgets/clothing_image.dart`) **détecte automatiquement le type** de la valeur et choisit le bon mode d'affichage :

| Valeur du champ `image` | Règle de détection | Affichage |
|---|---|---|
| `assets/images/jean.jpg` | commence par `assets/` | `Image.asset` (image du projet) |
| `jean.jpg` | se termine par une extension d'image (`.png`, `.jpg`, `.jpeg`, `.webp`, `.gif`) | `Image.asset` avec le préfixe `assets/images/` |
| `https://...` | commence par `http` | `Image.network` |
| `/9j/4AAQSkZJRg...` ou `data:image/jpeg;base64,...` | tout le reste : texte base64, avec ou sans préfixe `data:` | décodage base64, puis `Image` (via `MemoryImage`) |

Si la valeur est vide ou invalide, une icône de remplacement s'affiche à la place de l'image, sans faire planter l'application. Une image base64 n'est décodée qu'**une seule fois** (et non à chaque reconstruction du widget), ce qui garde les listes fluides.

Cette détection permet d'utiliser le même widget dans la liste des vêtements, le détail, le panier et le formulaire d'ajout, quelle que soit l'origine de l'image.

### Structure du code

```
lib/
├── main.dart                 # point d'entrée, initialisation de Firebase
├── theme.dart                # palette de couleurs et thème global
├── firebase_options.dart     # configuration Firebase (générée par FlutterFire)
├── models/                   # AppUser, Clothing, AiResult
├── services/                 # accès Firestore (auth, vêtements, panier, profil) et IA
├── pages/                    # login, accueil, achats, détail, panier, profil, ajout
├── widgets/                  # ClothingCard, ClothingImage (composants réutilisables)
└── utils/                    # showMessage() : messages d'information uniformes
web/
├── ai.js                     # prétraitement de l'image et prédiction (TensorFlow.js)
└── model/                    # modèle exporté (model.json, poids, labels.json)
ia/                           # notebook d'entraînement, matrice de confusion, courbes
```

### Qualité du code

- Séparation en couches : modèles, services, pages, widgets.
- Palette de couleurs centralisée dans `theme.dart`, composants réutilisables, utilitaire unique pour les messages.
- Gestion des erreurs (Firestore, image, IA) : l'application reste utilisable en cas d'échec.
- Code formaté avec `dart format` et analyse statique sans aucune remarque (`flutter analyze` : *No issues found*).

---

## Ressources externes utilisées

- Jeu de données *clothing-dataset-small* (Alexey Grigorev), MobileNetV2 (Keras / ImageNet), TensorFlow.js.
- Packages Flutter : `firebase_core`, `cloud_firestore`, `image_picker`, `material_ui`.
- Notebook exécuté sur Google Colab.
