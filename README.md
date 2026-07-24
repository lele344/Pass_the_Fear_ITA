# Pass the Fear — Mod Italiana

Traduzione italiana non ufficiale per **[Pass the Fear](https://store.steampowered.com/app/3561220/)** su Steam.

La mod aggiunge la lingua **Italiano** nel menu del gioco.  
**Non modifica** i file originali della localizzazione (`Local.dat`): tutto passa da BepInEx e si può rimuovere in un click.

## ☕ Supporta il progetto

Se ti piace questo progetto, puoi offrirmi un caffè:

[![Buy Me a Coffee](https://img.shields.io/badge/Buy%20Me%20a%20Coffee-%E2%98%95-yellow?style=for-the-badge)](https://www.buymeacoffee.com/lele344)

---

## Requisiti

- PC Windows
- [Pass the Fear](https://store.steampowered.com/app/3561220/) installato su Steam
- Connessione internet **alla prima installazione** (download automatico di BepInEx)

---

## Installazione

1. **Chiudi il gioco** se è aperto.
2. Estrai questo pacchetto in una cartella a scelta (può stare ovunque, anche sul Desktop).
3. Avvia **`Installa_Mod_IT.bat`**.
4. Se Steam è installato in modo standard, la cartella del gioco viene trovata da sola.  
   Altrimenti ti verrà chiesto di indicarla (quella che contiene `PassTheFear.exe`).
5. Attendi il messaggio di installazione completata.
6. Avvia **Pass the Fear** da Steam.  
   La **prima** esecuzione può richiedere un minuto in più (BepInEx prepara i file necessari).
7. Vai in **Impostazioni → Lingua** e seleziona **Italiano**.

Fatto: da quel momento i testi del gioco dovrebbero apparire in italiano.

> Windows potrebbe mostrare un avviso SmartScreen sul `.bat`: scegli *Ulteriori informazioni* → *Esegui comunque*.  
> Gli script usano PowerShell già presente in Windows; non serve installare altro.

---

## Disinstallazione

1. Chiudi il gioco.
2. Avvia **`Disinstalla_Mod_IT.bat`** (nella stessa cartella di questo README).
3. Conferma quando richiesto.

Vengono rimossi dal gioco solo i file della mod / BepInEx (`winhttp.dll`, doorstop, cartella `BepInEx`).  
Il gioco torna come prima; **questa cartella INSTALLER non viene cancellata**.

Puoi anche verificare l’integrità dei file da Steam se vuoi essere sicuro al 100%.

---

## Aggiornare la mod

1. Disinstalla con `Disinstalla_Mod_IT.bat` (consigliato).
2. Sostituisci questa cartella con la nuova versione.
3. Esegui di nuovo `Installa_Mod_IT.bat`.

---

## Problemi frequenti

| Problema | Cosa fare |
|----------|-----------|
| Il bat non parte / SmartScreen | *Ulteriori informazioni* → *Esegui comunque* |
| “Gioco non trovato” | Indica a mano la cartella Steam del gioco (`...\steamapps\common\Pass The Fear`) |
| Lingua Italiana assente | Controlla che l’installazione sia andata a buon fine, riavvia il gioco, poi Impostazioni → Lingua |
| Testi ancora in inglese | Seleziona esplicitamente **Italiano** nel menu lingua; riavvia il gioco |
| Schermata nera / carico infinito al primo avvio | Aspetta 1–2 minuti la prima volta; se persiste, disinstalla e reinstalla la mod |
| Antivirus che blocca `winhttp.dll` | È normale per BepInEx: aggiungi un’eccezione sulla cartella del gioco |
| Dopo un aggiornamento Steam la mod sparisce | Reinstalla con `Installa_Mod_IT.bat` |

Log utili (se qualcosa non funziona):  
`...\Pass The Fear\BepInEx\LogOutput.log`

---

## Cosa fa (e cosa non fa)

**Fa**

- Installa BepInEx (versione Bleeding Edge compatibile col gioco)
- Copia il plugin italiano e i dizionari XML
- Ti permette di scegliere **Italiano** nelle impostazioni

**Non fa**

- Non altera i salvataggi
- Non tocca `Local.dat` / i file di lingua originali
- Non richiede account, launcher o software a pagamento

---

## Note

Mod e traduzione **fan-made**, non affiliate agli sviluppatori di Pass the Fear.  
Usala a tuo rischio; in caso di dubbi, disinstalla e verifica i file su Steam.

Buona caccia — e passa la paura.
