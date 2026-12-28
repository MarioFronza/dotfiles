source ~/.config/zsh/shell
source ~/.config/zsh/init
source ~/.config/zsh/envs
source ~/.config/zsh/aliases
source ~/.config/zsh/functions
source ~/.config/zsh/prompt
source ~/.config/zsh/bindkeys
[[ $OSTYPE == linux* ]] && source ~/.config/zsh/linux
[[ -r ~/.config/zsh/secrets ]] && source ~/.config/zsh/secrets
