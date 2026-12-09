# ZakFit — Documentation de l'API

API REST développée avec Vapor 4, Fluent et MySQL. Authentification par JWT.

## Généralités

- **URL de base** : `http://localhost:8080`
- **Format** : JSON (`Content-Type: application/json`)
- **Dates** : `AAAA-MM-JJ` (ex. `2026-12-07`). Une date qui n'existe pas, comme `2026-02-30`, est refusée.
- **Heures** : `HH:MM` (ex. `18:00`)
- **Identifiants** : UUID. Dans les exemples, ils sont raccourcis avec `…`.
- **Nombres** : `height`, `duration`, `minDuration`, `caloriesBurned`, `dailyCalories`, `weeklySessions`, `dailyMinutes`, `sessionCalories`, `caloriesGoal`, `minutesGoal`, `caloriesBurnedGoal`, `activityMinutes` et les compteurs (`activityCount`, `mealCount`) sont des entiers. Les autres nombres sont décimaux.
- **Champs facultatifs** : un champ facultatif vide est absent de la réponse.
- **Exemples** : ils utilisent le compte et les aliments des données de test (`database/seed.sql`). Les dates des repas et des activités de test dépendent du jour où le script est lancé : les exemples supposent qu'il a été lancé le 2026-12-07. Le profil du compte de test a ensuite été complété avec `PUT /profile`.

### Authentification

Toutes les routes, sauf `/auth/register` et `/auth/login`, demandent le token obtenu à la connexion :

```
Authorization: Bearer <token>
```

Le token est valable 24 h. Sans token valide, l'API répond `401`.

### Sécurité

- Les mots de passe sont hachés avec bcrypt.
- La date de naissance, le sexe, la taille et le poids sont chiffrés en base (AES-GCM).
- Un utilisateur ne voit que ses propres données, plus les aliments de base et la liste des préférences.

### Erreurs

Toutes les erreurs ont le même format :

```json
{ "error": true, "reason": "Identifiants invalides" }
```

| Code | Cas |
|---|---|
| 400 | Donnée manquante, mal formée ou hors limites |
| 401 | Token absent, invalide ou expiré, ou identifiants incorrects |
| 404 | Ressource introuvable |
| 409 | Email déjà utilisé |

Les messages des erreurs de validation (champ manquant, mauvais type, valeur hors limites) et du token invalide sont générés par Vapor, en anglais. Les messages écrits dans l'API sont en français.

## Sommaire

| Méthode | Route | Rôle |
|---|---|---|
| POST | `/auth/register` | Créer un compte |
| POST | `/auth/login` | Se connecter |
| GET | `/profile` | Lire son profil |
| PUT | `/profile` | Modifier son profil |
| PUT | `/profile/password` | Changer son mot de passe |
| GET | `/preferences` | Liste des préférences alimentaires |
| GET | `/profile/preferences` | Lire ses préférences alimentaires |
| PUT | `/profile/preferences` | Modifier ses préférences alimentaires |
| GET | `/goals` | Lire ses objectifs |
| PUT | `/goals` | Créer ou modifier ses objectifs |
| GET | `/activities` | Lister ses activités |
| POST | `/activities` | Ajouter une activité |
| GET | `/foods` | Lister les aliments |
| POST | `/foods` | Ajouter un aliment personnalisé |
| GET | `/meals` | Lire les repas d'un jour |
| POST | `/meals` | Ajouter un repas |
| GET | `/dashboard` | Tableau de bord d'un jour |
| GET | `/history` | Historique d'une période |

---

## Authentification

### POST `/auth/register`

Crée un compte.

**Corps**
```json
{
  "lastname": "Test",
  "firstname": "Issa",
  "email": "issa@zakfit.fr",
  "password": "Password123"
}
```

| Champ | Règle |
|---|---|
| `lastname`, `firstname` | obligatoires, 1 à 50 caractères |
| `email` | obligatoire, format email, 255 caractères maximum |
| `password` | obligatoire, 8 caractères minimum, dont 1 lettre et 1 chiffre |

**Réponse** : `201`, sans contenu

**Erreurs** :
- `400` : donnée invalide
- `409` : « Cet email est déjà utilisé »

### POST `/auth/login`

**Corps**
```json
{ "email": "issa@zakfit.fr", "password": "Password123" }
```

**Réponse** `200`
```json
{ "token": "eyJhbGciOiJIUzI1NiIs…" }
```

**Erreurs** :
- `400` : champ manquant
- `401` : « Identifiants invalides », que l'email ou le mot de passe soit faux

---

## Profil

### GET `/profile`

