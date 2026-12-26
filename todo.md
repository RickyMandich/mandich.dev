# TODO

- [x] Pubblicare la cornice del logo in `public/main-logo.svg`
- [ ] Mettere il sito online su mandich.dev (finché non risponde, i siti usano la copia di riserva)
- [x] Cornice attuale con RickyMandich; quella Hexmire in `public/future-main-logo.svg`
- [ ] A luglio: passare a hexmire.dev (vedi README)
- [x] Immagine costruita su GitHub e scaricata dalla VM (`implementationPlan-V-buildSuGithub.md`)
- [ ] Sul server: seguire «Da fare sulla VM» del piano e verificare il primo deploy

## Test e notifiche
- [x] Test prima della build e notifiche Telegram di test e build
- [ ] Aggiungere i secret `TELEGRAM_BOT_TOKEN` e `TELEGRAM_CHAT_ID` e aggiornare `deploy-image.sh` sul server
- [x] `bash/all.sh` segue il workflow dopo il push e ne mostra i log (`bash/watch-run.sh`)
- [x] Modifiche a soli script, workflow o versione: test senza deploy (`.github/needs-deploy.sh`)
