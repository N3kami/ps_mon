#!/bin/bash

PS_NAME="test"
LOG_FILE="/var/log/monitoring.log"
API_URL="https://test.com/monitoring/test/api"
PID_KEEPER="/tmp/monitoring-pid-keeper"


if [[ -f "$PID_KEEPER" ]]; then
	PID="$(cat $PID_KEEPER)"
else
	PID="0"
fi

if [[ ! "$PID" == 0 && $(pgrep "$PS_NAME" | head -1) -ne "$PID" ]]; then
	PID=$(pgrep "$PS_NAME" | head -1 )
	echo "$PID" > "$PID_KEEPER"
	echo "$(date '+%d.%m.%y %H:%M:%S')	[WARN]	The process $PS_NAME has been restarted" >> $LOG_FILE
fi

if [[ $? ]]; then
	RC=$(curl -Is "$API_URL" 2>/dev/null | head -1 | awk '{print $2}')
	if [[ -z "$RC" ]]; then
		echo "$(date '+%d.%m.%y %H:%M:%S')	[ERR]	Server did not answer" >> $LOG_FILE
	elif [[ ! rc =~ '^2[0-9]\{2\}$' ]]; then
		echo "$(date '+%d.%m.%y %H:%M:%S')	[ERR]	Server is not available, return code is [$RC]" >> $LOG_FILE
	fi
fi
