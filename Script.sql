-- ============================================================
--  PROGETTO 5 - L'ACQUARIO: VASCHE E SENSORI
--  Script per MySQL 8 (funziona anche con MariaDB)
--  Come usarlo: eseguilo tutto in una volta (MySQL Workbench,
--  phpMyAdmin, riga di comando...). Le query a-g sono in fondo.
--  Nota: sqltest.online e' in sola lettura, quindi per questo
--  script serve un MySQL installato sul PC (es. XAMPP).
-- ============================================================

DROP DATABASE IF EXISTS acquario;
CREATE DATABASE acquario CHARACTER SET utf8mb4;
USE acquario;

-- ============================================================
--  1. STRUTTURA (DDL)
-- ============================================================

-- Specie animali (entita' SPECIE dello schema ER)
CREATE TABLE specie (
    id_specie    INT AUTO_INCREMENT PRIMARY KEY,
    nome_specie  VARCHAR(60) NOT NULL,
    descrizione  VARCHAR(255)
);

-- Vasche. La specializzazione ACQUA DOLCE / ACQUA SALATA (t,e)
-- e' gestita con il campo tipo_acqua + la salinita' (0 = acqua dolce)
CREATE TABLE vasca (
    id_vasca    INT AUTO_INCREMENT PRIMARY KEY,
    nome_vasca  VARCHAR(50) NOT NULL,
    sala        VARCHAR(50) NOT NULL,
    litri       INT NOT NULL CHECK (litri > 0),
    tipo_acqua  ENUM('DOLCE','SALATA') NOT NULL,
    salinita    DECIMAL(4,1) NOT NULL DEFAULT 0,
    -- controllo di coerenza: dolce = salinita' 0, salata = salinita' maggiore di 0
    CHECK ((tipo_acqua = 'DOLCE' AND salinita = 0)
        OR (tipo_acqua = 'SALATA' AND salinita > 0))
);

-- Tabella ponte della relazione N-N "ospita" (con il numero di esemplari)
CREATE TABLE vasca_specie (
    id_vasca      INT NOT NULL,
    id_specie     INT NOT NULL,
    num_esemplari INT NOT NULL CHECK (num_esemplari > 0),
    PRIMARY KEY (id_vasca, id_specie),
    FOREIGN KEY (id_vasca)  REFERENCES vasca (id_vasca),
    FOREIGN KEY (id_specie) REFERENCES specie (id_specie)
);

-- Sensori: ognuno sta in UNA vasca (relazione "presente" 1-N)
CREATE TABLE sensore (
    id_sensore INT AUTO_INCREMENT PRIMARY KEY,
    id_vasca   INT NOT NULL,
    categoria  ENUM('TEMPERATURA','PH','LIVELLO','SALINITA') NOT NULL,
    FOREIGN KEY (id_vasca) REFERENCES vasca (id_vasca)
);

-- Storico delle letture (una ogni 10 minuti per sensore)
CREATE TABLE lettura (
    id_lettura INT AUTO_INCREMENT PRIMARY KEY,
    id_sensore INT NOT NULL,
    valore     DECIMAL(6,2) NOT NULL,
    data_ora   DATETIME NOT NULL,
    FOREIGN KEY (id_sensore) REFERENCES sensore (id_sensore),
    INDEX idx_sensore_data (id_sensore, data_ora)
);

-- Limiti minimo/massimo di ogni parametro per ogni vasca
CREATE TABLE limite (
    id_vasca  INT NOT NULL,
    categoria ENUM('TEMPERATURA','PH','LIVELLO','SALINITA') NOT NULL,
    minimo    DECIMAL(6,2) NOT NULL,
    massimo   DECIMAL(6,2) NOT NULL,
    PRIMARY KEY (id_vasca, categoria),
    FOREIGN KEY (id_vasca) REFERENCES vasca (id_vasca),
    CHECK (minimo < massimo)
);

CREATE TABLE lavoratore (
    id_lavoratore      INT AUTO_INCREMENT PRIMARY KEY,
    nome_lavoratore    VARCHAR(50) NOT NULL,
    cognome_lavoratore VARCHAR(50) NOT NULL
);

-- Allarmi: nascono da una lettura fuori dai limiti.
-- Vasca e sensore si ricavano dalla lettura.
CREATE TABLE allarme (
    id_allarme INT AUTO_INCREMENT PRIMARY KEY,
    id_lettura INT NOT NULL,
    aperto_il  DATETIME NOT NULL,
    stato      ENUM('APERTO','CHIUSO') NOT NULL DEFAULT 'APERTO',
    chiuso_il  DATETIME NULL,
    FOREIGN KEY (id_lettura) REFERENCES lettura (id_lettura)
);

-- Interventi: ognuno risolve un allarme (UNIQUE = un solo intervento per allarme)
CREATE TABLE intervento (
    id_intervento          INT AUTO_INCREMENT PRIMARY KEY,
    id_allarme             INT NOT NULL UNIQUE,
    id_lavoratore          INT NOT NULL,
    tipo_intervento        VARCHAR(50) NOT NULL,   -- testo semplice
    descrizione_intervento VARCHAR(255),
    data_intervento        DATETIME NOT NULL,
    FOREIGN KEY (id_allarme)    REFERENCES allarme (id_allarme),
    FOREIGN KEY (id_lavoratore) REFERENCES lavoratore (id_lavoratore)
);

-- ============================================================
--  2. DATI DI PROVA (DML)
--  Le date sono relative a NOW(), cosi' le query "ultima
--  settimana / ultimo mese" danno sempre risultati.
--  Lo storico (letture, allarmi, interventi) e' inserito PRIMA
--  di creare il trigger, con id scelti da noi.
-- ============================================================

INSERT INTO specie (nome_specie, descrizione) VALUES
('Pesce pagliaccio',   'Piccolo pesce arancione con strisce bianche'),
('Pesce chirurgo blu', 'Pesce tropicale blu con coda gialla'),
('Neon tetra',         'Piccolo pesce d''acqua dolce che vive in branchi'),
('Pesce angelo',       'Pesce d''acqua dolce dal corpo a disco'),
('Carassio',           'Pesce rosso di acqua fredda'),
('Cavalluccio marino', 'Piccolo pesce marino dalla testa a cavallo');

INSERT INTO vasca (nome_vasca, sala, litri, tipo_acqua, salinita) VALUES
('Barriera corallina',  'Sala Oceano', 2000, 'SALATA', 35.0),
('Laguna tropicale',    'Sala Oceano', 1500, 'SALATA', 34.5),
('Rio delle Amazzoni',  'Sala Fiumi',  1200, 'DOLCE',   0),
('Stagno giapponese',   'Sala Fiumi',   800, 'DOLCE',   0);

-- Il pesce pagliaccio (1) vive in 2 vasche, il pesce angelo (4) pure
INSERT INTO vasca_specie (id_vasca, id_specie, num_esemplari) VALUES
(1, 1, 6), (1, 2, 3),
(2, 1, 4), (2, 6, 5),
(3, 3, 40), (3, 4, 6),
(4, 5, 12), (4, 4, 3);

INSERT INTO sensore (id_vasca, categoria) VALUES
(1, 'TEMPERATURA'), (1, 'PH'), (1, 'LIVELLO'), (1, 'SALINITA'),   -- sensori 1-4
(2, 'TEMPERATURA'), (2, 'PH'), (2, 'LIVELLO'), (2, 'SALINITA'),   -- sensori 5-8
(3, 'TEMPERATURA'), (3, 'PH'), (3, 'LIVELLO'),                    -- sensori 9-11
(4, 'TEMPERATURA'), (4, 'PH'), (4, 'LIVELLO');                    -- sensori 12-14

-- Limiti (temperatura in gradi, livello in %, salinita' in g/l)
INSERT INTO limite (id_vasca, categoria, minimo, massimo) VALUES
(1, 'TEMPERATURA', 24.0, 27.0), (1, 'PH', 8.0, 8.4), (1, 'LIVELLO', 90, 100), (1, 'SALINITA', 33.0, 36.0),
(2, 'TEMPERATURA', 24.0, 27.0), (2, 'PH', 8.0, 8.4), (2, 'LIVELLO', 90, 100), (2, 'SALINITA', 33.0, 36.0),
(3, 'TEMPERATURA', 22.0, 27.0), (3, 'PH', 6.0, 7.5), (3, 'LIVELLO', 90, 100),
(4, 'TEMPERATURA', 15.0, 24.0), (4, 'PH', 6.5, 8.0), (4, 'LIVELLO', 90, 100);

INSERT INTO lavoratore (nome_lavoratore, cognome_lavoratore) VALUES
('Marco', 'Rossi'), ('Giulia', 'Bianchi'), ('Luca', 'Verdi');

-- Letture storiche: temperatura vasca 1 (sensore 1), due al giorno per una settimana.
-- Poi l'ultimo sensore 1 ha scritto 6 ore fa: servira' per la query (e).
INSERT INTO lettura (id_lettura, id_sensore, valore, data_ora) VALUES
( 1, 1, 25.40, NOW() - INTERVAL 144 HOUR),
( 2, 1, 25.90, NOW() - INTERVAL 138 HOUR),
( 3, 1, 26.00, NOW() - INTERVAL 120 HOUR),
( 4, 1, 26.30, NOW() - INTERVAL 114 HOUR),
( 5, 1, 25.80, NOW() - INTERVAL  96 HOUR),
( 6, 1, 26.20, NOW() - INTERVAL  90 HOUR),
( 7, 1, 26.50, NOW() - INTERVAL  72 HOUR),
( 8, 1, 25.60, NOW() - INTERVAL  66 HOUR),
( 9, 1, 25.90, NOW() - INTERVAL  48 HOUR),
(10, 1, 26.10, NOW() - INTERVAL  42 HOUR),
(11, 1, 25.70, NOW() - INTERVAL  24 HOUR),
(12, 1, 26.00, NOW() - INTERVAL  18 HOUR),
(13, 1, 25.80, NOW() - INTERVAL   6 HOUR);

-- Ultime letture (30 minuti fa) degli altri sensori
INSERT INTO lettura (id_lettura, id_sensore, valore, data_ora) VALUES
(14,  2,  8.20, NOW() - INTERVAL 30 MINUTE),   -- vasca 1 pH
(15,  3, 96.00, NOW() - INTERVAL 30 MINUTE),   -- vasca 1 livello
(16,  4, 37.20, NOW() - INTERVAL 30 MINUTE),   -- vasca 1 salinita' FUORI LIMITI
(17,  5, 25.50, NOW() - INTERVAL 30 MINUTE),   -- vasca 2 temperatura
(18,  6,  8.10, NOW() - INTERVAL 30 MINUTE),   -- vasca 2 pH
(19,  7, 95.00, NOW() - INTERVAL 30 MINUTE),   -- vasca 2 livello
(20,  8, 34.60, NOW() - INTERVAL 12 HOUR),     -- vasca 2 salinita' (ferma da 12 ore)
(21,  9, 25.00, NOW() - INTERVAL 30 MINUTE),   -- vasca 3 temperatura
(22, 10,  6.80, NOW() - INTERVAL 30 MINUTE),   -- vasca 3 pH
(23, 11, 85.00, NOW() - INTERVAL 30 HOUR),     -- vasca 3 livello BASSO (allarme poi risolto)
(24, 11, 97.00, NOW() - INTERVAL 30 MINUTE),   -- vasca 3 livello tornato ok
(25, 12, 25.20, NOW() - INTERVAL 480 HOUR),    -- vasca 4 temperatura alta (20 giorni fa)
(26, 13,  8.60, NOW() - INTERVAL 360 HOUR),    -- vasca 4 pH alto (15 giorni fa)
(27, 14, 80.00, NOW() - INTERVAL 240 HOUR),    -- vasca 4 livello basso (10 giorni fa)
(28, 12, 24.80, NOW() - INTERVAL  48 HOUR),    -- vasca 4 temperatura alta (ancora aperto)
(29, 13,  7.20, NOW() - INTERVAL 30 MINUTE),   -- vasca 4 pH ok
(30, 14, 98.00, NOW() - INTERVAL 30 MINUTE);   -- vasca 4 livello ok

-- Allarmi storici (3 chiusi + 1 chiuso in vasca 3; 2 ancora aperti)
INSERT INTO allarme (id_allarme, id_lettura, aperto_il, stato, chiuso_il) VALUES
(1, 25, NOW() - INTERVAL 480 HOUR, 'CHIUSO', NOW() - INTERVAL 477 HOUR),
(2, 26, NOW() - INTERVAL 360 HOUR, 'CHIUSO', NOW() - INTERVAL 355 HOUR),
(3, 27, NOW() - INTERVAL 240 HOUR, 'CHIUSO', NOW() - INTERVAL 238 HOUR),
(4, 28, NOW() - INTERVAL  48 HOUR, 'APERTO', NULL),
(5, 23, NOW() - INTERVAL  30 HOUR, 'CHIUSO', NOW() - INTERVAL  26 HOUR),
(6, 16, NOW() - INTERVAL  30 MINUTE, 'APERTO', NULL);

INSERT INTO intervento (id_allarme, id_lavoratore, tipo_intervento, descrizione_intervento, data_intervento) VALUES
(1, 1, 'controllo riscaldatore', 'Riscaldatore regolato, temperatura rientrata', NOW() - INTERVAL 477 HOUR),
(2, 2, 'regolazione pH',         'Aggiunto correttore di pH',                     NOW() - INTERVAL 355 HOUR),
(3, 1, 'aggiunta acqua',         'Rabboccato il livello della vasca',             NOW() - INTERVAL 238 HOUR),
(5, 3, 'aggiunta acqua',         'Rabboccato il livello della vasca',             NOW() - INTERVAL  26 HOUR);

-- ============================================================
--  3. TRIGGER: una lettura fuori dai limiti apre da sola un
--     allarme, se il sensore non ne ha gia' uno aperto
-- ============================================================

DELIMITER $$
CREATE TRIGGER lettura_apre_allarme
AFTER INSERT ON lettura
FOR EACH ROW
BEGIN
    DECLARE v_min    DECIMAL(6,2);
    DECLARE v_max    DECIMAL(6,2);
    DECLARE v_aperti INT;

    -- limiti della vasca per la categoria di questo sensore
    SELECT li.minimo, li.massimo INTO v_min, v_max
    FROM sensore s
    JOIN limite li ON li.id_vasca = s.id_vasca AND li.categoria = s.categoria
    WHERE s.id_sensore = NEW.id_sensore;

    IF NEW.valore < v_min OR NEW.valore > v_max THEN
        -- quanti allarmi aperti ha gia' questo sensore?
        SELECT COUNT(*) INTO v_aperti
        FROM allarme a
        JOIN lettura l ON l.id_lettura = a.id_lettura
        WHERE l.id_sensore = NEW.id_sensore
          AND a.stato = 'APERTO';

        IF v_aperti = 0 THEN
            INSERT INTO allarme (id_lettura, aperto_il, stato)
            VALUES (NEW.id_lettura, NEW.data_ora, 'APERTO');
        END IF;
    END IF;
END $$
DELIMITER ;

-- ============================================================
--  4. STORED PROCEDURE: registra un intervento
--     controlla che l'allarme sia aperto, salva l'intervento,
--     chiude l'allarme e dice com'e' andata (parametro OUT)
-- ============================================================

DELIMITER $$
CREATE PROCEDURE registra_intervento(
    IN  p_id_allarme    INT,
    IN  p_id_lavoratore INT,
    IN  p_tipo          VARCHAR(50),
    IN  p_descrizione   VARCHAR(255),
    OUT p_esito         VARCHAR(100))
BEGIN
    DECLARE v_stato VARCHAR(10) DEFAULT NULL;

    SELECT stato INTO v_stato
    FROM allarme
    WHERE id_allarme = p_id_allarme;

    IF v_stato IS NULL THEN
        SET p_esito = 'ERRORE: allarme inesistente';
    ELSEIF v_stato = 'CHIUSO' THEN
        SET p_esito = 'ERRORE: allarme gia chiuso';
    ELSEIF NOT EXISTS (SELECT 1 FROM lavoratore WHERE id_lavoratore = p_id_lavoratore) THEN
        SET p_esito = 'ERRORE: lavoratore inesistente';
    ELSE
        START TRANSACTION;
        INSERT INTO intervento
            (id_allarme, id_lavoratore, tipo_intervento, descrizione_intervento, data_intervento)
        VALUES
            (p_id_allarme, p_id_lavoratore, p_tipo, p_descrizione, NOW());

        UPDATE allarme
        SET stato = 'CHIUSO', chiuso_il = NOW()
        WHERE id_allarme = p_id_allarme;
        COMMIT;

        SET p_esito = 'OK: intervento registrato e allarme chiuso';
    END IF;
END $$
DELIMITER ;

-- ============================================================
--  5. PROVA DI TRIGGER E PROCEDURE
-- ============================================================

-- Sensore 8 (salinita' vasca 2, limiti 33-36): valore troppo basso
-- -> il trigger apre l'allarme (sara' il numero 7)
INSERT INTO lettura (id_sensore, valore, data_ora)
VALUES (8, 31.50, NOW() - INTERVAL 5 MINUTE);

-- Un'altra lettura fuori limiti dello stesso sensore: NON apre un secondo allarme
INSERT INTO lettura (id_sensore, valore, data_ora)
VALUES (8, 31.20, NOW() - INTERVAL 2 MINUTE);

SELECT * FROM allarme WHERE stato = 'APERTO';   -- allarmi 4, 6 e 7

-- Registro l'intervento sull'allarme 7: va a buon fine
CALL registra_intervento(7, 2, 'aggiunta sale', 'Aggiunto sale marino alla vasca', @esito);
SELECT @esito AS esito;

-- Riprovo sullo stesso allarme (ora e' chiuso): errore
CALL registra_intervento(7, 2, 'aggiunta sale', 'Secondo tentativo', @esito);
SELECT @esito AS esito;

-- ============================================================
--  6. LE DOMANDE DEL CLIENTE (query da mostrare nella pagina report)
-- ============================================================

-- a) Per ogni vasca, l'ultimo valore di ogni sensore, segnando quelli fuori limiti
SELECT v.nome_vasca, s.id_sensore, s.categoria, l.valore, l.data_ora,
       li.minimo, li.massimo,
       CASE WHEN l.valore < li.minimo OR l.valore > li.massimo
            THEN 'FUORI LIMITI' ELSE 'ok' END AS stato
FROM vasca v
JOIN sensore s  ON s.id_vasca = v.id_vasca
JOIN lettura l  ON l.id_sensore = s.id_sensore
JOIN limite li  ON li.id_vasca = v.id_vasca AND li.categoria = s.categoria
WHERE l.data_ora = (SELECT MAX(l2.data_ora)
                    FROM lettura l2
                    WHERE l2.id_sensore = s.id_sensore)
ORDER BY v.nome_vasca, s.categoria;

-- b) Allarmi aperti, dal piu' vecchio, con vasca, parametro, valore e ore di apertura
SELECT a.id_allarme, v.nome_vasca, s.categoria AS parametro, l.valore,
       a.aperto_il,
       TIMESTAMPDIFF(HOUR, a.aperto_il, NOW()) AS ore_aperto
FROM allarme a
JOIN lettura l ON l.id_lettura = a.id_lettura
JOIN sensore s ON s.id_sensore = l.id_sensore
JOIN vasca v   ON v.id_vasca = s.id_vasca
WHERE a.stato = 'APERTO'
ORDER BY a.aperto_il;

-- c) Per una vasca scelta, temperatura minima, media e massima di ogni giorno
--    dell'ultima settimana (cambia @id_vasca per scegliere la vasca)
SET @id_vasca = 1;
SELECT DATE(l.data_ora)        AS giorno,
       MIN(l.valore)           AS t_minima,
       ROUND(AVG(l.valore), 2) AS t_media,
       MAX(l.valore)           AS t_massima
