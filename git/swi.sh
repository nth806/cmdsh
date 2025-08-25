################################################################################
CMD_DESC="Switch (github ssh) user, use (default) remote origin"
#
#&Need to declare in associated array env GIT_USERS: `echo_green "declare -A GIT_USERS" -ne`
#   GIT_USERS[user]='git@github.com "User Name" user@example.com'
#&  Default user GIT_USERS[`echo_green "_" -ne`]
#
#&`echo_green "${EXEC_NAME} ${CMD_NAME}" -ne` Switch to default user.
#&`echo_green "${EXEC_NAME} ${CMD_NAME} <user>" -ne` Switch to specified user.
#&`echo_green "${EXEC_NAME} ${CMD_NAME} -f" -ne` Re-commit with current actived user.
#&`echo_green "${EXEC_NAME} ${CMD_NAME} -f <user>" -ne` Switch to specified user and re-commit with that user author.
#
#&`echo_green "${EXEC_NAME} ${CMD_NAME} ?" -ne` Show actived user information.
#&`echo_green "${EXEC_NAME} ${CMD_NAME} -l" -ne` Show list of users.
################################################################################
function _run() {
  if [ "x${GIT_USERS[_]}" = "x" ]
  then
    cmn_exitAbnormal "No user defined in env GIT_USERS"
  fi

  COMMIT_WITH_AUTHOR=1
  if [ "x${1}" = "x" ]
  then
    __switch_user
    exit 0
  fi

  if [ "x${1}" = "x-l" ]
  then
    __list_users
    exit 0
  fi

  if [ "x${1}" = 'x?' ]
  then
    __actived_users
    exit 0
  fi

  if [ "x${1}" = 'x-f' ]
  then
    COMMIT_WITH_AUTHOR=0
    shift
  fi

  __switch_user $1
}

function __switch_user() {
  if [ ! `__check_gitworkingdir` ]; then
    cmn_exitAbnormal "Not in a git repository"
  fi

  local li l_user la_user l_swi=1 l_gitssh=`__get_gitssh`
  if [ "x${1}" = "x" ] && [ $COMMIT_WITH_AUTHOR -eq 0 ]; then
    for i in "${!GIT_USERS[@]}"; do
      eval "la_user=( ${GIT_USERS[$i]} )"
      if [ "x${la_user[0]}" = "x${l_gitssh}" ]; then
        li="${i}"
        break
      fi
    done

    if [ "x${li}" = "x" ]; then
      echo_red "Current git ssh '${l_gitssh}' not found in GIT_USERS"
      exit 1
    fi
  else
    li="${1:-_}"
    l_user="${GIT_USERS[$li]}"
    if [ "x$l_user" = "x" ]; then
      echo_red "Unknown user: ${li}"
      __list_users
      exit 1
    fi

    eval "la_user=( $l_user )"
    if [ "x${la_user[0]}" != "x${l_gitssh}" ]; then
      l_swi=0
      l_gitssh=${la_user[0]}
    fi
  fi

  local l_name="${la_user[1]}" l_email="${la_user[2]}"
  if [ $l_swi -eq 0 ]; then
    git config user.name "${l_name}"
    git config user.email "${l_email}"
    git remote set-url origin "${l_gitssh}:$(git config --get remote.origin.url | cut -d : -f 2)"
    echo_green "Switched to user: ${l_name}"
    if [ $COMMIT_WITH_AUTHOR -ne 0 ]
    then
      return
    fi
  elif [ $COMMIT_WITH_AUTHOR -ne 0 ]
  then
    echo "Already on user ${l_name}"
    return 0
  fi

  git commit --amend --no-edit --author="${l_name} <${l_email}>"
}

function __actived_users() {
  if [ ! `__check_gitworkingdir` ]; then
    cmn_exitAbnormal "Not in a git repository"
  fi

  local i la_user l_gitssh=`__get_gitssh`
  echo "Actived user:"
  for i in "${!GIT_USERS[@]}"; do
    la_user=( ${GIT_USERS[$i]} )
    if [ "x${la_user[0]}" = "x${l_gitssh}" ]; then
      echo_green "  ${i}" -ne; echo ": ${GIT_USERS[$i]}"
      break
    fi
  done
}

function __list_users() {
  local i idx la_user l_gitssh
  if [ `__check_gitworkingdir` ]; then
    l_gitssh=`__get_gitssh`
  fi

  for i in "${!GIT_USERS[@]}"; do
    idx=`printf %4s ${i}`
    la_user=( ${GIT_USERS[$i]} )
    if [ "x${la_user[0]}" = "x${l_gitssh}" ]; then
      echo_green "  ${idx}: ${GIT_USERS[$i]}"
    else
      echo "  ${idx}: ${GIT_USERS[$i]}"
    fi
  done
}

function __check_gitworkingdir() {
  if [ `git rev-parse --is-inside-work-tree 2> /dev/null` ]; then
    echo true
    return 0
  fi

  return 1
}

function __get_gitssh() {
  git config --get remote.origin.url | cut -d : -f 1
}
