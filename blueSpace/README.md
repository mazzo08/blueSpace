# Acquario: vasche e sensori

Web app ASP.NET Core (Razor Pages) con accesso a MySQL/MariaDB tramite Dapper.

## Struttura

```
Acquario.sln
Database/acquario.sql        Script completo del database (tabelle, dati, trigger, procedure)
Acquario.Web/
  Program.cs                 Configurazione, DI, Dapper
  appsettings.json           Stringa di connessione
  Data/                      Factory delle connessioni MySQL
  Models/                    Classi che rispecchiano le tabelle
  Repositories/              Una coppia interfaccia + classe Dapper per ogni tabella
  Pages/                     Razor Pages (Specie, Vasche, Lavoratori)
```

## Avvio

1. Esegui `Database/acquario.sql` su MySQL/MariaDB (crea il database `acquario`).
2. Imposta utente e password in `Acquario.Web/appsettings.json`.
3. Dalla cartella `Acquario.Web`: `dotnet run`

## Stato

Tabelle senza chiavi esterne (elenco + aggiunta): `specie`, `vasca`, `lavoratore`.

Da fare, in ordine di dipendenza: `vasca_specie`, `sensore`, `limite`, `lettura`, `allarme`, `intervento`.
Per ognuna: modello in `Models/`, repository in `Repositories/`, registrazione in `Program.cs`, pagine in `Pages/`.
