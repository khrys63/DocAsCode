#!/bin/sh

# Répertoire contenant les fichiers .typ
SRC="./"  # ou spécifiez un chemin comme "/chemin/vers/repertoire"
DEST="./build"

[ -d "$DEST" ] || mkdir -p "$DEST"

# Boucle sur chaque fichier .typ dans le répertoire
for fichier in "$SRC"/*.typ; do
  # Vérifie si le fichier existe (pour éviter les erreurs si aucun .typ n'est présent)
  if [[ -f "$fichier" ]]; then
    echo "Traitement de : $fichier"
    typst compile --font-path ./asset/fonts/ "$fichier" "build/$(basename "${fichier%.typ}.pdf")"
  fi
done


