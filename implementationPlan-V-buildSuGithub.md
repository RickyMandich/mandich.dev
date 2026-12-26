# Implementation plan — build dell'immagine su GitHub (eseguito)

## Obiettivo
La VM non deve più compilare il sito: l'immagine si costruisce su GitHub, si pubblica su `ghcr.io/rickymandich/mandich.dev`
e la VM la scarica con lo script generico `~/scripts/deploy-image.sh mandich.dev main`.

## Modifiche nella repo
- `.github/workflows/deploy.yml`: job `build` (ghcr.io) e `deploy`; i push di soli `.md` non fanno nulla.
- `docker-compose.yml`: `image: ghcr.io/rickymandich/mandich.dev:main`.
- `deploy/pre-deploy.sh` e `post-deploy.sh`: cartella `public/build`, migrazioni, `queue:restart`, riavvio di nginx.
- `.dockerignore`: fuori asset compilati e file di runtime.

## Da fare sulla VM PRIMA di unire la pull request
1. La cartella del sito non deve avere modifiche locali, altrimenti `deploy-image.sh` si ferma:
   `git -C ~/sites/mandich.dev status --short --untracked-files=no`
2. Se in `~/.ssh/authorized_keys` la chiave di questo sito ha `command="…/deploy.sh mandich.dev"`, cambiarlo in
   `command="/home/ubuntu/scripts/deploy-image.sh mandich.dev main"` (`vim ~/.ssh/authorized_keys`).
   Se non c'è nessun `command=`, non serve fare nulla. La chiave e i secret su GitHub restano gli stessi.

## Dopo il primo deploy
- Se il job `deploy` fallisce con `unauthorized` o `pull access denied`: rendere pubblico il pacchetto su GitHub
  (Packages → Package settings), oppure fare `docker login ghcr.io` sulla VM; poi "Re-run failed jobs".
- `cd ~/sites/mandich.dev && docker compose ps` e controllare il sito nel browser.
