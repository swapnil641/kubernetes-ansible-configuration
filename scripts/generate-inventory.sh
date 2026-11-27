#!/usr/bin/env bash
set -euo pipefail

AWS_REGION="${AWS_REGION:-ap-southeast-2}"

K8S_PRIVATE_IP=$(
  aws ec2 describe-instances \
    --region "$AWS_REGION" \
    --filters \
      "Name=tag:Name,Values=kube-control-plane" \
      "Name=instance-state-name,Values=running" \
    --query 'Reservations[].Instances[].PrivateIpAddress' \
    --output text
)

if [[ -z "$K8S_PRIVATE_IP" || "$K8S_PRIVATE_IP" == "None" ||
      "$K8S_PRIVATE_IP" == *$'\t'* || "$K8S_PRIVATE_IP" == *' '* ]]; then
  echo "ERROR: Expected exactly one running Kubernetes control-plane." >&2
  exit 1
fi

cat <<INVENTORY
[kubernetes]
kubernetes_control_plane ansible_host=${K8S_PRIVATE_IP} ansible_user=ubuntu ansible_python_interpreter=/usr/bin/python3
INVENTORY