**Réponse** `200`
```json
{
  "lastname": "Test",
  "firstname": "Issa",
  "email": "issa@zakfit.fr",
  "birthdate": "1995-04-12",
  "gender": "homme",
  "height": 178,
  "weight": 75,
  "healthGoal": "prise de masse",
  "activityLevel": "modéré",
  "reminderTime": "18:00"
}
```

### PUT `/profile`

Remplace tout le profil, avec le même format que `GET /profile` : un champ facultatif absent est effacé.

| Champ | Règle |
|---|---|
| `lastname`, `firstname` | obligatoires, 1 à 50 caractères |
| `email` | obligatoire, format email, 255 caractères maximum |
| `birthdate` | facultatif, `AAAA-MM-JJ`, pas dans le futur |
| `gender` | facultatif : `homme`, `femme` |
| `height` | facultatif, entier en cm, 50 à 250 |
| `weight` | facultatif, en kg, 20 à 300 |
| `healthGoal` | facultatif : `perte de poids`, `prise de masse`, `maintien` |
| `activityLevel` | facultatif : `sédentaire`, `léger`, `modéré`, `actif`, `très actif` |
| `reminderTime` | obligatoire, `HH:MM` |

**Réponse** : `200`, sans contenu

**Erreurs** :
- `400` : donnée invalide
- `400` : « Date invalide, format attendu : AAAA-MM-JJ »
- `400` : « La date de naissance ne peut pas être dans le futur »
- `409` : « Cet email est déjà utilisé »

### PUT `/profile/password`

**Corps**
```json
{ "password": "NouveauMdp1" }
```

Même règle qu'à l'inscription.

**Réponse** : `200`, sans contenu

**Erreur** : `400` : mot de passe invalide

---

## Préférences alimentaires

### GET `/preferences`

Liste de toutes les préférences possibles, triée par nom.

**Réponse** `200`
```json
[
  { "id": "243b77c3…", "name": "sans lactose" },
  { "id": "246cac41…", "name": "végan" },
  { "id": "f80be3d6…", "name": "végétarien" }
]
```

### GET `/profile/preferences`

Préférences de l'utilisateur connecté, dans le même format, sans tri.

### PUT `/profile/preferences`

Remplace toutes les préférences de l'utilisateur. Une liste vide les supprime toutes.

**Corps**
```json
{ "preferenceIDs": ["f80be3d6…", "243b77c3…"] }
```

**Réponse** : `200`, sans contenu

**Erreurs** :
- `400` : « Une préférence ne peut être choisie qu'une fois »
- `400` : « Préférence inconnue »

---

## Objectifs

### GET `/goals`

**Réponse** `200`
```json
{
  "calorieMode": "manuel",
  "dailyCalories": 2600,
  "proteins": 150,
  "carbs": 320,
  "fats": 80,
  "weeklySessions": 4,
  "caloriesBurned": 400,
  "dailyMinutes": 45,
  "sessionCalories": 350,
  "activityType": "musculation"
}
```

En mode `automatique`, `dailyCalories` est calculé à partir du profil : métabolisme de base (formule de Mifflin-St Jeor) multiplié par le niveau d'activité. Si le profil est incomplet, `dailyCalories` est absent.

**Erreur** : `404` : « Aucun objectif défini »

### PUT `/goals`

Crée les objectifs ou remplace ceux qui existent. Même format que `GET /goals`.

| Champ | Règle |
|---|---|
| `calorieMode` | obligatoire : `manuel`, `automatique` |
| `dailyCalories` | kcal par jour, 1000 à 8000, obligatoire en mode `manuel`, non enregistré en mode `automatique` |
| `proteins` | facultatif, g par jour, 1 à 400 |
| `carbs` | facultatif, g par jour, 1 à 1000 |
| `fats` | facultatif, g par jour, 1 à 300 |
| `weeklySessions` | facultatif, séances par semaine, 1 à 14 |
| `caloriesBurned` | facultatif, kcal à brûler par jour, 1 à 5000 |
| `dailyMinutes` | facultatif, minutes d'activité par jour, 1 à 600 |
| `sessionCalories` | facultatif, kcal à brûler par séance, 1 à 3000 |
| `activityType` | facultatif, activité visée par `dailyMinutes` : `cardio`, `musculation`, `natation`, `marche` |

**Réponse** : `200`, sans contenu

