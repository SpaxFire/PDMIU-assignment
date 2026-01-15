## Luca Artusio MAT. 343864

# CALENDARIO MEDICO

### Descrizione

Il **calendario medico** consiste in una applicazione flutter utilizzabile sia da pazienti che da dottori per l'organizzazione di piani terapeutici (ad esempio farmaci o trattamenti) ed eventuali appuntamenti sanitari (ad esempio visite mediche o prenotazioni) attraverso la creazione, modifica ed eliminazione dei relativi eventi, permettendo di specificarne diverse caratteristiche, come l’orario, la frequenza di occorrenza e la fine. Infine, è possibile scaricare da un server remoto un esempio di piano terapeutico e abilitare una modalità di funzionamento responsiva del calendario.

## Utilizzo
L'applicazione si presenta con una schermata principale contenente un calendario mensile, che mostra gli eventi programmati per ciascun giorno e tre pulsanti: uno per la creazione di un nuovo evento, uno per il download di un piano terapeutico dal server remoto e uno per l'attivazione della modalità responsiva del calendario.

### Creazione di un evento
Premendo il tasto `+` presente nella schermata principale del calendario, l'utente sarà reinderizzato alla pagina di creazione dell'evento, dove sarà possibile specificarne il titolo (obbligatorio), la descrizione e l'orario (puntuale o come intervallo di inizio e fine). Sarà inoltre possibile, nel caso in cui l'interruttore della ricorrenza sia attivato, specificarne la periodicità, il tipo (giornaliera, settimanale, mensile o annuale) e l'eventuale termine (ad una data specifica o dopo un determinato numero di ricorrenze) dell'evento. Una volta premuto il tasto "Crea evento" l'evento verrà creato e visualizzato nel calendario.

<img src="https://raw.githubusercontent.com/SpaxFire/PDMIU-assignment-API/refs/heads/main/images/create.gif" alt="Creazione di un evento" width="350">

### Visualizzazione, Modifica ed eliminazione di un evento
Premendo su un evento presente nel calendario, l'utente sarà reindirizzato alla pagina di visualizzazione dell'evento, dove saranno mostrati tutti i dettagli dell'evento selezionato. Sarà inoltre possibile modificare o eliminare l'evento tramite gli appositi pulsanti presenti nella pagina.

<img src="https://raw.githubusercontent.com/SpaxFire/PDMIU-assignment-API/refs/heads/main/images/view+modify+delete.gif" alt="Creazione di un evento" width="350">

### Download di un piano terapeutico
Premendo il tasto di download presente nella schermata principale del calendario, l'utente potrà scaricare un esempio di piano terapeutico da un server remoto, che verrà automaticamente aggiunto al calendario come una serie di eventi ricorrenti.

<img src="https://raw.githubusercontent.com/SpaxFire/PDMIU-assignment-API/refs/heads/main/images/download+responsive.gif" alt="Creazione di un evento" width="350">

### Modalità responsiva
Abilitando l'apposita opzione presente nella schermata principale del calendario, l'utente potrà utilizzare il calendario in modalità responsiva, che adatta la visualizzazione del calendario (mensile, bisettimanale o settimanale) in base alle dimensioni dello schermo del dispositivo utilizzato. In questo modo, l'utente potrà visualizzare il calendario in modo ottimale su dispositivi di diverse dimensioni, come smartphone, tablet o desktop.

## Tecnologie utilizzate
- [table_calendar](https://pub.dev/packages/table_calendar) come base per il widget calendario
- [uuid](https://pub.dev/packages/uuid) per la generazione di identificativi univoci per gli eventi
- [flutter_riverpod](https://pub.dev/packages/flutter_riverpod) per la gestione dello stato all'interno dell'applicazione
- [shared_preferences](https://pub.dev/packages/shared_preferences) per la gestione delle preferenze utente
- [http](https://pub.dev/packages/http) per la gestione delle richieste HTTP al server remoto, realizzato tramite una [repository GitHub](https://github.com/SpaxFire/PDMIU-assignment-API)
- [path_provider](https://pub.dev/packages/path_provider) per la gestione del salvataggio locale dei dati
- [dart_helper_utils](https://pub.dev/packages/dart_helper_utils) per la formattazione delle stringhe JSON
- [intl](https://pub.dev/packages/intl) e [flutter_localizations](https://api.flutter.dev/flutter/flutter_localizations/flutter_localizations-library.html) per la gestione della localizzazione e formattazione delle date in italiano

## Note sull'implementazione
Nella realizzazione delle pagine di creazione, visualizzazione e modifica degli eventi, sono stati utilizzati diversi widget di Flutter per creare un'interfaccia utente. In particolare, sono stati impiegati widget come `TextField` per l'inserimento del testo, `Switch` per l'attivazione della ricorrenza, `DropdownButton` per la selezione del tipo di ricorrenza e `ElevatedButton` per la conferma delle azioni. Inoltre, sono stati realizzati diversi widget, tra cui `DatePicker` e `TimePicker`, per la selezione delle date e degli orari degli eventi.

## Cose da aggiungere
- se la larghezza lo permette, lista degli eventi a dx del calendario con LayoutBuilder
- Notifiche per gli eventi
