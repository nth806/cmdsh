################################################################################
CMD_DESC="Shopify theme command"
#&`echo_green t -ne` is alias of `echo_yellow "shopify theme" -ne`.
#
# List of theme command aliases:
#&  `echo_green "${EXEC_NAME} td" -ne` is alias of `echo_yellow "shopify theme dev" -ne`.
#&  `echo_green "${EXEC_NAME} tp" -ne` is alias of `echo_yellow "shopify theme push" -ne`.
#&  `echo_green "${EXEC_NAME} ti" -ne` is alias of `echo_yellow "shopify theme info" -ne`.
#&  `echo_green "${EXEC_NAME} tpull" -ne` is alias of `echo_yellow "shopify theme pull --store ${SHOP_STORE_NAME-[store name]}" -ne`.
################################################################################
function _run {
  if [ $1 = 't' ]
  then
    shift
    shopify theme "$@"
  fi

  if [ $1 = 'td' ]
  then
    shift
    shopify theme dev
    exit
  fi

  if [ $1 = 'tp' ]
  then
    shift
    shopify theme push
    exit
  fi

  if [ $1 = 'ti' ]
  then
    shift
    shopify theme info
    exit
  fi

  if [ $1 = 'tpull' ]
  then
    if [ -z $SHOP_STORE_NAME ]
    then
      cmn_exitAbnormal "Please set the SHOP_STORE_NAME environment variable in the .shop.env file!"
    fi
    shift
    shopify theme pull --store $SHOP_STORE_NAME
    exit
  fi
}
