# Progetto 5 – L'acquario: vasche e sensori

Applicazione web per il monitoraggio di un acquario aperto al pubblico con una trentina di vasche, d'acqua dolce e salata. Il sito mostra la situazione aggiornata delle vasche, tiene lo storico di letture, allarmi e interventi e sostituisce i display letti a mano e il quaderno degli interventi.

Autore: Nodari

## Indice

1. Contesto e obiettivi
2. Funzionalità
3. Tecnologie
4. Struttura del database
5. Logica nel database
6. Le query del report
7. Struttura del progetto
8. Installazione e avvio
9. Simulazione delle letture
10. Scelte progettuali e limiti

## 1. Contesto e obiettivi

Il cliente è il responsabile tecnico dell'acquario. Oggi i valori si leggono sui display e gli interventi si scrivono su un quaderno, quindi:

- se un valore esce dai limiti di notte, la mattina non si sa da quanto tempo la situazione dura;
- se un sensore si guasta, nessuno se ne accorge.

L'applicazione risolve questi due problemi: ogni lettura fuori dai limiti apre un allarme con data e ora, e i sensori che smettono di inviare letture vengono segnalati.

## 2. Funzionalità

- **Situazione delle vasche**: ultimo valore di ogni sensore, con evidenza dei valori fuori dai limiti.
- **Inserimento delle letture**: le letture dei sensori sono simulate dal sito, perché i sensori reali non ci sono.
- **Allarmi aperti**: elenco ordinato dal più vecchio e registrazione degli interventi.
- **Scheda della vasca**: specie ospitate con numero di esemplari, limiti, ultime letture, allarmi e interventi.
- **Gestione anagrafiche**: vasche, sensori, specie, limiti e operatori (inserimento, modifica, cancellazione).
- **Pagina report**: risposta alle domande a-g del cliente, con la query SQL mostrata accanto al risultato.

## 3. Tecnologie

