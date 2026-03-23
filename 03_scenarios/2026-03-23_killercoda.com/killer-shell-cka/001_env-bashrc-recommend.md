```bash
alias k=kubectl
source /etc/bash_completion
source <(kubectl completion bash)
complete -o default -F __start_kubectl k

#PATH=$PATH:/usr/local/go/bin
#PATH=$PATH:/snap/bin
```
