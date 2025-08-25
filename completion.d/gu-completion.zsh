##compdef gu gsh gcm
# zsh completion wrapper for gu - an extension of core Git
#
# Copyright (c) 2012-2020 Felipe Contreras <felipe.contreras@gmail.com>
#
# The recommended way to install this script is to make a copy of it as a
# file named '_gu' inside any directory in your fpath.
#
# For example, create a directory '~/.zsh/', copy this file to '~/.zsh/_gu',
# and then add the following to your ~/.zshrc file:
#
#  fpath=(~/.zsh $fpath)
#
# You need gu's bash completion script installed. By default bash-completion's
# location will be used (e.g. pkg-config --variable=completionsdir bash-completion).
#
# If your bash completion script is somewhere else, you can specify the
# location in your ~/.zshrc:
#
#  zstyle ':completion:*:*:gu:*' script ~/.gu-completion.bash
#

zstyle -T ':completion:*:*:gu:*' tag-order && \
  zstyle ':completion:*:*:gu:*' tag-order 'common-commands'

zstyle -s ":completion:*:*:gu:*" script script
if [ -z "$script" ]; then
  local -a locations
  local e bash_completion

  bash_completion="$COMMAND_DIR/cmdsh/completion.d"

  locations=(
    "$(dirname ${funcsourcetrace[1]%:*})"/gu-completion.bash
    "$bash_completion/gu-completion.bash"
  )
  for e in $locations; do
    test -f $e && script="$e" && break
  done
fi

local old_complete="$functions[complete]"
functions[complete]=:
gu_SOURCING_ZSH_COMPLETION=y . "$script"
functions[complete]="$old_complete"

__gucomp ()
{
  emulate -L zsh

  local cur_="${3-$cur}"

  case "$cur_" in
  --*=)
    ;;
  --no-*)
    local c IFS=$' \t\n'
    local -a array
    for c in ${=1}; do
      if [[ $c == "--" ]]; then
        continue
      fi
      c="$c${4-}"
      case $c in
      --*=|*.) ;;
      *) c="$c " ;;
      esac
      array+=("$c")
    done
    compset -P '*[=:]'
    compadd -Q -S '' -p "${2-}" -a -- array && _ret=0
    ;;
  *)
    local c IFS=$' \t\n'
    local -a array
    for c in ${=1}; do
      if [[ $c == "--" ]]; then
        c="--no-...${4-}"
        array+=("$c ")
        break
      fi
      c="$c${4-}"
      case $c in
      --*=|*.) ;;
      *) c="$c " ;;
      esac
      array+=("$c")
    done
    compset -P '*[=:]'
    compadd -Q -S '' -p "${2-}" -a -- array && _ret=0
    ;;
  esac
}

__gucomp_direct ()
{
  emulate -L zsh

  compset -P '*[=:]'
  compadd -Q -S '' -- ${(f)1} && _ret=0
}

__gucomp_nl ()
{
  emulate -L zsh

  compset -P '*[=:]'
  compadd -Q -S "${4- }" -p "${2-}" -- ${(f)1} && _ret=0
}

__gucomp_file ()
{
  emulate -L zsh

  compset -P '*[=:]'
  compadd -f -p "${2-}" -- ${(f)1} && _ret=0
}

__gucomp_direct_append ()
{
  __gucomp_direct "$@"
}

__gucomp_nl_append ()
{
  __gucomp_nl "$@"
}

__gucomp_file_direct ()
{
  __gucomp_file "$1" ""
}

_gu_zsh ()
{
  __gucomp "v1.1"
}

__gu_complete_command ()
{
  emulate -L zsh

  local command="$1"
  local completion_func="_gu_${command//-/_}"
  if (( $+functions[$completion_func] )); then
    emulate ksh -c $completion_func
    return 0
  else
    return 1
  fi
}

__gu_zsh_bash_func ()
{
  emulate -L ksh

  local command=$1

  __gu_complete_command "$command" && return

  local expansion=$(__gu_aliased_command "$command")
  if [ -n "$expansion" ]; then
    words[1]=$expansion
    __gu_complete_command "$expansion"
  fi
}

