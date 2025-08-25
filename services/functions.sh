function getProcessId () {
  if [ -f $PID_FILE ]
  then
    local PROCESS_ID=$(<${PID_FILE})
    /bin/ps -p $PROCESS_ID 2>/dev/null >/dev/null
    if [ $? -eq 0 ]
    then
      echo $PROCESS_ID
    else
      /bin/rm -rf $PID_FILE
    fi
  fi
}

function getStatusLogFile () {
  local status=`stat -F $LOG_FILE`
  echo $status
}

function stopService () {
    if [ "x$PROCESS_ID" = "x" ]; then
      echo "Server stopped"
      return
    fi

    echo "Stop Server..."
    /bin/kill $PROCESS_ID
    local status=$?
    while [ $status -eq 0 ]
    do
      sleep 1
      /bin/ps -p $PROCESS_ID 2>/dev/null >/dev/null
      status=$?
    done

    sleep 1
    /bin/rm -f $PID_FILE
    echo "Done"
}
