#!/bin/bash
# Eseguito dalla VM (~/scripts/deploy-image.sh) dopo il git pull e prima del pull dell'immagine.
set -euo pipefail

# nginx monta ./public in sola lettura e sopra ci monta il volume build_assets in public/build:
# la cartella (gitignored) deve esistere sull'host, altrimenti Docker non può crearla
mkdir -p public/build
