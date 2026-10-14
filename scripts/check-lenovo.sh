#!/usr/bin/env bash
# Checa se o Lenovo (automation, 192.168.15.3) esta acessivel na rede, avisando
# no Telegram quando cair ou voltar. Roda no Dell de proposito: o Prometheus
# do proprio Lenovo nao consegue avisar sobre a queda dele mesmo, entao a
# checagem precisa vir de fora.
set -uo pipefail

ALVO="192.168.15.3"
STATE_FILE="/home/leonardo/.config/homelab-alerts/lenovo-check-state"
TOKEN_FILE="/home/leonardo/.config/homelab-alerts/telegram-bot-token"
CHAT_ID="1502666572"
LIMIAR=5   # checagens seguidas falhando = ~10min (timer roda a cada 2min)

mkdir -p "$(dirname "$STATE_FILE")"
[ -f "$STATE_FILE" ] || echo "0 ok" > "$STATE_FILE"
read -r FALHAS ESTADO < "$STATE_FILE"

enviar_telegram() {
  local texto="$1"
  local token
  token=$(cat "$TOKEN_FILE")
  curl -s -X POST "https://api.telegram.org/bot${token}/sendMessage" \
    -d "chat_id=${CHAT_ID}" \
    -d "parse_mode=HTML" \
    --data-urlencode "text=${texto}" > /dev/null
}

if ping -c 2 -W 3 "$ALVO" > /dev/null 2>&1; then
  if [ "$ESTADO" = "down" ]; then
    enviar_telegram "🟢 <b>RESOLVIDO</b> - Lenovo (automation) voltou a responder na rede."
  fi
  echo "0 ok" > "$STATE_FILE"
else
  FALHAS=$((FALHAS + 1))
  if [ "$FALHAS" -ge "$LIMIAR" ] && [ "$ESTADO" != "down" ]; then
    enviar_telegram "🔴 <b>ALERTA ATIVO</b> - Lenovo (automation) sem resposta na rede há cerca de $((LIMIAR * 2)) minutos. Pode estar desligado."
    echo "$FALHAS down" > "$STATE_FILE"
  else
    echo "$FALHAS $ESTADO" > "$STATE_FILE"
  fi
fi