**Erreurs** :
- `400` : donnée invalide
- `400` : « L'objectif de calories est obligatoire en mode manuel »
- `400` : « Complète ton profil pour utiliser le mode automatique » (il faut la date de naissance, le sexe, la taille, le poids et le niveau d'activité)

---

## Activités

### GET `/activities`

**Paramètres**, tous facultatifs :

| Paramètre | Valeurs | Rôle |
|---|---|---|
| `type` | `cardio`, `musculation`, `natation`, `marche` | filtre par type |
| `minDuration` | nombre de minutes | durée minimale |
| `from`, `to` | `AAAA-MM-JJ` | période, dates incluses |
| `sort` | `date`, `type`, `duration` | tri, `date` par défaut |
| `order` | `asc`, `desc` | sens du tri, `desc` par défaut |

Exemple : `GET /activities?type=musculation&from=2026-12-05&to=2026-12-07`

**Réponse** `200`
```json
[
  {
    "id": "3c12f827…",
    "type": "musculation",
    "duration": 60,
    "caloriesBurned": 350,
    "date": "2026-12-07"
  }
]
```

`caloriesBurned` est absent s'il n'a pas été saisi.

**Erreur** : `400` : « Date invalide, format attendu : AAAA-MM-JJ »

### POST `/activities`

**Corps**
```json
{ "type": "cardio", "duration": 30, "caloriesBurned": 280, "date": "2026-12-09" }
```

| Champ | Règle |
|---|---|
| `type` | obligatoire : `cardio`, `musculation`, `natation`, `marche` |
| `duration` | obligatoire, en minutes, 1 à 1440 |
| `caloriesBurned` | facultatif, en kcal, 0 à 5000 |
| `date` | obligatoire, `AAAA-MM-JJ` |

**Réponse** : `201`, sans contenu

**Erreurs** :
- `400` : donnée invalide
- `400` : « Date invalide, format attendu : AAAA-MM-JJ »

---

## Aliments

Les valeurs nutritionnelles d'un aliment sont données pour 100 g. `unitWeight` est le poids d'une unité en grammes (un œuf, par exemple). Sans `unitWeight`, l'aliment se compte seulement en grammes.

### GET `/foods`

Renvoie les aliments de base et ceux créés par l'utilisateur connecté, triés par nom.

**Paramètre** facultatif : `search`, pour garder les aliments dont le nom contient ce texte.

Exemple : `GET /foods?search=poulet`

**Réponse** `200`
```json
[
  {
    "id": "b4b22b49…",
    "name": "Poulet rôti",
    "calories": 165,
    "proteins": 31,
    "carbs": 0,
    "fats": 3.6
  }
]
```

Ici `unitWeight` est absent : le poulet se compte seulement en grammes. Pour l'œuf, la réponse contient `"unitWeight": 50`.

### POST `/foods`

Ajoute un aliment personnalisé, visible seulement par l'utilisateur qui l'a créé.

**Corps**
```json
{ "name": "Gâteau maison", "calories": 380, "proteins": 6, "carbs": 50, "fats": 17, "unitWeight": 80 }
```

| Champ | Règle |
|---|---|
| `name` | obligatoire, 1 à 100 caractères |
| `calories` | obligatoire, 0 à 900 |
| `proteins`, `carbs`, `fats` | obligatoires, 0 à 100 |
| `unitWeight` | facultatif, en g, 0.1 à 1000 |

**Réponse** `200` : l'aliment créé, dans le même format que `GET /foods`

**Erreur** : `400` : donnée invalide

---

## Repas

### GET `/meals`

**Paramètres** : `date` (obligatoire), `type` (facultatif : `petit-déjeuner`, `déjeuner`, `dîner`, `collation`)

Exemple, après l'ajout du repas de `POST /meals` ci-dessous : `GET /meals?date=2026-12-09&type=déjeuner`

**Réponse** `200`
```json
{
  "date": "2026-12-09",
  "meals": [
    {
      "id": "5b1e…",
      "type": "déjeuner",
      "date": "2026-12-09",
      "foods": [
        {
          "foodID": "b4b22b49…",
          "name": "Poulet rôti",
          "quantity": 150,
          "unit": "g",
          "nutrition": { "calories": 247.5, "proteins": 46.5, "carbs": 0, "fats": 5.4 }
        },
        {
          "foodID": "897d8431…",
          "name": "Œuf",
          "quantity": 2,
          "unit": "unité",
          "nutrition": { "calories": 155, "proteins": 13, "carbs": 1.1, "fats": 11 }
        }
      ],
      "total": { "calories": 402.5, "proteins": 59.5, "carbs": 1.1, "fats": 16.4 }
    }
  ],
  "total": { "calories": 402.5, "proteins": 59.5, "carbs": 1.1, "fats": 16.4 }
}
```

- `nutrition` : valeurs d'un aliment pour la quantité mangée.
- `total` d'un repas : somme de ses aliments. `total` du jour : somme des repas.
- Les valeurs sont arrondies à une décimale.
- Les aliments d'un repas sont triés par nom (« Œuf » passe après « Poulet », car le tri suit l'ordre des caractères). Les repas du jour ne sont pas triés.