__gu_zsh_cmd_common ()
{
  local -a list
  list=(
  add:'add file contents to the index'
  bisect:'find by binary search the change that introduced a bug'
  branch:'list, create, or delete branches'
  checkout:'checkout a branch or paths to the working tree'
  clone:'clone a repository into a new directory'
  commit:'record changes to the repository'
  diff:'show changes between commits, commit and working tree, etc'
  fetch:'download objects and refs from another repository'
  grep:'print lines matching a pattern'
  init:'create an empty Git repository or reinitialize an existing one'
  log:'show commit logs'
  merge:'join two or more development histories together'
  mv:'move or rename a file, a directory, or a symlink'
  pull:'fetch from and merge with another repository or a local branch'
  push:'update remote refs along with associated objects'
  rebase:'forward-port local commits to the updated upstream head'
  reset:'reset current HEAD to the specified state'
  restore:'restore working tree files'
  rm:'remove files from the working tree and from the index'
  show:'show various types of objects'
  status:'show the working tree status'
  switch:'switch branches'
  tag:'create, list, delete or verify a tag object signed with GPG')
  _describe -t common-commands 'common commands' list && _ret=0
}

__gu_zsh_cmd_alias ()
{
  local -a list
  list=(${${(0)"$(git config -z --get-regexp '^alias\.*')"}#alias.})
  list=(${(f)"$(printf "%s:alias for '%s'\n" ${(f@)list})"})
  _describe -t alias-commands 'aliases' list && _ret=0
}

__gu_zsh_cmd_all ()
{
  local -a list
  emulate ksh -c __gu_compute_all_commands
  list=( ${=__gu_all_commands} )
  _describe -t all-commands 'all commands' list && _ret=0
}

__gu_zsh_main ()
{
  local curcontext="$curcontext" state state_descr line
  typeset -A opt_args
  local -a orig_words

  orig_words=( ${words[@]} )

  _arguments -C \
    '(-p --paginate --no-pager)'{-p,--paginate}'[pipe all output into ''less'']' \
    '(-p --paginate)--no-pager[do not pipe git output into a pager]' \
    '--git-dir=-[set the path to the repository]: :_directories' \
    '--bare[treat the repository as a bare repository]' \
    '(- :)--version[prints the git suite version]' \
    '--exec-path=-[path to where your core git programs are installed]:: :_directories' \
    '--html-path[print the path where git''s HTML documentation is installed]' \
    '--info-path[print the path where the Info files are installed]' \
    '--man-path[print the manpath (see `man(1)`) for the man pages]' \
    '--work-tree=-[set the path to the working tree]: :_directories' \
    '--namespace=-[set the git namespace]' \
    '--no-replace-objects[do not use replacement refs to replace git objects]' \
    '(- :)--help[prints the synopsis and a list of the most commonly used commands]: :->arg' \
    '(-): :->command' \
    '(-)*:: :->arg' && return

  case $state in
  (command)
    _tags common-commands alias-commands all-commands
    while _tags; do
      _requested common-commands && __gu_zsh_cmd_common
      _requested alias-commands && __gu_zsh_cmd_alias
      _requested all-commands && __gu_zsh_cmd_all
      let _ret || break
    done
    ;;
  (arg)
    local command="${words[1]}" __gu_dir __gu_cmd_idx=1

    if (( $+opt_args[--bare] )); then
      __gu_dir='.'
    else
      __gu_dir=${opt_args[--git-dir]}
    fi

    (( $+opt_args[--help] )) && command='help'

    words=( ${orig_words[@]} )

    __gu_zsh_bash_func $command
    ;;
  esac
}

_gu ()
{
  local _ret=1
  local cur cword prev
  local __gu_repo_path

  cur=${words[CURRENT]}
  prev=${words[CURRENT-1]}
  let cword=CURRENT-1

  if (( $+functions[__${service}_zsh_main] )); then
    __${service}_zsh_main
  elif (( $+functions[__${service}_main] )); then
    emulate ksh -c __${service}_main
  elif (( $+functions[_${service}] )); then
    emulate ksh -c _${service}
  elif ((  $+functions[_${service//-/_}] )); then
    emulate ksh -c _${service//-/_}
  fi

  let _ret && _default && _ret=0
  return _ret
}

_gu
