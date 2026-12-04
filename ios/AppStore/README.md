# UteroDate – Pubblicazione su App Store

Stato al 4 dicembre 2026. ✅ = fatto, 👤 = serve un'azione tua.

## 1. Checklist

### Account e firma
- 👤 **Apple Developer Program** attivo (99 €/anno) per il team `HQ4767F378`.
- 👤 **Registrare almeno un dispositivo** oppure collegare l'iPhone a Xcode una volta:
  oggi l'archivio fallisce con *"Your team has no devices from which to generate a provisioning profile"*.
  In alternativa: Xcode → Settings → Accounts → verifica di aver fatto login col team giusto.
- 👤 Creare l'**App ID** `com.davidesbalzer.uterodate` (Xcode lo crea da solo alla prima firma automatica).

### Progetto Xcode
- ✅ Bundle ID, versione `1.0` (build `1`), target iOS 26, iPhone + iPad.
- ✅ Icona 1024×1024 senza trasparenza.
- ✅ `ITSAppUsesNonExemptEncryption = NO` (niente domanda sulla crittografia a ogni upload).
- ✅ Categoria `public.app-category.medical`.
- ✅ `PrivacyInfo.xcprivacy` (solo UserDefaults, motivo CA92.1, nessun dato raccolto).
- ✅ Test unitari verdi; build Release compila (verificata senza firma).
- ✅ iPad: tutte e 4 le orientazioni (necessario per il multitasking).
- 💡 Facoltativo: icona "Liquid Glass" con Icon Composer (iOS 26) per i temi chiaro/scuro/tinta.

### App Store Connect
- 👤 Creare l'app: *My Apps → + → New App* (piattaforma iOS, lingua primaria **Italiano**, bundle ID sopra, SKU es. `uterodate-ios`).
- 👤 Verificare che il nome **"UteroDate"** sia libero (deve essere unico sullo store).
- ✅ Testi pronti → [`metadata.md`](metadata.md) (nome, sottotitolo, descrizione, keyword, note per la revisione).
- ✅ Screenshot pronti → `screenshots/final/<lingua>/` (it, en, es, fr, de; iPhone 6.3" 1206×2622 e iPad 13" 2064×2752).
- ✅ App localizzata in italiano, inglese, spagnolo, francese e tedesco (`UteroDate/Localizable.xcstrings`); testi store tradotti in `metadata-translations.json`.
- ✅ Privacy policy e pagina di supporto scritte → `../../privacy.html`, `../../supporto.html`.
- 👤 **Pubblicare** le due pagine a un URL pubblico (es. GitHub Pages del repo) (email di supporto: davidesbalzer@gmail.com ✅).
- 👤 Questionario **App Privacy**: "Data Not Collected" (vedi `metadata.md`).
- 👤 Questionario **età** (vedi `metadata.md`).
- 👤 Prezzo (Gratis) e paesi di distribuzione (consigliato: solo Italia, l'app è solo in italiano).
- 👤 **Conformità DSA (UE)**: dichiararsi *trader* o *non-trader*. Se trader, nome/indirizzo/telefono/email diventano pubblici sullo store.

### Upload e revisione
- 👤 Xcode → Product → Archive → Distribute App → App Store Connect → Upload.
- 👤 (Consigliato) Provare la build con **TestFlight**.
- 👤 Selezionare la build nella versione 1.0, compilare le note per la revisione e **Submit for Review**.

## 2. Piano

1. **Oggi** – sbloccare la firma (dispositivo registrato) e creare l'app su App Store Connect.
2. Pubblicare `privacy.html` e `supporto.html` (GitHub Pages: Settings → Pages → branch `main`, root)
   → URL tipo `https://<utente>.github.io/IsteroDate/privacy.html`.
3. Incollare metadati e caricare gli screenshot da `screenshots/final/`.
4. Archive + upload, poi test su TestFlight.
5. Invio in revisione (di solito 24–48 h).

## 3. Rischi di rifiuto da conoscere

- **4.2 – Funzionalità minima**: l'app è semplice. Aiuta che sia nativa, curata, con iPad e modalità scura.
  Se viene contestata, valuta di aggiungere promemoria (notifica il lunedì consigliato) o l'aggiunta al Calendario.
- **1.4.1 – App mediche**: la stima non è una diagnosi. Il disclaimer è già nell'app (foglio Informazioni) e nella descrizione; ribadirlo nelle note per il revisore.
- **"Solo di lunedì"**: al revisore può sembrare legata a una singola struttura. Spiegalo nelle note (testo pronto in `metadata.md`).

## 4. Rigenerare gli screenshot

```sh
cd ios/AppStore
./make_screenshots.sh            # screenshot grezzi dal simulatore → screenshots/raw/<lingua> (LANGS="it en" per limitarle)
swift compose_screenshots.swift  # versione con titoli → screenshots/final/<lingua>
```

Lo script usa gli argomenti di avvio `-lastPeriod`, `-scrollToCycle N` e `--show-info`
per ottenere sempre le stesse schermate, con la barra di stato fissata alle 9:41.
Nota: il giorno "oggi" è quello reale, quindi le etichette *Passata/Consigliata* cambiano
nel tempo: se rigeneri più avanti, aggiorna `LAST_PERIOD` nello script.
