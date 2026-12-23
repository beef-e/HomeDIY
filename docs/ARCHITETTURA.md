# Architettura di HomeDIY

Questo documento descrive l'organizzazione del codice: i livelli in cui è diviso, il ruolo di
ogni script e il modo in cui le parti comunicano tra loro.

## Indice

1. [Livelli](#livelli)
2. [Comunicazione tramite EventBus](#comunicazione-tramite-eventbus)
3. [Modello dell'impianto elettrico](#modello-dellimpianto-elettrico)
4. [Flussi principali](#flussi-principali)
5. [Riferimento degli script](#riferimento-degli-script)
6. [Pattern utilizzati](#pattern-utilizzati)

## Livelli

Il codice è diviso in tre livelli con dipendenze in un solo verso:

```
 src/ui        scene, input del giocatore, aggiornamento della grafica
   │
   ▼
 src/autoload  singleton globali: stato della partita e regole di gioco
   │
   ▼
 src/domain    modello dell'impianto e degli oggetti, senza riferimenti a scene o sprite
```

- **domain** contiene classi `RefCounted` pure (grafo, nodi, oggetti) che si possono istanziare
  e testare senza avviare il gioco.
- **autoload** contiene i gestori registrati in `project.godot`, sempre presenti durante la
  partita. Mantengono lo stato (impianto, inventario, missioni) e applicano le regole.
- **ui** contiene le scene. Gli script delle stanze e degli overlay leggono lo stato dai gestori
  e lo rappresentano; le azioni del giocatore vengono inoltrate ai gestori.

## Comunicazione tramite EventBus

I componenti non si chiamano direttamente quando non è necessario: i gestori emettono segnali
sull'`EventBus` e chi è interessato si collega. In questo modo, ad esempio, l'impianto non
conosce le stanze e il gestore delle missioni non conosce l'HUD.

| Segnale | Parametri | Emesso da | Ascoltato da |
|---|---|---|---|
| `graph_state_changed` | `impianto_id` | `ImpiantiManager` | stanze, quadro elettrico |
| `guasto_scoperto` | `impianto_id, nodo_id, descrizione` | `ImpiantiManager`, `scatolaDerivazione` | `MissionManager`, `feedbackHUD` |
| `riparazione_completata` | `impianto_id, nodo_id` | `ImpiantiManager`, `scatolaDerivazione` | `MissionManager` |
| `mission_update` | `numero_attive` | `MissionManager` | `missionHud`, `MenuMissioni` |
| `inventory_updated` | `slots, index` | `InventoryManager` | `inventory_hud` |
| `inventory_full` | `itemName` | `InventoryManager` | `feedbackHUD` |
| `feedback_azione` | `messaggio, is_errore` | `ImpiantiManager`, `scatolaDerivazione` | `feedbackHUD` |
| `critical_failure` | `reason, safety_rule` | `ImpiantiManager`, `scatolaDerivazione` | — (previsto per la gestione degli errori di sicurezza) |
| `interactable_clicked` | `node_id` | stanze | — (previsto per i suoni di interazione) |

## Modello dell'impianto elettrico

L'impianto è un grafo orientato (`GrafoImpianto`) i cui nodi sono `NodoElettrico`. Ogni nodo
ha un tipo:

| Tipo | Significato | Esempi |
|---|---|---|
| `SORGENTE` | punto di partenza della corrente | contatore |
| `CONTROLLO` | lascia passare la corrente solo se chiuso e sano | salvavita, magnetotermici, scatole di derivazione, interruttori, prese |
| `TERMINALE` | utilizzatore finale | lampadine, frigorifero, forno, lavatrice |

Stato di un nodo:

- `trigger`: `true` se chiuso/acceso;
- `tensione`: `true` se raggiunto dalla corrente nell'ultimo calcolo;
- `condizione`: `SANO`, `NON_ISOLATO` (dispersione), `ROTTO`, `ASSENTE` (componente smontato);
- `pesoGuasto` e `probIsolamento`: probabilità relativa di guastarsi e probabilità che il
  guasto sia una perdita di isolamento;
- `scoperto`: `true` se il giocatore ha già individuato il guasto.

Un nodo **funziona** (`is_working()`) se è acceso, sano e alimentato.

### Topologia

```
ELEC_CONTATORE
 └─ SALVAVITA
     ├─ MAGN_LUCI
     │   ├─ CUCINA_LUCI ──── INT_CUCINA ─── LAMP_CUCINA
     │   ├─ BAGNO_LUCI ───┬─ INT_BAGNO ──── LAMP_BAGNO
     │   │                └─ INT_BAGNO_SPECCHIO ─ LAMP_SPECCHIO
     │   └─ SGABUZZINO_LUCI ─ INT_SGABUZZINO ─ LAMP_SGABUZZINO
     └─ MAGN_PRESE
         ├─ CUCINA_PRESE ─── PRESA1_CUCINA, PRESA2_CUCINA, FRIGO, FORNO
         ├─ BAGNO_PRESE ──── PRESA1_BAGNO, PRESA2_BAGNO, LAVATRICE
         └─ SGABUZZINO_PRESE ─ PRESA1_SGABUZZINO
```

### Propagazione (BFS)

`GrafoImpianto.calcolaPropagation()` ricalcola da zero lo stato di tutto l'impianto:

1. toglie tensione a tutti i nodi;
2. mette in coda le sorgenti;
3. estrae un nodo alla volta, gli dà tensione e, se è un nodo di controllo funzionante (o una
   sorgente/terminale), mette in coda i vicini non ancora visitati.

Ogni nodo viene visitato al più una volta, quindi il costo è O(nodi + archi) e la visita
termina anche in presenza di cicli. Durante la visita viene memorizzato il predecessore di ogni
nodo, da cui `percorsoDaSorgente()` ricostruisce il cammino dal contatore a un nodo.

Un nodo di controllo aperto o guasto **riceve** tensione ma non la trasmette: per questo una
scatola di derivazione guasta risulta ancora sotto tensione e va staccata dal quadro prima di
ripararla.

## Flussi principali

### Interazione con un interruttore

```
stanza (click) ──> ImpiantiManager.flip_trigger(id)
                     ├─ nodo.toggle()
                     ├─ aggiorna_stato_elettrico()
                     │    ├─ GrafoImpianto.calcolaPropagation()
                     │    ├─ dispersione su un nodo alimentato? ──> salvavita aperto, nuovo calcolo
                     │    └─ EventBus.graph_state_changed ──> le stanze aggiornano gli sprite
                     └─ verificaGuasti(nodo) ──> eventuale EventBus.guasto_scoperto
```

### Ciclo di vita di un guasto

```
GuastiManager (timer 45–70 s, max 2 guasti attivi)
  └─ estrai_nodo_da_rompere()       estrazione pesata tra i nodi sani
  └─ condizione = NON_ISOLATO | ROTTO
  └─ ImpiantiManager.aggiorna_stato_elettrico()

giocatore usa il componente ──> guasto_scoperto ──> MissionManager crea la missione
giocatore ripara            ──> riparazione_completata ──> missione spostata tra le completate
```

## Riferimento degli script

### `src/domain`

| File | Classe | Responsabilità |
|---|---|---|
| `graph/NodoImpianto.gd` | `NodoImpianto` | Nodo generico di un impianto: id, nome, tipo, `trigger`, `toggle()`. `reset()`, `attiva()` e `is_working()` sono pensati per essere ridefiniti. |
| `graph/NodoElettrico.gd` | `NodoElettrico` | Specializzazione per l'impianto elettrico: tensione, potenza, condizione, parametri di guasto. |
| `graph/GrafoImpianto.gd` | `GrafoImpianto` | Grafo orientato con lista di adiacenza. `aggiungiNodo()`, `aggiungiArco()` (ignora duplicati e nodi inesistenti), `ricercaNodo()`, `calcolaPropagation()`, `percorsoDaSorgente()`. |
| `graph/GrafoCasa.gd` | `GrafoCasa` | Mappa statica delle stanze: scena di ogni stanza, nome visualizzato, stanze raggiungibili. |
| `builders/ElettricoBuilder.gd` | `ElettricoBuilder` | `build()` crea l'impianto elettrico completo della casa (vedi topologia) e ne calcola lo stato iniziale. |
| `inventory/ItemData.gd` | `Item` | Oggetto dell'inventario: id, nome, categoria (`ATTREZZO`, `NUOVO`, `USATO`), icona, `infinito` (non si esaurisce nel contenitore). |

### `src/autoload`

| File | Responsabilità | Funzioni principali |
|---|---|---|
| `EventBus.gd` | Raccolta dei segnali globali | — |
| `ImpiantiManager.gd` | Possiede il grafo elettrico e applica le azioni del giocatore | `flip_trigger()`, `aggiorna_stato_elettrico()`, `montaSmonta()`, `verificaGuasti()`, `scopriGuasto()` |
| `GuastiManager.gd` | Genera i guasti casuali a intervalli regolari | `timerTerminato()`, `contaGuasti()`, `genera_guasto_elettrico()`, `estrai_nodo_da_rompere()` |
| `InventoryManager.gd` | Inventario del giocatore (5 slot) e contenuto dei contenitori | `aggiungiItem()`, `consumaItem()`, `rimuoviItem()`, `getSelectedItem()`, `selezionaSlot()`, `getOggettiContenitore()` |
| `MissionManager.gd` | Missioni attive e completate | `guastoScoperto()`, `riparazioneCompletata()`, `get_numero_attive()`, `get_lista_attive()` |
| `OverlayManager.gd` | Pila delle viste ravvicinate aperte sopra la stanza | `apriOverlay()`, `chiudiCorrente()`, `isOpen()` |
| `SaveManager.gd` | Lettura/scrittura del salvataggio JSON in `user://savegame.json` | `save_game()`, `load_game()` |

Sono registrati come autoload anche tre elementi dell'HUD (`InventoryHud`, `MissionHud`,
`FeedbackHud`), così restano visibili durante il cambio di stanza.

### `src/ui`

| File | Responsabilità |
|---|---|
| `rooms/cucina.gd` | Luce, fornelli, rubinetto, forno; accesso alla scatola di derivazione della cucina. |
| `rooms/bagno.gd` | Luce principale e dello specchio, lavatrice, rubinetti, WC; scatola di derivazione del bagno. |
| `rooms/sgabuzzino.gd` | Luce, quadro elettrico, scatola di derivazione, cassetta degli attrezzi, cassettiera, ricambi di lampadine. |
| `components/navigazioneStanze.gd` | Pulsanti per passare alle stanze collegate, letti da `GrafoCasa`. |
| `overlays/BaseOverlay.gd` | Classe base delle viste ravvicinate: `inizializza(dati)` e `chiudi()`. |
| `overlays/salvavita.gd` | Quadro elettrico con salvavita e magnetotermici. |
| `overlays/scatolaDerivazione.gd` | Apertura della scatola (viti e coperchio), visualizzazione e riparazione dei collegamenti. |
| `overlays/contenitoreUI.gd` | Doppia lista contenitore/inventario per prendere e riporre oggetti. |
| `overlays/MenuMissioni.gd` | Elenco dei guasti attivi e delle riparazioni completate. |
| `hud/inventory_hud.gd` | Slot dell'inventario, mostrati per qualche secondo a ogni modifica o con `E`. |
| `hud/missionHud.gd` | Pulsante con il numero di missioni attive; apre il menù missioni (anche con `J`). |
| `hud/feedbackHUD.gd` | Messaggi temporanei di esito delle azioni (verde) ed errori (rosso). |
| `test_skeleton.gd` | Scena di prova iniziale per EventBus e salvataggio, non usata nel gioco. |

## Pattern utilizzati

| Pattern | Dove | Scopo |
|---|---|---|
| **Singleton** | autoload | Stato globale unico della partita accessibile da ogni scena. |
| **Observer** | `EventBus` | Disaccoppiare chi produce un evento da chi lo rappresenta. |
| **Builder** | `ElettricoBuilder` | Separare la costruzione dell'impianto dalla sua rappresentazione e dal suo utilizzo. |
| **Template Method** | `NodoImpianto` / `NodoElettrico`, `BaseOverlay` | Comportamento comune nella classe base, dettagli nelle sottoclassi. |
| **Stack di overlay** | `OverlayManager` | Aprire viste ravvicinate una sopra l'altra e tornare alla precedente con `Esc`. |
