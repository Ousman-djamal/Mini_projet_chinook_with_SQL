select * from "artist" limit 10;
select invoice_date from "invoice";
select country,count(*) AS "nombre de client par pays "
from "customer"
group by country;
select genre_id,count(*) as "nombre de morceau par genre"
from "track"
group by genre_id;
select customer_id, count(*) as "nombre_de_cmd_par_client"
from invoice
groupe by customer_id
having nombre_de_cmd_par_client >6;
select tr.name as morceau,gr.name as genre
from track tr
inner join genre gr on tr.genre_id=gr.genre_id;
select cu.first_name as nom,cu.last_name as prenom, inv.invoice_id as numero_de_facture
from customer cu
inner join invoice inv on cu.customer_id=inv.customer_id;
select count(*) as nombr_de_morceau_par_genr,gr.name as name
from track  tr
inner join genre gr on tr.genre_id =gr.genre_id 
group by gr.name;
select tr.name as "morceau qui n'a jamaiss ete vendu"
from track tr
left join invoice_line il on tr.track_id =il.track_id 
where il.invoice_id is null;
select cl.first_name as "nom du client",cl.last_name as "prenom du client",em.first_name as "nom employer"
from customer cl
inner join employee em on cl.support_rep_id =em.employee_id ;
select ar.name as name, sum(il.unit_price) as "chiffre d'affaire"
from artist ar
inner join album al on ar.artist_id =al.artist_id 
inner join track tr on al.album_id =tr.album_id 
inner join invoice_line il on tr.track_id =il.track_id 
group by ar.name;
select cu.first_name as nom, cu.last_name as prenom
from customer cu
inner join invoice inv on cu.customer_id =inv.customer_id 
where inv.invoice_id IN(select inv.invoice_id  from invoice where inv.total >15);
select * from invoice where total>(select avg(total) from invoice );  
/*Le nombre de morceaux dans chaque catégorie (court, moyen, long).*/
SELECT 
    CASE
        WHEN Milliseconds < 180000 THEN 'court'
        WHEN Milliseconds < 300000 THEN 'moyen'
        ELSE 'long'
    END AS categorie,
    count(*)
FROM Track
group by categorie;
/*Le nom complet des clients en majuscules (« DUPONT Marie »).*/    
select upper(first_name) as name,last_name
from customer;
/*Le chiffre d'affaires par année.*/
select sum(total) as chiffre_daffaire,EXTRACT(YEAR FROM invoice_date) as annee
from  invoice
group by annee;
/*Afficher « Particulier » quand l'entreprise d'un client est vide ( COALESCE ).*/
select COALESCE(company, 'particulier') as entreprise_vide
from customer;     
-- Les clients qui dépensent plus que la moyenne des clients
SELECT 
    cu.first_name AS nom,
    cu.last_name AS prenom,
    SUM(inv.total) AS total_client
FROM customer cu
INNER JOIN invoice inv ON cu.customer_id = inv.customer_id
GROUP BY cu.customer_id, cu.first_name, cu.last_name
HAVING SUM(inv.total) > (
    SELECT AVG(total_par_client)
    FROM (
        SELECT SUM(total) AS total_par_client
        FROM invoice
        GROUP BY customer_id
    ) AS sous_totaux
)
ORDER BY total_client DESC;
-- +++++++++++++++++++++++++++++++++++++
/*WITH depenses AS (
SELECT customer_id, SUM(Total) AS total_client
FROM Invoice
GROUP BY customer_id
)
SELECT c.First_Name, c.Last_Name, d.total_client
FROM depenses d
JOIN Customer c ON c.Customer_Id = d.Customer_Id
WHERE d.total_client > (SELECT AVG(total_client) FROM depenses)
ORDER BY d.total_client DESC;*/
WITH requete AS (SELECT billing_country, total 
    FROM invoice
)
select billing_country, avg(total) as moyen
from requete 
group by billing_country ;
     
with ca_par_pays as (
select billing_country,sum(total) as ca
from invoice 
group by billing_country)
select * from ca_par_pays;
WITH ca_pays_genre AS (
    SELECT 
        inv.billing_country AS pays,
        gr.name AS genre,
        SUM(il.unit_price * il.quantity) AS chiffre_affaires
    FROM invoice inv
    INNER JOIN invoice_line il ON inv.invoice_id = il.invoice_id
    INNER JOIN track tr ON il.track_id = tr.track_id
    INNER JOIN genre gr ON tr.genre_id = gr.genre_id
    GROUP BY inv.billing_country, gr.name
),
classement_par_pays AS (
    SELECT 
        pays,
        genre,
        chiffre_affaires,
        ROW_NUMBER() OVER (
            PARTITION BY pays 
            ORDER BY chiffre_affaires DESC
        ) AS rang
    FROM ca_pays_genre
)
SELECT 
    pays,
    genre,
    chiffre_affaires
FROM classement_par_pays
WHERE rang = 1
ORDER BY pays ASC;
-- Classement des clients par montant dépensé, à l'intérieur de chaque pays
with rang_par_pays as (SELECT c.Customer_id,c.Country, c.First_Name, c.Last_Name,
SUM(i.Total) AS total,
RANK() OVER (PARTITION BY c.Country ORDER BY SUM(i.Total) DESC) AS
rang_pays
FROM Customer c
JOIN Invoice i ON i.Customer_Id = c.Customer_Id
group by c.customer_id )
select r.customer_id,r.country,r.first_name,r.last_name,r.total, r.rang_pays from rang_par_pays r
where rang_pays=1
GROUP BY r.Customer_Id, r.Country, r.First_Name, r.Last_Name,rang_pays,r.total
ORDER BY r.country ASC
;
WITH ca_mensuel AS (
    SELECT 
        DATE_TRUNC('month', invoice_date)::DATE AS mois,
        SUM(total) AS ca_mois
    FROM invoice
    GROUP BY DATE_TRUNC('month', invoice_date)
)
SELECT 
    mois,
    ca_mois,
    SUM(ca_mois) OVER (ORDER BY mois) AS ca_cumule
