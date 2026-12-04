# Metadati App Store Connect (Italiano)

## Informazioni app

| Campo | Valore | Limite |
|---|---|---|
| Nome | `UteroDate` | 30 |
| Sottotitolo | `Date utili per l'isteroscopia` | 30 |
| Categoria primaria | Medicina | |
| Categoria secondaria | Salute e fitness | |
| Copyright | `2026 Davide Sbalzer` | |
| SKU | `uterodate-ios` | |
| URL privacy policy | `https://<utente>.github.io/IsteroDate/privacy.html` | |
| URL supporto | `https://<utente>.github.io/IsteroDate/supporto.html` | |
| URL marketing | (facoltativo) | |

## Testo promozionale (170)

```
Inserisci la data dell'ultima mestruazione e scopri subito i lunedì utili per l'isteroscopia nei prossimi 5 cicli.
```

## Descrizione (4000)

```
UteroDate calcola in pochi secondi i lunedì in cui puoi prenotare un'isteroscopia, partendo dalla data dell'ultima mestruazione.

COME FUNZIONA
• Inserisci il primo giorno dell'ultima mestruazione
• Imposta la durata media del ciclo (21–35 giorni) e del flusso (2–10 giorni)
• L'app mostra i prossimi 5 cicli, ognuno con la sua finestra utile e i lunedì disponibili

LA FINESTRA UTILE
L'isteroscopia si esegue tra la fine del flusso mestruale e i 14 giorni successivi. UteroDate calcola questa finestra per ogni ciclo e indica il giorno del ciclo e quanti giorni sono passati dalla fine del flusso.

LA DATA CONSIGLIATA
Per ogni ciclo viene evidenziato il primo lunedì disponibile non ancora passato, così sai subito quale data proporre al tuo medico.

SEMPLICE E PRIVATA
• Nessun account, nessuna registrazione
• I dati del ciclo restano solo sul tuo dispositivo
• Il calcolo funziona anche offline
• Modalità scura e supporto per iPad

AVVERTENZA
Le date sono una stima basata sulla durata media del ciclo e non sostituiscono il parere medico. Conferma sempre l'appuntamento con il tuo medico o con la struttura sanitaria.
```

## Parole chiave (100)

```
isteroscopia,ciclo,mestruazioni,ginecologia,calendario,appuntamento,flusso,utero,visita,fertilità
```

## Note sulla versione 1.0

```
Prima versione di UteroDate.
```

## Screenshot

Cartella `screenshots/final/<lingua>/`, nell'ordine 1 → 5:

| Dispositivo | File | Dimensione |
|---|---|---|
| iPhone 6.3" | `iphone63-1-home.png` … `iphone63-5-cicli-dark.png` | 1206×2622 |
| iPad 13" | `ipad13-1-home.png` … `ipad13-5-cicli-dark.png` | 2064×2752 |

App Store Connect oggi chiede le dimensioni 6.3" per iPhone e le usa anche per gli altri modelli.
Traduzioni (en-US, es-ES, fr-FR, de-DE) in [`metadata-translations.json`](metadata-translations.json).
Le versioni senza titoli sono in `screenshots/raw/`.

## App Privacy (questionario)

L'app include Google Mobile Ads (AdMob) con banner **non personalizzati**, senza ATT e senza accesso all'IDFA.
Rispondere **Sì, raccogliamo dati** e dichiarare (nessuna categoria usata per il tracciamento):

| Categoria | Finalità | Collegata all'utente |
| --- | --- | --- |
| Posizione approssimativa | Pubblicità di terze parti, analisi | Sì |
| ID dispositivo | Pubblicità di terze parti, analisi | Sì |
| Interazione con il prodotto | Pubblicità di terze parti, analisi | Sì |
| Altri dati sull'utilizzo (dati sulla pubblicità) | Pubblicità di terze parti, analisi | Sì |
| Dati sui crash | Analisi, funzionalità dell'app | No |
| Dati sulle prestazioni | Pubblicità di terze parti, analisi, funzionalità dell'app | Sì |
| Altri dati di diagnosi | Pubblicità di terze parti, analisi, funzionalità dell'app | Sì |

Le date e le durate inserite restano in UserDefaults sul dispositivo e non vengono passate al SDK.
Riesaminare la dichiarazione se si abilitano ATT, annunci personalizzati o mediazione.
Riferimento: https://developers.google.com/admob/ios/privacy/data-disclosure

## Classificazione per età (questionario)

- Tutto **No/Nessuno**, tranne *Informazioni mediche o terapeutiche* → **Infrequente/Lieve**.
- Niente contenuti generati dagli utenti, niente web aperto, niente chat, niente acquisti.
- Pubblicità: **Sì** (banner AdMob). In AdMob limitare le categorie sensibili coerentemente con la classificazione.
- Esito atteso: 9+ o 13+ a seconda di come Apple pesa i temi medici; va bene in entrambi i casi.

## Esportazione / crittografia

Già dichiarato nel progetto (`ITSAppUsesNonExemptEncryption = NO`): nessuna domanda all'upload.

## Note per la revisione (App Review Information)

- Accesso: **non serve un account** (lasciare vuoto "Sign-in required").
- Contatto: nome, telefono, email.
- Note:

```
UteroDate is a simple, offline calculator that helps patients find which Mondays fall within the recommended window for a hysteroscopy (from the end of the menstrual flow up to 14 days later), for the next 5 cycles.

- No account. Inputs are stored only on device (UserDefaults) and are never sent anywhere.
- The app shows a Google AdMob banner with non-personalized ads only. Consent is collected with Google UMP where required (EEA/UK/CH); no App Tracking Transparency prompt and no IDFA access. Ad privacy preferences can be reopened from the Info sheet.
- Mondays are shown because the hysteroscopy sessions at the referring gynecology practice are scheduled on Mondays; the app is useful to any patient whose clinic follows the same schedule.
- The app does not diagnose or provide medical advice: results are clearly presented as estimates, and the Info sheet ("i" button) reminds users to confirm the appointment with their doctor.
```
