#!/usr/bin/env bash
set -euo pipefail

TERRAFORM_DIR="$HOME/java-microservice-platform/kubeadm-ec2-project"

CONTROL_PLANE_IP=$(
  terraform -chdir="$TERRAFORM_DIR" output -json kubernetes_private_ips |
  python3 -c 'import json,sys; print(json.load(sys.stdin)["control-plane"])'
)

cat <<INVENTORY
[kubernetes]
kubernetes_control_plane ansible_host=${CONTROL_PLANE_IP} ansible_user=ubuntu ansible_python_interpreter=/usr/bin/python3
INVENTORY