FROM ca_mensuel
ORDER BY mois;
WITH ca_mensuel AS (
    SELECT 
        DATE_TRUNC('month', invoice_date)::DATE AS mois,
        SUM(total) AS ca_mois
    FROM invoice
    GROUP BY DATE_TRUNC('month', invoice_date)
),
avec_mois_precedent AS (
    SELECT 
        mois,
        ca_mois,
        LAG(ca_mois) OVER (ORDER BY mois) AS ca_mois_precedent
    FROM ca_mensuel
)
SELECT 
    mois,
    ca_mois,
    ca_mois_precedent,
    ca_mois - ca_mois_precedent AS evolution_valeur,
    ROUND(
        ((ca_mois - ca_mois_precedent) / NULLIF(ca_mois_precedent, 0)) * 100, 
        2
    ) AS evolution_pct
FROM avec_mois_precedent
ORDER BY mois;
-- ============================================================
-- Jour 14 – Mini-projet SQL (PostgreSQL) : Base Chinook
-- ============================================================

-- 1. Chiffre d'affaires total, par année et par pays
SELECT 
    billing_country,
    DATE_TRUNC('year', invoice_date)::DATE AS annee,
    SUM(total) AS ca_annee
FROM invoice
GROUP BY billing_country, DATE_TRUNC('year', invoice_date)
ORDER BY billing_country ASC, annee ASC;


-- 2a. Top 10 des couples (artiste, genre) les plus rentables globalement
SELECT 
    a.name AS artiste_name,
    gr.name AS genre_name,
    SUM(i.quantity * i.unit_price) AS ca
FROM artist a
INNER JOIN album al ON a.artist_id = al.artist_id
INNER JOIN track tr ON tr.album_id = al.album_id
INNER JOIN genre gr ON gr.genre_id = tr.genre_id
INNER JOIN invoice_line i ON i.track_id = tr.track_id
GROUP BY a.name, gr.name
ORDER BY ca DESC
LIMIT 10;

-- 2b. Top 10 des artistes qui rapportent le plus
SELECT 
    a.name AS artiste_name,
    SUM(i.quantity * i.unit_price) AS ca
FROM artist a
INNER JOIN album al ON a.artist_id = al.artist_id
INNER JOIN track tr ON tr.album_id = al.album_id
INNER JOIN invoice_line i ON i.track_id = tr.track_id
GROUP BY a.name
ORDER BY ca DESC
LIMIT 10;

-- 2c. Top 10 des genres qui rapportent le plus
SELECT 
    gr.name AS genre_name,
    SUM(i.quantity * i.unit_price) AS ca
FROM genre gr
INNER JOIN track tr ON tr.genre_id = gr.genre_id
INNER JOIN invoice_line i ON i.track_id = tr.track_id
GROUP BY gr.name
ORDER BY ca DESC
LIMIT 10;


-- 3. Les 5 meilleurs clients et l'employé qui les suit
WITH meilleurs_client AS (
    SELECT 
        cu.customer_id,
        cu.support_rep_id,
        cu.first_name AS name,
        cu.last_name AS last_name,
        SUM(inv.total) AS ca
    FROM customer cu
    INNER JOIN invoice inv ON cu.customer_id = inv.customer_id
    GROUP BY cu.customer_id, cu.support_rep_id, cu.first_name, cu.last_name
    ORDER BY ca DESC
    LIMIT 5
)
SELECT 
    m.name AS name_customer,
    m.last_name AS last_name_customer,
    m.ca AS chiffre_affaires,
    em.first_name AS name_employee,
    em.last_name AS last_name_employee,
    m.support_rep_id
FROM meilleurs_client m
INNER JOIN employee em ON m.support_rep_id = em.employee_id
ORDER BY m.ca DESC;


-- 4. Les morceaux jamais vendus
SELECT 
    tr.name AS name
FROM track tr
LEFT JOIN invoice_line il ON il.track_id = tr.track_id
WHERE il.invoice_line_id IS NULL;


-- 5a. Évolution mensuelle des ventes (comparaison avec le mois précédent via LAG)
WITH ventes_mensuelles AS (
    SELECT 
        DATE_TRUNC('month', invoice_date)::DATE AS mois,
        SUM(total) AS ca
    FROM invoice
    GROUP BY DATE_TRUNC('month', invoice_date)
)
SELECT 
    mois,
    ca,
    LAG(ca) OVER (ORDER BY mois) AS ca_mois_precedent,
    ca - LAG(ca) OVER (ORDER BY mois) AS evolution_valeur
FROM ventes_mensuelles
ORDER BY mois;


-- 5b. Meilleur mois de chaque année
WITH ca_par_mois AS (
    SELECT 
        EXTRACT(YEAR FROM invoice_date)::INT AS annee,
        DATE_TRUNC('month', invoice_date)::DATE AS mois,
        SUM(total) AS ca
    FROM invoice
    GROUP BY 
        EXTRACT(YEAR FROM invoice_date),
        DATE_TRUNC('month', invoice_date)
),
classement_annuel AS (
    SELECT 
        annee,
        mois,
        ca,
        ROW_NUMBER() OVER (
            PARTITION BY annee 
            ORDER BY ca DESC
        ) AS rang
    FROM ca_par_mois
)
SELECT 
    annee,
    mois AS meilleur_mois,
    ca AS chiffre_affaires
FROM classement_annuel
WHERE rang = 1
ORDER BY annee;