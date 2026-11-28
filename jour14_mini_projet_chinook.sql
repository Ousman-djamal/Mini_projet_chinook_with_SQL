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