# On k8s-master
sudo kubeadm init \
  --apiserver-advertise-address=192.168.56.10 \
  --pod-network-cidr=10.244.0.0/16 \
  --node-name k8s-master 2&1 > init.txt

# ⚠️ IMPORTANT: Save the output!
# You'll see something like:
#
# kubeadm join 192.168.56.10:6443 --token abcdef.1234567890abcdef \
#   --discovery-token-ca-cert-hash sha256:xxxxxxxxxxxx
#
# SAVE THIS COMMAND! You'll need it for worker nodes.

# Still on k8s-master
mkdir -p $HOME/.kube
sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config

# Verify
kubectl get nodes

# Should show:
# NAME         STATUS     ROLES           AGE   VERSION
# k8s-master   NotReady   control-plane   30s   v1.28.0
#
# NotReady is expected - we haven't installed a CNI plugin yet

# On k8s-master
kubectl apply -f https://raw.githubusercontent.com/projectcalico/calico/v3.26.1/manifests/calico.yaml

# Wait for Calico pods to be ready (takes 2-3 minutes)
watch kubectl get pods -n kube-system

# Press Ctrl+C when all pods show Running

# Verify master is now Ready
kubectl get nodes
# NAME         STATUS   ROLES           AGE     VERSION
# k8s-master   Ready    control-plane   3m30s   v1.28.0

# On k8s-master

# Install metrics-server (for kubectl top)
kubectl apply -f https://github.com/kubernetes-sigs/metrics-server/releases/latest/download/components.yaml

# Patch metrics-server for testing (insecure TLS)
kubectl patch deployment metrics-server -n kube-system --type='json' -p='[
  {
    "op": "add",
    "path": "/spec/template/spec/containers/0/args/-",
    "value": "--kubelet-insecure-tls"
  }
]'

# Wait for metrics-server to be ready
kubectl wait --for=condition=ready pod -l k8s-app=metrics-server -n kube-system --timeout=120s

# Test
kubectl top nodes
kubectl top pods -A

# Setup bash completion and aliases
cat <<'ALIAS' >> ~/.bashrc
alias k=kubectl
alias kgp='kubectl get pods'
alias kgs='kubectl get svc'
alias kgn='kubectl get nodes'
alias kd='kubectl describe'
alias kl='kubectl logs'
alias kex='kubectl exec -it'

export EDITOR=vim
export KUBE_EDITOR=vim

source <(kubectl completion bash)
complete -o default -F __start_kubectl k
ALIAS

source ~/.bashrc