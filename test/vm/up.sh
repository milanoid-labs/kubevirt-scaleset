#!/usr/bin/env bash
# Boots the runner VM vm-test-1 from a published image, without the scaler (see README.md).
# Usage: test/vm/up.sh <image>     e.g. 192.168.1.204:8081/docker-hosted/homelab-runner-vm:<tag>@sha256:<digest>
# Needs an admin kubeconfig (it creates a namespace) and gh with org admin rights (JIT config).
# Clean up with: kubectl delete namespace vm-test
set -euo pipefail

IMAGE=${1:?usage: $0 <image>, the reference from the vm-image run summary}
[[ $IMAGE == *@sha256:* ]] || { echo "pin the image by digest: <tag>@sha256:<digest>" >&2; exit 1; }
dir=$(cd "$(dirname "$0")" && pwd)

# First, so a cluster without admin rights fails before a runner is registered.
kubectl create namespace vm-test

# The JIT config is a credential: it only goes into the Secret, never to the terminal.
JIT_CONFIG=$(gh api -X POST orgs/milanoid-labs/actions/runners/generate-jitconfig \
  -f name=vm-test-1 -F runner_group_id=1 -f 'labels[]=homelab-runners-vm-test' -f work_folder=_work \
  -q .encoded_jit_config)
sed "s|\${JIT_CONFIG}|$JIT_CONFIG|" "$dir/user-data.tmpl" |
  kubectl -n vm-test create secret generic vm-test-1-userdata --from-file=userdata=/dev/stdin
unset JIT_CONFIG

sed "s|IMAGE|$IMAGE|" "$dir/vmi.yaml" | kubectl apply -f -
kubectl -n vm-test get vmi
echo "Now run VM smoke: gh workflow run vm-smoke.yaml -R milanoid-labs/kubevirt-scaleset -f runs-on=homelab-runners-vm-test"
