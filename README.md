# Gestion de verrouillage d'accès PostgreSQL

## Description

Ce projet fournit un script PostgreSQL pour gérer les tentatives de connexion échouées et verrouiller un compte utilisateur après 5 échecs consécutifs.  
Il est conçu pour renforcer la sécurité des applications en limitant les risques liés aux attaques par force brute.

Le script inclut :

- Une table pour suivre les tentatives de connexion (`login_attempts`).
- Une table d’exemple pour les utilisateurs (`app_users`).
- Une fonction PL/pgSQL `check_login(username, password)` qui :
  - Vérifie l’existence de l’utilisateur.
  - Incrémente le nombre de tentatives échouées.
  - Verrouille le compte après 5 échecs.
  - Réinitialise le compteur après une connexion réussie.

> **Sécurité :** Dans un environnement réel, les mots de passe doivent être stockés de manière sécurisée avec un hachage (ex. `pgcrypto`).

---

## Structure de la base

### Table `app_users`
| Colonne   | Type   | Description |
|-----------|--------|------------|
| username  | TEXT   | Nom d’utilisateur (clé primaire) |
| password  | TEXT   | Mot de passe (à hacher en production) |
| locked    | BOOLEAN | Indique si le compte est verrouillé |

### Table `login_attempts`
| Colonne         | Type      | Description |
|-----------------|-----------|------------|
| username        | TEXT      | Nom d’utilisateur (clé primaire) |
| failed_attempts | INT       | Nombre de tentatives échouées |
| last_failed     | TIMESTAMP | Date/heure de la dernière tentative |
| locked          | BOOLEAN   | Indique si le compte est verrouillé |

---

## Fonction `check_login`

```sql
check_login(p_username TEXT, p_password TEXT) RETURNS TEXT

Comportement :
--------------

Vérifie si l’utilisateur existe.

Bloque la connexion si le compte est verrouillé.

Si le mot de passe est correct :

Réinitialise le compteur d’échecs.

Retourne "Connexion réussie".

Si le mot de passe est incorrect :

Incrémente failed_attempts.

Verrouille le compte si failed_attempts >= 5.

Retourne "Mot de passe incorrect".

-- Création d’un utilisateur
INSERT INTO app_users(username, password) VALUES ('john_doe', 'monpassword');

-- Vérification de connexion
SELECT check_login('john_doe', 'mauvaispassword'); -- Mot de passe incorrect
SELECT check_login('john_doe', 'monpassword');     -- Connexion réussie

Avantages
---------

Sécurité renforcée contre les tentatives de force brute.

Suivi précis des tentatives échouées.

Facilement intégrable dans les applications existantes.

Améliorations possibles
-----------------------

Stockage des mots de passe hachés avec pgcrypto.

Déverrouillage automatique après un certain délai.

Intégration avec un système d’alerte (email, SMS) lors du verrouillage.

Extension pour gérer plusieurs rôles et permissions.

Licence
-------

MIT License.
Libre d’utilisation, modification et distribution.








