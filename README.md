# ZakFit

Application iOS de suivi santé et bien-être : repas, activités physiques, objectifs et historique.

- **App iOS** : SwiftUI, architecture MVVM
- **API** : Vapor 4, Fluent, JWT
- **Base de données** : MySQL 8

## Structure du dépôt

```
api/         API Vapor
app/         Application iOS (projet Xcode)
database/    schema.sql (création de la base) et seed.sql (données de test)
docs/        API.md (documentation des endpoints) et livrables de conception
```

## Prérequis

- macOS 13 ou plus
- Xcode 27.2 ou plus
- MySQL 8

## Installation

### 1. Base de données

Depuis la racine du dépôt :

```bash
mysql -u root -p < database/schema.sql
mysql -u root -p < database/seed.sql
```

`schema.sql` crée la base `zakfit` et ses tables, `seed.sql` ajoute les données de test.

### 2. API

```bash
cd api
cp .env.example .env
```

Renseigner dans `.env` l'utilisateur et le mot de passe MySQL, puis générer les deux clés :

```bash
openssl rand -base64 32
```

Lancer la commande deux fois : une valeur pour `JWT_SECRET`, une pour `ENCRYPTION_KEY`.

Démarrer l'API :

```bash
swift run
```

L'API écoute sur `http://localhost:8080`.

### 3. Application iOS

1. Ouvrir `app/ZakFit/ZakFit.xcodeproj` dans Xcode.
2. Choisir un simulateur iPhone sous iOS 26.
3. Lancer avec **Cmd + R**.

L'API doit être démarrée avant de lancer l'app.

## Comptes de test

| Email | Mot de passe |
|---|---|
| issa@zakfit.fr | Password123 |
| sarah@zakfit.fr | Password123 |

## Documentation

La liste des endpoints, avec leurs paramètres et leurs réponses, se trouve dans [docs/API.md](docs/API.md).