- ASP.NET Core con Razor Pages (C#)
- SQL Server come database relazionale (necessario per trigger, stored procedure e transazioni)
- Accesso ai dati con query SQL parametrizzate (ADO.NET / Dapper) oppure Entity Framework Core con `FromSqlRaw` per le query del report
- HTML e CSS per l'interfaccia, in italiano

## 4. Struttura del database

Ogni parametro (temperatura, pH, livello, salinità) è un record di una tabella di anagrafica, così i limiti e i sensori si trattano tutti allo stesso modo.

| Tabella | Contenuto | Chiavi e vincoli principali |
|---|---|---|
| `Vasca` | codice, nome, sala, litri, tipo acqua (dolce o salata) | PK `IdVasca`; `Codice` univoco; `Litri` > 0 |
| `Specie` | nome comune, nome scientifico | PK `IdSpecie` |
| `VascaSpecie` | quali specie ci sono in quale vasca, con `NumEsemplari` | PK (`IdVasca`, `IdSpecie`); `NumEsemplari` > 0 |
| `Parametro` | temperatura, pH, livello, salinità, unità di misura | PK `IdParametro` |
| `Sensore` | codice, vasca, parametro, stato attivo | PK `IdSensore`; univoco (`IdVasca`, `IdParametro`) |
| `Limite` | minimo e massimo per vasca e parametro | PK (`IdVasca`, `IdParametro`); `Minimo` < `Massimo` |
| `Lettura` | sensore, data e ora, valore | PK `IdLettura`; indice su (`IdSensore`, `DataOra`) |
| `Allarme` | sensore, lettura che lo ha generato, apertura, stato, chiusura | PK `IdAllarme`; indice univoco filtrato: un solo allarme aperto per sensore |
| `Operatore` | nome, cognome | PK `IdOperatore` |
| `TipoIntervento` | aggiunta sale, controllo riscaldatore, aggiunta acqua, altro | PK `IdTipo` |
| `Intervento` | allarme risolto, operatore, tipo, data e ora, descrizione | PK `IdIntervento`; FK verso `Allarme`, `Operatore`, `TipoIntervento` |

Note sul modello:

- La vasca di un intervento si ricava da `Intervento` -> `Allarme` -> `Sensore` -> `Vasca`, senza duplicare il dato.
- Il sensore di salinità è ammesso solo nelle vasche d'acqua salata: il vincolo è controllato da un trigger su `Sensore`.
- Una vasca ha al massimo un sensore per parametro e un limite per ogni parametro che misura.

## 5. Logica nel database

Le regole che devono valere sempre stanno nel database, così funzionano qualunque sia il programma che scrive i dati.

### Apertura automatica degli allarmi

Un trigger `AFTER INSERT` su `Lettura`:

1. confronta ogni nuova lettura con il minimo e il massimo della vasca per quel parametro (tabella `Limite`);
2. se il valore è fuori dai limiti e il sensore non ha già un allarme aperto, inserisce un record in `Allarme` con la lettura che lo ha causato e la data di apertura;
3. se il sensore ha già un allarme aperto, non fa nulla.

Il trigger lavora sull'insieme delle righe inserite, quindi gestisce correttamente anche inserimenti multipli. L'indice univoco filtrato sugli allarmi aperti garantisce a livello di schema che non possano esistere due allarmi aperti per lo stesso sensore.

### Registrazione di un intervento

La stored procedure `RegistraIntervento` riceve allarme, operatore, tipo di intervento e descrizione, e in una sola transazione:

1. verifica che l'allarme esista e sia ancora aperto (con blocco della riga per evitare che due operatori lo chiudano insieme);
2. salva l'intervento;
3. chiude l'allarme impostando stato e data di chiusura;
4. restituisce un messaggio di esito tramite parametro di output (ad esempio intervento registrato, allarme già chiuso, allarme inesistente).

In caso di errore la transazione viene annullata e non resta nulla a metà. La pagina web mostra all'operatore il messaggio restituito.

## 6. Le query del report

Ogni query è mostrata nella pagina report insieme al suo risultato.

| Domanda | Cosa restituisce | Idea della query |
|---|---|---|
| a | Per ogni vasca, l'ultimo valore di ogni sensore, con indicazione dei valori fuori limiti | Ultima lettura per sensore (massimo di `DataOra` o `ROW_NUMBER` per sensore), join con `Limite` e colonna calcolata "fuori limiti" |
| b | Allarmi aperti dal più vecchio, con vasca, parametro, valore letto e ore di apertura | `Allarme` con stato aperto, join con `Lettura`, `Sensore`, `Vasca`, `Parametro`; `DATEDIFF` in ore; `ORDER BY` data di apertura crescente |
| c | Per una vasca scelta, temperatura minima, media e massima di ogni giorno dell'ultima settimana | Filtro su vasca e parametro temperatura, ultimi 7 giorni, `GROUP BY` sulla data con `MIN`, `AVG`, `MAX` |
| d | Vasche con più di 3 allarmi nell'ultimo mese | Conteggio allarmi per vasca nell'ultimo mese con `HAVING COUNT(*) > 3` |
| e | Sensori senza letture da più di un'ora | Ultima lettura per sensore con `LEFT JOIN`, includendo anche i sensori che non hanno mai inviato nulla |
| f | Per ogni tipo di intervento, numero di volte nell'ultimo mese e tempo medio dall'allarme | Join `Intervento` - `Allarme`, `COUNT` e `AVG(DATEDIFF(minute, apertura, intervento))` per tipo |
| g | Specie presenti in più di una vasca, con totale esemplari | `GROUP BY` specie su `VascaSpecie` con `HAVING COUNT(DISTINCT IdVasca) > 1` e `SUM(NumEsemplari)` |

## 7. Struttura del progetto

```
Acquario/
  Acquario.sln
  Acquario/
    Pages/
      Index.cshtml                Situazione delle vasche
      Letture/                    Inserimento e simulazione letture
      Allarmi/                    Allarmi aperti e registrazione interventi
      Vasche/                     Elenco, scheda e gestione vasche
      Sensori/                    Gestione sensori
      Specie/                     Gestione specie e associazione alle vasche
      Limiti/                     Gestione limiti
      Operatori/                  Gestione operatori
      Report/                     Pagina report con query a-g
    Models/                       Classi del modello
    Data/                         Accesso al database
    Database/
      01_schema.sql               Creazione delle tabelle
      02_trigger_procedure.sql    Trigger e stored procedure
      03_dati_esempio.sql         Dati di prova
    appsettings.json              Stringa di connessione
```

## 8. Installazione e avvio

Requisiti: .NET SDK, SQL Server (anche LocalDB o Express) e un editor come Visual Studio o VS Code.

1. Scaricare o clonare il progetto.
2. Creare un database vuoto, ad esempio `Acquario`.
3. Eseguire nell'ordine gli script della cartella `Database`: `01_schema.sql`, `02_trigger_procedure.sql`, `03_dati_esempio.sql`.
4. Impostare la stringa di connessione in `appsettings.json`.
5. Avviare con `dotnet run` dalla cartella del progetto (oppure dal pulsante di esecuzione dell'editor).
6. Aprire nel browser l'indirizzo mostrato nel terminale.

## 9. Simulazione delle letture

Poiché i sensori reali non esistono, il sito genera le letture:

- **Lettura manuale**: l'operatore sceglie il sensore e inserisce un valore, utile per provare gli allarmi.
- **Simulazione automatica**: un pulsante genera una lettura per ogni sensore attivo, con un valore casuale intorno al valore normale. Con una piccola probabilità il valore esce dai limiti, così si vede l'apertura automatica degli allarmi.
- **Simulazione dello storico**: opzione per generare letture ogni 10 minuti per le ultime ore o giorni, così i report c, d e f hanno dati su cui lavorare.
- **Sensore guasto**: è possibile escludere un sensore dalla simulazione per verificare che compaia nel report e.

## 10. Scelte progettuali e limiti

- Le regole sugli allarmi e sugli interventi sono nel database e non nel codice C#, per garantirne il rispetto in ogni caso.
- Gli allarmi non si cancellano: restano nello storico come richiesto dal cliente.
- Una cancellazione è bloccata se il record è referenziato (ad esempio una vasca con sensori o una specie associata a una vasca), con un messaggio chiaro all'utente.
- La gestione degli accessi e dei ruoli non è prevista dalla richiesta e non è implementata: gli operatori sono solo un'anagrafica usata per attribuire gli interventi.
- I limiti sono per vasca e parametro: se cambiano, gli allarmi già aperti non vengono ricalcolati.
