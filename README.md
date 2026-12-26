# mandich.dev

Sito principale di mandich.dev. Progetto Laravel: oggi contiene la sola pagina di partenza e pubblica il logo "con il buco" usato dagli altri siti.

## Avvio in locale

```bash
composer install
npm install
cp .env.example .env
php artisan key:generate
php artisan migrate
composer run dev
```

## Produzione e deploy

Servizi di `docker-compose.yml`: `app` (PHP-FPM), `nginx` (dietro Traefik), `db` (MariaDB) e `worker` (code). `app` e `worker` usano la stessa immagine.

**Deploy.** Il push su `main` lancia `.github/workflows/deploy.yml`: il job `build` compila l'immagine su GitHub e la pubblica su `ghcr.io/rickymandich/mandich.dev` (tag `main` e `sha-<commit>`); il job `deploy` esegue via SSH (secret `SSH_HOST`, `SSH_USER`, `SSH_PRIVATE_KEY`) `/home/ubuntu/scripts/deploy-image.sh mandich.dev main` (lo script vive sul server, non nel repository). La VM non compila nulla: fa `git pull`, scarica l'immagine, `up -d` ed esegue gli hook in `deploy/` (`pre-deploy.sh`: cartella `public/build`; `post-deploy.sh`: `migrate --force`, `queue:restart`, riavvio di nginx). I push che toccano solo file `.md` non fanno deploy. Se il nuovo container non diventa sano, l'immagine precedente resta disponibile con il tag `:previous`. Le notifiche sono descritte in «Test, build e notifiche». Build a mano sul server, in emergenza: `docker compose build && docker compose up -d`.

## Il logo con il buco: `/main-logo.svg`

### A cosa serve

`public/main-logo.svg` è la cornice personale: un esagono aperto in basso, con la scritta RickyMandich alla base e il centro vuoto. In quel vuoto ogni sito mette il proprio simbolo: il risultato è il logo vero e proprio del sito.

`public/future-main-logo.svg` è la stessa cornice con **Hexmire**, il nome d'arte che entrerà in uso a luglio. Non è ancora usata da nessun sito.

### Come viene usato

Il file è servito come statico su `https://mandich.dev/main-logo.svg`. Ogni sito, nello stage `icon-builder` del proprio Dockerfile:

1. scarica la cornice (build-arg `LOGO_URL`);
2. ci inserisce il proprio simbolo SVG (`docker/icons/compose-logo.py`);
3. genera dal logo composto le icone del sito (apple-touch, 192 e 512 px) e lo usa nelle pagine. Le favicon piccole (16, 32, 48 px) usano il solo simbolo, perché nella cornice non si leggerebbe.

Se il download fallisce, la build usa la copia di riserva che ogni sito tiene in `docker/icons/main-logo.svg`.

Siti che lo usano: unlimiteddb, calendario-cavalcalupi, foto, phandalverse.

### Regole da rispettare quando lo si modifica

- deve contenere un solo elemento `<svg id="mx-slot" x="…" y="…" width="…" height="…"/>`: indica dove va il simbolo;
- le scritte vanno convertite in tracciati (la build non ha i font);
- gli id interni hanno prefisso `mx-`, per non scontrarsi con quelli dei simboli;
- i siti vedono una modifica solo alla build successiva: conviene aggiornare anche le loro copie di riserva.

### Passaggio a Hexmire (luglio, alla scadenza del dominio)

Invece di rinnovare `mandich.dev` si passa a `hexmire.dev`:

1. rinominare `future-main-logo.svg` in `main-logo.svg`;
2. aggiornare `LOGO_URL` nel Dockerfile di ogni sito (il vecchio dominio non risponderà più, quindi niente redirect);
3. copiare la nuova cornice in `docker/icons/main-logo.svg` di ogni sito e rilanciare la build.

## Test, build e notifiche

- Il workflow di deploy esegue in ordine `test` (`composer test` su PHP 8.2), `build` e `deploy`: se un passo fallisce i successivi non partono.
- `test` e `build` mandano su Telegram inizio, successo ed errore con `.github/notify.sh`. Servono i secret della repo `TELEGRAM_BOT_TOKEN` e `TELEGRAM_CHAT_ID` (senza, i messaggi vengono saltati).
- Le notifiche del deploy (inizio, riuscito, fallito con vecchia versione online, sito down) le manda `~/scripts/deploy-image.sh` sul server, che legge `~/scripts/telegram.env`.

### Seguire il workflow dal terminale

Dopo il push `bash/all.sh` lancia `bash/watch-run.sh`: mostra l'avanzamento di job e step e, quando un job finisce, il suo log (GitHub non fornisce i log in diretta). Esce con errore se il workflow fallisce; Ctrl+C smette di seguirlo senza fermare il deploy. Si può lanciare anche da solo. Serve `gh` autenticato (`gh auth login`); se manca, il commit e il push avvengono comunque.

### Quando il deploy viene saltato

- Push di soli file `.md`: il workflow non parte.
- Solo `bash/*.sh`, `.github/` o il numero di versione in `.env-overrides` (oltre ai `.md`): girano i test, ma non build e deploy. Lo decide `.github/needs-deploy.sh`, confrontando con l'ultimo deploy riuscito.
- Di conseguenza una modifica al workflow che cambia la build ha effetto al primo deploy: per farlo subito, Actions → workflow di deploy → «Run workflow».
