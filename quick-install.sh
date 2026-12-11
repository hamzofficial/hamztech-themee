#!/usr/bin/env bash
# HAMZTECH Theme quick installer
# Usage:
#   curl -fsSL https://raw.githubusercontent.com/hamzofficial/hamztech-themee/main/quick-install.sh | sudo bash -s -- --chat
set -Eeuo pipefail

REPO="https://github.com/hamzofficial/hamztech-themee"
BRANCH="main"
INSTALL_CHAT=0
PANEL_DIR="${PANEL_DIR:-/var/www/pterodactyl}"

for arg in "$@"; do
  case "$arg" in
    --chat) INSTALL_CHAT=1 ;;
    --help|-h)
      cat <<'EOF'
HAMZTECH Theme quick installer

Usage:
  curl -fsSL https://raw.githubusercontent.com/hamzofficial/hamztech-themee/main/quick-install.sh | sudo bash
  curl -fsSL https://raw.githubusercontent.com/hamzofficial/hamztech-themee/main/quick-install.sh | sudo bash -s -- --chat

Options:
  --chat    Install the main theme and the Chat Room module.
  --help    Show this help.

Environment:
  PANEL_DIR  Pterodactyl panel directory (default: /var/www/pterodactyl)
  SHOP_URL   Shop Bot URL; if omitted, installer asks interactively.
EOF
      exit 0
      ;;
    *) echo "[x] Opsi tidak dikenal: $arg (gunakan --help)." >&2; exit 2 ;;
  esac
done

if [ "$(id -u)" -ne 0 ]; then
  echo "[x] Jalankan dengan sudo/root." >&2
  exit 1
fi
command -v curl >/dev/null 2>&1 || { echo "[x] curl belum terpasang." >&2; exit 1; }
command -v tar >/dev/null 2>&1 || { echo "[x] tar belum terpasang." >&2; exit 1; }

TMP_DIR="$(mktemp -d)"
cleanup() { rm -rf "$TMP_DIR"; }
trap cleanup EXIT

echo "=============================================="
echo "          HAMZTECH THEME INSTALLER"
echo "=============================================="
echo "[*] Mengunduh repository ${BRANCH}..."

curl -fLsS "https://github.com/hamzofficial/hamztech-themee/archive/refs/heads/${BRANCH}.tar.gz" -o "$TMP_DIR/theme.tar.gz"
tar -xzf "$TMP_DIR/theme.tar.gz" -C "$TMP_DIR"
REPO_DIR="$TMP_DIR/hamztech-themee-${BRANCH}"

[ -f "$REPO_DIR/install.sh" ] || { echo "[x] install.sh tidak ditemukan di arsip." >&2; exit 1; }
[ -f "$PANEL_DIR/artisan" ] || { echo "[x] Panel tidak ditemukan di $PANEL_DIR. Set PANEL_DIR=/lokasi/panel." >&2; exit 1; }

export PANEL_DIR
echo "[*] Menjalankan installer tema utama..."
bash "$REPO_DIR/install.sh"

if [ "$INSTALL_CHAT" -eq 1 ]; then
  [ -f "$REPO_DIR/chat-install.sh" ] || { echo "[x] chat-install.sh tidak ditemukan." >&2; exit 1; }
  echo "[*] Memasang modul Chat Room..."
  bash "$REPO_DIR/chat-install.sh"
fi

echo
echo "[✓] Proses instalasi HAMZTECH selesai."
