# Analyse commerciale de la base Chinook avec PostgreSQL

Ce mini-projet (Jour 14) présente une série de requêtes SQL analytiques réalisées avec **PostgreSQL** et **DBeaver** sur la base de données relationnelle **Chinook** (catalogue musical numérique).

L'objectif est de répondre à des problématiques métier concrètes : suivi du chiffre d'affaires géographique et temporel, identification des meilleurs artistes/genres, segmentation des clients à forte valeur et analyse des produits invendus.

---

## Structure du dépôt

* `jour14_mini_projet_chinook.sql` : Script principal regroupant l'ensemble des requêtes analytiques du mini-projet.
* *(Optionnel : ajoutez ici vos autres fichiers d'exercices préparatoires, ex. `01_bases_et_agregations.sql`, `02_jointures_et_cte.sql`)*

---

## Compétences SQL mobilisées

* **Agrégations et regroupements :** `SUM()`, `COUNT()`, `GROUP BY`, `ORDER BY`, `LIMIT`
* **Manipulation de dates :** `DATE_TRUNC()`, `EXTRACT()`
* **Jointures relationnelles :** `INNER JOIN` multi-tables (`artist` $\rightarrow$ `album` $\rightarrow$ `track` $\rightarrow$ `genre` / `invoice_line`) et `LEFT JOIN` avec filtrage `IS NULL`
* **Expressions de table communes (CTE) :** structuration de requêtes complexes avec `WITH`
* **Fonctions de fenêtre (*Window Functions*) :** `LAG()` pour les comparaisons mois par mois et `ROW_NUMBER() OVER (PARTITION BY ...)` pour le classement annuel

---

## Analyses réalisées

### 1. Chiffre d'affaires par année et par pays
Calcul du revenu total généré pour chaque pays de facturation (`billing_country`) et par année afin d'identifier les marchés les plus performants et leur évolution annuelle.

### 2. Top 10 des artistes et des genres les plus rentables
* **Top 10 des couples `(artiste, genre)`** générant le plus de revenus au global.
* **Top 10 des artistes** par chiffre d'affaires cumulé sur les ventes de morceaux.
* **Top 10 des genres musicaux** les plus rentables du catalogue.

### 3. Les 5 meilleurs clients et leur conseiller support
Identification des 5 clients ayant généré le plus grand chiffre d'affaires via une CTE (`meilleurs_client`), puis jointure avec la table `employee` (`support_rep_id = employee_id`) pour afficher l'employé responsable de leur suivi.

### 4. Analyse des morceaux jamais vendus (et réflexion métier)
* **Approche technique :** Identification des titres présents dans `track` mais absents de `invoice_line` via un `LEFT JOIN` filtré sur `il.invoice_line_id IS NULL`.
* **Conclusion métier :** **Non, il ne faut pas les retirer d'office du catalogue.** Avant de prendre une décision de suppression, il est nécessaire d'analyser les causes de cette absence de ventes (positionnement tarifaire, genre musical, notoriété de l'artiste, manque de visibilité) afin de mettre en place des actions ciblées (promotion, mise en avant dans des playlists ou recommandations).

### 5. Dynamique mensuelle des ventes et meilleur mois par année
* **Évolution mensuelle :** Calcul de la variation du chiffre d'affaires d'un mois sur l'autre grâce à la fonction de fenêtre `LAG(ca) OVER (ORDER BY mois)`.
* **Meilleur mois de chaque année :** Classement des mois au sein de chaque année avec `ROW_NUMBER() OVER (PARTITION BY annee ORDER BY ca DESC)` pour isoler le pic d'activité annuel (`rang = 1`).

---

## Prérequis et exécution

1. Disposer d'une instance **PostgreSQL** avec la base de données **Chinook** chargée dans le schéma `public`.
2. Ouvrir le fichier `jour14_mini_projet_chinook.sql` dans **DBeaver** (ou `psql`).
3. Vérifier que le contexte actif pointe bien sur la base **`chinook`** (`public@chinook`), puis exécuter les requêtes.