# XENITY2 — Sito web del clan

Sito vetrina statico per il clan **XENITY2**: home, chi siamo, roster, eventi, reclutamento e contatti.

## Anteprima locale

Apri `index.html` nel browser, oppure avvia un server locale:

```bash
python3 -m http.server 8080
```

Poi visita [http://localhost:8080](http://localhost:8080).

## Personalizzazione

1. **Link Discord** — In `script.js`, modifica `CONFIG.discordInvite` con il tuo invito reale.
2. **Membri** — Aggiorna le card in `index.html` (sezione `#members`) con nick e ruoli veri.
3. **Eventi** — Modifica le date e le descrizioni nella sezione `#events`.
4. **Statistiche** — Cambia i valori `data-count` nell’hero (membri, anni, vittorie).
5. **Social** — Imposta gli `href` delle card in `#contact` (Twitch, YouTube, social).

## Pubblicazione su GitHub Pages

1. Vai su **Settings → Pages** del repository.
2. Source: **Deploy from branch** → branch `main` (o il branch del merge) → cartella `/ (root)`.
3. Salva: il sito sarà disponibile su `https://<utente>.github.io/XENITY2/`.

## Struttura

| File        | Descrizione              |
|-------------|--------------------------|
| `index.html`| Pagina principale        |
| `styles.css`| Stili e layout responsive|
| `script.js` | Menu, animazioni, form   |
