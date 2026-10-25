# Projet Hypermarché - Réponses aux questions


## Étape 0 - Initialisation

**Question 1 : Après un premier dbt run, dans quel schéma les modèles staging sont-ils créés ? Est-ce le nom attendu ?**

Réponse : Ils sont créés dans `public_staging`, ce n'est pas le nom attendu. Par défaut, dbt colle le schéma du profil (`public`) devant le schéma qu'on a défini (`staging`). La macro `generate_schema_name` a donc été réécrite pour qu'elle utilise le nom tel quel. On obtient bien les schémas `raw`, `staging`, `intermediate` et `marts`.


## Étape 1 - Seeds

**Question 2 : Pourquoi Retours.csv est-il relu avec encoding="cp1252" et sep=";" ? Que se passerait-il sinon ?**

Réponse : Le fichier a été créé avec Excel sous Windows en français. Il est donc encodé en cp1252, et le séparateur est le point-virgule. Sans `encoding`, les accents seraient mal lus ou Python afficherait une erreur. Sans `sep=";"`, toute la ligne serait lue comme une seule colonne.

**À discuter : seeds ou sources ?**

Réponse : Les seeds conviennent pour de petits fichiers. Dans un vrai projet, les fichiers seraient chargés par un outil d'ingestion puis déclarés comme sources dans dbt.


## Étape 2 - Profilage

Les requêtes sont dans `analyses/profilage_sources.sql`.

**Question 1 : « ID ligne » est-il unique ? Sinon, quelle combinaison de colonnes l'est ?**

Réponse 1 : Non. Il y a 9 902 ID différents pour 13 332 lignes. Le couple (ID ligne, Ref Commande) est unique, c'est donc lui qui sert de clé pour `vente_sk`.

**Question 2 : Un code client a-t-il toujours le même nom et le même segment ?**

Réponse 2 : Oui, il n'y a aucune incohérence sur les 983 clients. Le code client suffit comme clé de `dim_client`.

**Question 3 : Un code produit a-t-il toujours le même libellé ? Combien de produits distincts ?**

Réponse 3 : Non. 26 codes ont deux libellés différents. On a 2 519 codes, mais 2 546 couples (code, nom). La clé de `dim_produit` est donc le couple code + nom.

**Question 4 : Le nom de ville suffit-il à identifier un point de vente ?**

Réponse 4 : Non, à cause des homonymes : Valence existe en France et en Espagne, et Halle et Langen sont dans deux régions allemandes différentes. On utilise donc le trio ville + région + pays (1 069 points de vente).

**Question 5 : Les libellés de sous-catégorie sont-ils homogènes ?**

Réponse 5 : Non, on trouve « scolaire » et « Scolaire ». On corrige ça avec la macro `nettoyer_libelle`.

**Question 6 : Une « Ref Commande » correspond-elle toujours au même client et à la même date ?**

Réponse 6 : Non. Sur 6 099 références, 672 ont plusieurs clients et 674 plusieurs dates. Certaines références sont réutilisées.

**Question 7 : Sous quel format est stockée la « Date Facture » ?**

Réponse 7 : C'est un nombre Excel : le nombre de jours depuis le 30/12/1899. Par exemple, 44926 correspond au 31/12/2022. On le convertit avec la macro `excel_serial_to_date`.

**Question 8 : Tous les retours et toutes les factures correspondent-ils à une commande existante ?**

Réponse 8 : Non. 4 retours et 1 facture (IT-2025-2019502) ne correspondent à aucune commande.

**Question 9 : Combien de commandes ne sont pas facturées ? Est-ce anormal ?**

Réponse 9 : 596 commandes ne sont pas facturées. 536 datent de 2026 : elles sont récentes, donc c'est normal. Les 60 autres datent de 2022 à 2025, et ça, c'est anormal.

**Question 10 : Les dates d'expédition et de chargement sont-elles cohérentes avec la date de commande ?**

Réponse 10 : L'expédition n'est jamais avant la commande. Par contre, 159 lignes ont une date de chargement avant la date de commande, dont 22 avec la date 20201221. On les signale avec la colonne `est_anomalie_chargement`.


## Étape 4 - Tests staging

**Question : Certains tests échouent. S'agit-il d'erreurs bloquantes ou d'anomalies à signaler ?**

Réponse : Trois tests échouent, et ce sont des anomalies de la source, pas des erreurs du modèle. On les a donc mis en `warn` :
- 4 retours sans commande ;
- 1 facture sans commande ;
- 159 lignes chargées avant leur date de commande.

On ne peut pas corriger ces données dans dbt, mais on veut les voir à chaque exécution. Les autres tests (clés uniques, valeurs autorisées, quantité, remise, expédition après commande) restent en `error`, parce qu'une erreur à ce niveau fausserait les résultats.


## Étape 5 - Intermediate

**Question : Peut-on placer la date de commande, le client ou la ville dans la dimension Commande ? Où doivent-ils aller ?**

Réponse : Non. D'après la question 6, une même référence peut avoir plusieurs clients, dates ou villes. Il faudrait en choisir une au hasard. Ces informations vont donc dans la table de faits `fct_ventes`, ligne par ligne. `dim_commande` garde seulement le retour et la facturation.


## Étape 6 - Dimensions

**Question : Quel est le grain de chaque dimension ?**

Réponse :
- `dim_client` : le code client (983 lignes), car le nom et le segment ne changent pas.
- `dim_produit` : le code + le nom du produit (2 546 lignes), car un code peut avoir deux noms.
- `dim_point_de_vente` : ville + région + pays (1 069 lignes), à cause des villes homonymes.
- `dim_mode_expedition` : le mode (4 lignes). La colonne `ordre_tri` va du plus rapide au plus lent : Le même jour, Prioritaire, J+2, Tarif normal.
- `dim_commande` : la référence de commande (6 099 lignes).
- `dim_date` : le jour, du 01/01/2022 au 31/12/2027 (2 191 lignes). Il faut aller jusqu'en 2027 car certaines expéditions ont lieu en janvier 2027.


## Étape 8 - Tests du modèle

**Question : dbt build se termine-t-il sans erreur ? Que signifient les avertissements restants ?**

Réponse : Oui, on obtient ERROR=0 (PASS=82, WARN=3). Les 3 avertissements sont les anomalies de la source déjà expliquées à l'étape 4 : 4 retours orphelins, 1 facture orpheline et 159 dates de chargement incohérentes. Les deux tests singuliers passent : `fct_ventes` a bien 13 332 lignes et le même chiffre d'affaires que la source, et aucune facture n'est antérieure à sa commande.