FROM lettura l
JOIN sensore s ON s.id_sensore = l.id_sensore
WHERE s.id_vasca = @id_vasca
  AND s.categoria = 'TEMPERATURA'
  AND l.data_ora >= NOW() - INTERVAL 7 DAY
GROUP BY DATE(l.data_ora)
ORDER BY giorno;

-- d) Vasche con piu' di 3 allarmi nell'ultimo mese
SELECT v.id_vasca, v.nome_vasca, COUNT(*) AS n_allarmi
FROM allarme a
JOIN lettura l ON l.id_lettura = a.id_lettura
JOIN sensore s ON s.id_sensore = l.id_sensore
JOIN vasca v   ON v.id_vasca = s.id_vasca
WHERE a.aperto_il >= NOW() - INTERVAL 1 MONTH
GROUP BY v.id_vasca, v.nome_vasca
HAVING COUNT(*) > 3;

-- e) Sensori che non mandano letture da piu' di un'ora (forse guasti)
--    La LEFT JOIN include anche i sensori che non hanno mai scritto
SELECT s.id_sensore, v.nome_vasca, s.categoria,
       MAX(l.data_ora) AS ultima_lettura
FROM sensore s
JOIN vasca v ON v.id_vasca = s.id_vasca
LEFT JOIN lettura l ON l.id_sensore = s.id_sensore
GROUP BY s.id_sensore, v.nome_vasca, s.categoria
HAVING MAX(l.data_ora) IS NULL
    OR MAX(l.data_ora) < NOW() - INTERVAL 1 HOUR;

-- f) Per ogni tipo di intervento: quante volte nell'ultimo mese
--    e tempo medio (in minuti) dall'apertura dell'allarme all'intervento
SELECT i.tipo_intervento,
       COUNT(*) AS volte,
       ROUND(AVG(TIMESTAMPDIFF(MINUTE, a.aperto_il, i.data_intervento))) AS minuti_medi
FROM intervento i
JOIN allarme a ON a.id_allarme = i.id_allarme
WHERE i.data_intervento >= NOW() - INTERVAL 1 MONTH
GROUP BY i.tipo_intervento
ORDER BY volte DESC;

-- g) Specie che vivono in piu' di una vasca, con il totale degli esemplari
SELECT sp.nome_specie,
       COUNT(*)                AS n_vasche,
       SUM(vs.num_esemplari)   AS esemplari_totali
FROM specie sp
JOIN vasca_specie vs ON vs.id_specie = sp.id_specie
GROUP BY sp.id_specie, sp.nome_specie
HAVING COUNT(*) > 1;


