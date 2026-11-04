CREATE TABLE vasca (
    idVasca INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    litri DECIMAL(10,2) NOT NULL,
    max_temp DECIMAL(5,2) NOT NULL,
    min_temp DECIMAL(5,2) NOT NULL,
    salinita DECIMAL(6,2) NOT NULL DEFAULT 0,
    sala VARCHAR(100) NOT NULL,

    CHECK (litri > 0),
    CHECK (max_temp > min_temp),
    CHECK (salinita >= 0)
);

CREATE TABLE specie (
    idSpecie INT PRIMARY KEY AUTO_INCREMENT,
    nome VARCHAR(100) NOT NULL,
    descrizione VARCHAR(100) NOT NULL
);

CREATE TABLE vasca_specie (
    idVasca INT,
    idSpecie INT,

    PRIMARY KEY (idVasca, idSpecie),

    FOREIGN KEY (idVasca) REFERENCES vasca(idVasca),
    FOREIGN KEY (idSpecie) REFERENCES specie(idSpecie)
);