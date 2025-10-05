#!/usr/bin/env bash
# sendTelegram v1.0
# Maintainer: ekojs999

DEFAULT_CONF="/etc/sendTelegram.conf"
CONF_FILE="$DEFAULT_CONF"

# --- Ambil & hapus opsi --conf ---
ARGS=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --conf)
      shift
      CONF_FILE="$1"
      ;;
    --conf=*)
      CONF_FILE="${1#--conf=}"
      ;;
    *)
      ARGS+=("$1")
      ;;
  esac
  shift
done
set -- "${ARGS[@]}"

# --- Pastikan file konfigurasi ada ---
if [[ ! -f "$CONF_FILE" ]]; then
  echo "TOKEN=" > "$CONF_FILE"
  echo "TO=" >> "$CONF_FILE"
fi

# --- Fungsi konfigurasi ---
get_conf() { grep -E "^$1=" "$CONF_FILE" | cut -d'=' -f2-; }

set_conf() {
  local key="$1"
  local value="$2"
  if grep -qE "^$key=" "$CONF_FILE"; then
    sudo sed -i "s|^$key=.*|$key=$value|" "$CONF_FILE"
  else
    echo "$key=$value" | sudo tee -a "$CONF_FILE" >/dev/null
  fi
}

TOKEN=$(get_conf "TOKEN")
DEFAULT_TO=$(get_conf "TO")

send_message() {
  local chat_id="$1"
  local text="$2"
  curl -s -X POST "https://api.telegram.org/bot${TOKEN}/sendMessage" \
       -d chat_id="$chat_id" \
       -d text="$text" \
       -d parse_mode="HTML" >/dev/null
}

# --- Mode set konfigurasi ---
if [[ "$1" == "set" ]]; then
  shift
  case "$1" in
    token)
      shift
      [[ -z "$1" ]] && { echo "❌ Token tidak boleh kosong"; exit 1; }
      set_conf "TOKEN" "$1"
      echo "✅ Token disimpan ke $CONF_FILE"
      exit 0
      ;;
    to)
      shift
      [[ -z "$1" ]] && { echo "❌ ID tidak boleh kosong"; exit 1; }
      set_conf "TO" "$1"
      echo "✅ Daftar penerima disimpan ke $CONF_FILE"
      exit 0
      ;;
    *)
      echo "Gunakan: sendTelegram set token [TOKEN]  atau  sendTelegram set to [id1,id2]"
      exit 0
      ;;
  esac
fi

# --- Mode kirim pesan ---
if [[ "$1" == "--to" ]]; then
  shift
  TO_ID="$1"
  shift
  [[ "$1" == "--message" ]] && shift
  MESSAGE="$*"
else
  TO_ID="$DEFAULT_TO"
  MESSAGE="$*"
fi

# --- Validasi ---
[[ -z "$TOKEN" ]] && { echo "❌ TOKEN belum diatur di $CONF_FILE"; exit 1; }
[[ -z "$MESSAGE" ]] && { echo "❌ Pesan kosong."; exit 1; }

# --- Kirim pesan ---
IFS=',' read -r -a IDS <<< "$TO_ID"
for id in "${IDS[@]}"; do
  echo "📨 Mengirim ke $id..."
  send_message "$id" "$MESSAGE"
done
echo "✅ Pesan terkirim menggunakan konfigurasi: $CONF_FILE"
