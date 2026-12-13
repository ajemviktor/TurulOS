alias ll='ls -alFh --color=auto'
alias la='ls -A --color=auto'
alias l='ls -CF --color=auto'
alias grep='grep --color=auto'
alias ip='ip -color=auto'
alias df='df -h'
alias free='free -h'
alias turul-clean='/usr/local/bin/turulos-clean'
alias turul-update='sudo /usr/local/bin/turulos-update'
alias turul-info='/usr/local/bin/turulos-hw-report'

_turul_git_branch() {
  local b
  b="$(git symbolic-ref --short HEAD 2>/dev/null || true)"
  [ -n "$b" ] && printf ' (%s)' "$b"
}
PS1='\[\033[1;36m\]\u@\h\[\033[0m\]:\[\033[1;34m\]\w\[\033[0;33m\]$(_turul_git_branch)\[\033[0m\]\$ '
