# HomeDIY

Serious game 2D in pixel art sulla manutenzione domestica, sviluppato per il corso di
Ingegneria del Software del Politecnico di Bari (Gruppo 48).

Il giocatore si muove tra le stanze di una casa in cui, a intervalli casuali, si verificano
guasti all'impianto elettrico. Per ripararli deve individuare il problema, procurarsi gli
attrezzi giusti e intervenire rispettando le regole di sicurezza (ad esempio togliendo
corrente prima di mettere mano a un circuito).

## Requisiti

- [Godot Engine 4.7](https://godotengine.org/download/archive/) (versione standard, non .NET).
  Versioni successive possono aprire il progetto ma ne aggiornano i file: per evitare
  modifiche indesiderate ai `.tscn` usare la 4.7.x.
- Renderer: *Compatibility* (OpenGL), già impostato nel progetto.

## Avvio

1. Clonare il repository e passare al branch di sviluppo:
   ```bash
   git clone https://github.com/beef-e/HomeDIY.git
   cd HomeDIY
   git checkout dev
   ```
2. Aprire Godot, *Importa* e selezionare `project.godot`.
3. Avviare con **F5** (scena principale: `src/ui/rooms/cucina.tscn`).

## Comandi

| Input | Azione |
|---|---|
| Click sugli oggetti | Interagisce con interruttori, elettrodomestici, lampadine, scatole di derivazione, contenitori |
| Frecce in basso a sinistra/destra | Spostamento tra le stanze |
| `1` – `5` | Seleziona lo slot dell'inventario |
| `E` | Mostra l'inventario |
| `J` | Apre/chiude il menù missioni |
| `Esc` | Chiude la vista ravvicinata corrente |

## Meccaniche principali

- **Impianto elettrico simulato.** L'impianto è un grafo orientato che parte dal contatore e
  passa per salvavita, magnetotermici (luci/prese), scatole di derivazione e interruttori fino
  agli utilizzatori. Dopo ogni modifica la tensione viene ricalcolata con una visita in
  ampiezza (BFS): un nodo di controllo aperto o guasto interrompe il flusso verso tutto il
  ramo a valle.
- **Guasti casuali.** Ogni 45–70 secondi viene estratto un componente da guastare, con
  probabilità proporzionale al suo peso (massimo 2 guasti attivi). Il guasto può essere una
  rottura o una perdita di isolamento; in quest'ultimo caso la dispersione fa scattare il
  salvavita.
- **Scoperta e missioni.** Un guasto diventa una missione quando il giocatore lo scopre (ad
  esempio accendendo una luce che non funziona o aprendo una scatola di derivazione). Le
  missioni attive e quelle completate sono consultabili dal menù missioni.
- **Riparazioni.**
  - *Lampadine*: spegnere l'interruttore, smontare la lampadina fulminata, prendere un
    ricambio nello sgabuzzino e montarlo. La lampada dello specchio richiede il ricambio
    dedicato presente nella cassettiera.
  - *Scatole di derivazione*: con il cacciavite a croce (cassetta degli attrezzi) si tolgono
    le quattro viti e si apre il coperchio; dopo aver tolto corrente dal quadro elettrico si
    isola il collegamento danneggiato con il nastro isolante.
- **Inventario.** Cinque slot; gli oggetti si prendono e si ripongono nella cassetta degli
  attrezzi e nella cassettiera dello sgabuzzino.

## Struttura del progetto

```
assets/sprites/        grafica: stanze, overlay degli stati, viste ravvicinate
src/autoload/          singleton globali (EventBus, gestori di impianti, guasti, inventario, missioni)
src/domain/            logica di gioco indipendente dalla grafica
  graph/               nodi e grafo dell'impianto, mappa delle stanze
  builders/            costruzione dell'impianto elettrico della casa
  inventory/           oggetti dell'inventario
src/ui/                scene e script di presentazione
  rooms/               stanze giocabili
  overlays/            viste ravvicinate (quadro elettrico, scatole di derivazione, contenitori, missioni)
  hud/                 interfaccia sempre visibile (inventario, missioni, messaggi)
  components/          componenti riutilizzabili (navigazione tra stanze)
test/                  test automatici GdUnit4 (stessa struttura di src/)
docs/                  documentazione tecnica
```

La descrizione di ogni script, dei segnali e del flusso dei dati è in
[docs/ARCHITETTURA.md](docs/ARCHITETTURA.md).

## Test

I test automatici usano [GdUnit4](https://github.com/MikeSchulze/gdUnit4), già incluso in
`addons/`. Coprono la logica di dominio (grafo e propagazione, costruzione dell'impianto,
mappa delle stanze, oggetti) e i gestori globali (impianti, guasti, inventario, missioni).

**Dall'editor:** pannello *GdUnit* → *Run All Tests*, oppure click destro sulla cartella
`test/` → *Run Tests*.

**Da riga di comando:**

```bash
# Linux / macOS
export GODOT_BIN=/percorso/di/godot
./addons/gdUnit4/runtest.sh --headless --ignoreHeadlessMode -a res://test

# Windows
set GODOT_BIN=C:\percorso\di\godot.exe
addons\gdUnit4\runtest.cmd --headless --ignoreHeadlessMode -a res://test
```

I report HTML/XML vengono generati in `reports/` (esclusa dal versionamento).

Linee guida per i nuovi test:
- un file `NomeClasseTest.gd` per classe, nella cartella corrispondente a quella del codice;
- nomi dei casi di test descrittivi (`test_<comportamento_atteso>`);
- i test sui singleton devono ripristinarne lo stato in `before_test()`/`after_test()`
  (vedi `test/autoload/ImpiantiManagerTest.gd`), altrimenti influenzano gli altri test.

## Contribuire

- Il lavoro si svolge su `dev`; `main` contiene solo versioni stabili.
- Le modifiche si propongono tramite fork e pull request verso `dev`. Ogni pull request
  viene revisionata da un altro membro del gruppo prima del merge.
- Messaggi di commit nella forma `Tipo: descrizione` (`Feat`, `Fix`, `Chore`, `Test`, `Docs`).
- Prima di aprire una pull request eseguire la suite di test.

## Crediti

Progetto del Gruppo 48: Giammaria Biffi, Ilario Pio D'Amore, Lorenzo Martinelli, Alberto Ranieri.

Distribuito con licenza riportata nel file [LICENSE](LICENSE).
