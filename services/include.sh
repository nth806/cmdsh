if [ "x$SERVICE_DIR" == "x" ]; then
  echo "Need to configure SERVICE_DIR environment variable!"
  exit 1
fi

if [ "x$DATA_DIR" == "x" ]; then
  echo "Need to configure DATA_DIR environment variable!"
  exit 1
fi

RUN_DIR=$BASE_DIR/run
BASE_NAME=`basename $0`

PID_FILE=$RUN_DIR/${BASE_NAME}.pid
LOG_DIR=$SERVICE_DIR/logs
LOG_FILE=$LOG_DIR/${BASE_NAME}.log

. $BASE_DIR/functions.sh

if [ "x$1" = "x" ]
then
  echo "Please input $BASE_NAME action!"
  exit 1
fi

case "$1" in
  'tail')
    tail -f $LOG_FILE
    exit
    ;;

  'log')
    open $LOG_FILE
    exit
    ;;

  'status')
    PROCESS_ID=`getProcessId`
    if [ "x$PROCESS_ID" != "x" ]
    then
      echo "Server is running process id ${PROCESS_ID}"
    else
      echo "Server stopped"
    fi
    exit
    ;;
esac
