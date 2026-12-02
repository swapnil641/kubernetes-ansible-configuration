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
    --output json |
  python3 -c '
import json, sys
ips = json.load(sys.stdin)
if len(ips) != 1 or not ips[0]:
    print("ERROR: Expected exactly one running Kubernetes control-plane.", file=sys.stderr)
    sys.exit(1)
print(ips[0])
'
)

cat <<INVENTORY
[kubernetes]
kubernetes_control_plane ansible_host=${K8S_PRIVATE_IP} ansible_user=ubuntu ansible_python_interpreter=/usr/bin/python3
INVENTORY