**Erreur** : `400` : « Date invalide, format attendu : AAAA-MM-JJ »

### POST `/meals`

**Corps**
```json
{
  "type": "déjeuner",
  "date": "2026-12-09",
  "foods": [
    { "foodID": "897d8431…", "quantity": 2, "unit": "unité" },
    { "foodID": "b4b22b49…", "quantity": 150, "unit": "g" }
  ]
}
```

| Champ | Règle |
|---|---|
| `type` | obligatoire : `petit-déjeuner`, `déjeuner`, `dîner`, `collation` |
| `date` | obligatoire, `AAAA-MM-JJ` |
| `foods` | au moins un aliment, chacun une seule fois |
| `foodID` | aliment de base ou créé par l'utilisateur |
| `unit` | `g`, ou `unité` si l'aliment a un `unitWeight` |
| `quantity` | 0.1 à 2000 en `g`, 0.1 à 30 en `unité` |

**Réponse** `200` : le repas créé, dans le même format qu'un élément de `meals`

**Erreurs** :
- `400` : donnée invalide
- `400` : « Date invalide, format attendu : AAAA-MM-JJ »
- `400` : « Un aliment ne peut apparaître qu'une fois dans un repas »
- `400` : « Aliment inconnu »
- `400` : « L'unité doit être g ou unité »
- `400` : « La quantité doit être comprise entre 0.1 et 2000 g »
- `400` : « La quantité doit être comprise entre 0.1 et 30 unités »
- `400` : « *nom de l'aliment* ne se compte pas en unités »

---

## Tableau de bord

### GET `/dashboard`

**Paramètre** : `date` (obligatoire)

Exemple : `GET /dashboard?date=2026-12-07`

**Réponse** `200`
```json
{
  "date": "2026-12-07",
  "consumed": { "calories": 1587.7, "proteins": 109.9, "carbs": 212, "fats": 36 },
  "caloriesGoal": 2600,
  "proteinsGoal": 150,
  "carbsGoal": 320,
  "fatsGoal": 80,
  "activityMinutes": 60,
  "caloriesBurned": 350,
  "minutesGoal": 45,
  "activityTypeGoal": "musculation",
  "caloriesBurnedGoal": 400,
  "message": "Il te reste 1012 kcal pour atteindre ton objectif."
}
```

- Les champs d'objectif sont absents si l'utilisateur ne les a pas définis.
- En mode `automatique`, `caloriesGoal` est la valeur calculée à partir du profil.
- `activityMinutes` ne compte que les activités du type `activityTypeGoal`. Sans type choisi, toutes les activités du jour comptent.
- `caloriesBurned` compte toutes les activités du jour.

**Messages possibles**
- « Il te reste *X* kcal pour atteindre ton objectif. »
- « Bravo, ton objectif calorique est atteint ! »
- « Tu as dépassé ton objectif de *X* kcal aujourd'hui. »
- « Définis ton objectif calorique pour suivre tes progrès. »

Si l'objectif de minutes n'est pas atteint, la phrase « Il te manque *N* minutes d'activité aujourd'hui. » est ajoutée.

**Erreur** : `400` : « Date invalide, format attendu : AAAA-MM-JJ »

---

## Historique

### GET `/history`

Résumé d'une période : une semaine, un mois, ou un seul jour avec `from` égal à `to`. Pour le détail d'un jour, utiliser `GET /meals` et `GET /activities`.

**Paramètres** : `from` et `to` (obligatoires, dates incluses)

Exemple : `GET /history?from=2026-12-01&to=2026-12-07`

**Réponse** `200`
```json
{
  "from": "2026-12-01",
  "to": "2026-12-07",
  "caloriesConsumed": 3089.2,
  "caloriesBurned": 1450,
  "activityCount": 4,
  "mealCount": 6,
  "days": [
    { "date": "2026-12-01", "caloriesConsumed": 453, "caloriesBurned": 0, "activityCount": 0, "mealCount": 1 },
    { "date": "2026-12-02", "caloriesConsumed": 0, "caloriesBurned": 400, "activityCount": 1, "mealCount": 0 }
  ]
}
```

Extrait : seuls 2 des 6 jours de `days` sont affichés.

`days` contient seulement les jours qui ont au moins un repas ou une activité, triés par date.

**Erreurs** :
- `400` : « Date invalide, format attendu : AAAA-MM-JJ »
- `400` : « La date de début doit être avant la date de fin »
