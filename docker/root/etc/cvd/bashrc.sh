# ============================================================
#  Cloud Virtual Desktop - terminal setup
#  Loaded every time a terminal opens inside the desktop.
# ============================================================

# Only for interactive terminals
case $- in *i*) ;; *) return ;; esac

# Custom prompt: user@cloud-desktop:folder$
PS1='\[\033[1;32m\]\u@cloud-desktop\[\033[0m\]:\[\033[1;34m\]\w\[\033[0m\]\$ '

# Short aliases for the project commands
alias info='cvd info'
alias usage='cvd usage'
alias apps='cvd apps'

# Welcome banner
[ -x /usr/local/bin/cvd ] && /usr/local/bin/cvd banner
