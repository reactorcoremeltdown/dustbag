#!/usr/bin/env bash

IFS=$'\n'
TMP=$(mktemp)
OUT="/var/lib/prometheus/node-exporter/check_file.prom"

{
    for f in $(yq -r '.files[].name' /etc/monitoring/prometheus_check-file.yml); do
        if [ -e "${f}" ]; then
            echo "file_exists{path=\"$f\"} 1"
        else
            echo "file_exists{path=\"$f\"} 0"
        fi
    done
} > ${TMP}
chmod 644 ${TMP}
mv ${TMP} ${OUT}
