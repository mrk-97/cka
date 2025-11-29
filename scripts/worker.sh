# On k8s-worker-1
# Use the join command you saved from Step 3.2

sudo kubeadm join 192.168.56.10:6443 \
  --token <your-token> \
  --discovery-token-ca-cert-hash sha256:<your-hash>

# If you lost the join command, generate a new one on master:
# vagrant ssh k8s-master
# kubeadm token create --print-join-command