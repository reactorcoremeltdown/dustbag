#!/usr/bin/env bash

source /etc/monitoring/plugins/okfail.sh

MESSAGE=""
if [[ ${DEFAULT_MESSAGE} != "" ]]; then
	MESSAGE="${DEFAULT_MESSAGE}"
else
	MESSAGE="File ${OPTION} is in place"
fi

if [[ -f ${OPTION} ]]; then
	ok "File ${OPTION} is in place"
else
	fail "File ${OPTION} is not in place!" "$DESCRIPTION" "$ENVIRONMENT"
fi
