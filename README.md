## Luca Artusio MAT. 343864

# CALENDARIO MEDICO

### Descrizione

Il **calendario medico** consiste in una applicazione flutter utilizzabile sia da pazienti che da dottori per l'organizzazione di piani terapeutici (ad esempio farmaci o trattamenti) ed eventuali eventi sanitari (ad esempio visite mediche o prenotazioni) attraverso la creazione, modifica ed eliminazione dei relativi eventi, ciascuno dotato di titolo e descrizione. È inoltre possibile specificare diverse caratteristiche dell’evento, quali l’orario, la ricorrenza (frequenza di occorrenza dell’evento) e l’eventuale termine dell’evento (a una data specifica o dopo un determinato numero di ricorrenze). Infine, è possibile scaricare da un server remoto un esempio di piano terapeutico e abilitare una modalità di funzionamento responsiva del calendario.

## Utilizzo
### Creazione di un evento
Premendo il tasto + presente nella schermata principale del calendario, l'utente sarà reinderizzato alla pagina di creazione dell'evento, dove sarà possibile specificarne il titolo (obbligatorio), la descrizione e l'orario (puntuale o come intervallo di inizio e fine). Sarà inoltre possibile, nel caso in cui l'interruttore sia attivato, specificare la periodicità e il tipo della ricorrenza (giornaliera, settimanale, mensile o annuale) e l'eventuale termine (ad una data specifica o dopo un determinato numero di ricorrenze) dell'evento. Una volta compilati i campi desiderati, premendo il tasto "Crea evento" l'evento verrà creato e visualizzato nel calendario.

### Visualizzazione, Modifica ed eliminazione di un evento
Premendo su un evento presente nel calendario, l'utente sarà reindirizzato alla pagina di visualizzazione dell'evento, dove saranno mostrati tutti i dettagli dell'evento selezionato. Sarà inoltre possibile modificare o eliminare l'evento tramite gli appositi pulsanti presenti nella pagina.

### Download di un piano terapeutico
Premendo il tasto di download presente nella schermata principale del calendario, l'utente potrà scaricare un esempio di piano terapeutico da un server remoto, che verrà automaticamente aggiunto al calendario come una serie di eventi ricorrenti.

### Modalità responsiva
Abilitando l'apposita opzione presente nella schermata principale del calendario, l'utente potrà utilizzare il calendario in modalità responsiva, che adatta la visualizzazione del calendario (mensile, bisettimanale o settimanale) in base alle dimensioni dello schermo del dispositivo utilizzato. In questo modo, l'utente potrà visualizzare il calendario in modo ottimale su dispositivi di diverse dimensioni, come smartphone, tablet o desktop.

## Tecnologie utilizzate
- ![flutter_riverpod](https://pub.dev/packages/flutter_riverpod) e ![riverpod](https://pub.dev/packages/riverpod) per la gestione dello stato dell'applicazione