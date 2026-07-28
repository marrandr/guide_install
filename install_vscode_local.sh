#!/usr/bin/env bash
#
# install_vscode_local.sh
#
# Installe VS Code (Stable, x64) localement dans $HOME/.local sans droits root,
# et configure la commande `code` pour le shell zsh.
#
# Usage:
#   chmod +x install_vscode_local.sh
#   ./install_vscode_local.sh
#
set -euo pipefail

# --- Configuration ---
INSTALL_DIR="${HOME}/.local/share/vscode"
BIN_DIR="${HOME}/.local/bin"
TMP_DIR="$(mktemp -d)"
ARCHIVE="${TMP_DIR}/vscode.tar.gz"
DOWNLOAD_URL="https://code.visualstudio.com/sha/download?build=stable&os=linux-x64"

cleanup() {
    rm -rf "${TMP_DIR}"
}
trap cleanup EXIT

echo "==> Création des répertoires d'installation..."
mkdir -p "${INSTALL_DIR}"
mkdir -p "${BIN_DIR}"

echo "==> Téléchargement de VS Code (peut prendre quelques minutes)..."
if command -v curl >/dev/null 2>&1; then
    curl -fL "${DOWNLOAD_URL}" -o "${ARCHIVE}"
elif command -v wget >/dev/null 2>&1; then
    wget -O "${ARCHIVE}" "${DOWNLOAD_URL}"
else
    echo "Erreur : ni curl ni wget n'est disponible. Installez-en un (sans sudo si possible via conda/pip) et relancez le script." >&2
    exit 1
fi

echo "==> Extraction de l'archive dans ${INSTALL_DIR}..."
# On vide le dossier d'installation au cas où une ancienne version y traînerait
rm -rf "${INSTALL_DIR:?}/"*
tar -xzf "${ARCHIVE}" -C "${INSTALL_DIR}" --strip-components=1

echo "==> Création du lien symbolique 'code' dans ${BIN_DIR}..."
ln -sf "${INSTALL_DIR}/bin/code" "${BIN_DIR}/code"

# --- Configuration du PATH pour zsh ---
ZSHRC="${HOME}/.zshrc"
PATH_LINE='export PATH="$HOME/.local/bin:$PATH"'

if [ -f "${ZSHRC}" ] && grep -qF "${PATH_LINE}" "${ZSHRC}"; then
    echo "==> ${BIN_DIR} est déjà dans le PATH de ${ZSHRC}."
else
    echo "==> Ajout de ${BIN_DIR} au PATH dans ${ZSHRC}..."
    {
        echo ""
        echo "# Ajouté par install_vscode_local.sh"
        echo "${PATH_LINE}"
    } >> "${ZSHRC}"
fi

echo ""
echo "=================================================================="
echo " Installation terminée."
echo " Binaire VS Code : ${INSTALL_DIR}/bin/code"
echo " Lien créé       : ${BIN_DIR}/code"
echo ""
echo " Pour que la commande 'code' soit reconnue immédiatement, lance :"
echo "   source ~/.zshrc"
echo " (ou ouvre un nouveau terminal)."
echo "=================================================================="
