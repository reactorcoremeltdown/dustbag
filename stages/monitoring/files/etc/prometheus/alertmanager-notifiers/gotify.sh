#!/usr/bin/env bash

# Managed by https://git.rcmd.space/rcmd/dustbag

set -euo pipefail
p="$AM_PAYLOAD_FILE"

bot_token=`cat /etc/secrets/secrets.json | jq -r .secrets.telegram.bot_token`
chat_id=`cat /etc/secrets/secrets.json | jq -r .secrets.telegram.chat_id`

group_status=$(jq -r .status "${p}")          # firing | resolved
jq -c '.alerts[]' "$p" | while read -r a; do
  status=$(jq -r .status <<<"${a}")
  status_emoji="❌❌❌"
  bot_token=` jq -r '.secrets."gotify-ng"[] | select( .name == "critical" ) | .token' /etc/secrets/secrets.json `
  summary=$(jq -r '.annotations.summary // ""' <<<"${a}")


  case ${status} in
    "resolved")
      status_emoji="✅✅✅"
      bot_token=` jq -r '.secrets."gotify-ng"[] | select( .name == "ok" ) | .token' /etc/secrets/secrets.json `
      summary=$(jq -r '.annotations.resolved_summary // ""' <<<"${a}")
      ;;
    "firing")
      status_emoji="❌❌❌"
      bot_token=` jq -r '.secrets."gotify-ng"[] | select( .name == "critical" ) | .token' /etc/secrets/secrets.json `
      summary=$(jq -r '.annotations.summary // ""' <<<"${a}")
      ;;
  esac

  name=$(jq -r .labels.alertname <<<"${a}")
  inst=$(jq -r '.labels.instance // "-"' <<<"${a}")
  # Replace with your actual sender
  text="${status_emoji}\\nInstance: ${inst}\\nCheck name: ${name}\\nSummary: ${summary}"
  curl -s -XPOST \
      --header "Content-Type: application/json" \
      "https://notifications.rcmd.space/message?token=${bot_token}" \
      --data "{ \"message\": \"${text}\", \"title\": \"WTFD\", \"priority\": 5 }"
done
