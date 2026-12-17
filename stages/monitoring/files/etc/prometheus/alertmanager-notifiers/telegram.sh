#!/usr/bin/env bash

# Managed by https://git.rcmd.space/rcmd/dustbag

set -euo pipefail
p="$AM_PAYLOAD_FILE"

bot_token=`cat /etc/secrets/secrets.json | jq -r .secrets.telegram.bot_token`
chat_id=`cat /etc/secrets/secrets.json | jq -r .secrets.telegram.chat_id`

group_status=$(jq -r .status "${p}")          # firing | resolved
jq -c '.alerts[]' "$p" | while read -r a; do
  status=$(jq -r .status <<<"${a}")
  summary=$(jq -r '.annotations.summary // ""' <<<"${a}")
  status_emoji="❌❌❌"
  if [[ ${status} != "firing" ]]; then
    status_emoji="✅✅✅"
    summary=$(jq -r '.annotations.resolved_summary // ""' <<<"${a}")
  fi
  name=$(jq -r .labels.alertname <<<"${a}")
  inst=$(jq -r '.labels.instance // "-"' <<<"${a}")
  # Replace with your actual sender
  text="${status_emoji}\\nInstance: ${inst}\\nCheck name: ${name}\\nSummary: ${summary}"
  curl -X POST "https://api.telegram.org/bot${bot_token}/sendMessage" \
      -H 'Content-Type: application/json' \
      -d "{ \"chat_id\": \"${chat_id}\", \"text\": \"${text}\" }"
done
