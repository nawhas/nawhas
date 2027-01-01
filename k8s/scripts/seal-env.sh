#!/usr/bin/env bash
set -euo pipefail

# Usage:
#   ./k8s/scripts/seal-env.sh <namespace> <secret-name> [--cert /path/to/pub.pem] < secrets.env
#
# Reads KEY=value lines from stdin and prints YAML-formatted SealedSecret
# `KEY: <ciphertext>` entries strictly scoped to <namespace>/<secret-name>.

if [[ $# -lt 2 ]]; then
  echo "Usage: $0 <namespace> <secret-name> [--cert /path/to/pub.pem] < secrets.env" >&2
  exit 1
fi

NAMESPACE="$1"
SECRET_NAME="$2"
shift 2

CERT_ARGS=()
while [[ $# -gt 0 ]]; do
  case "$1" in
    --cert)
      CERT_ARGS=(--cert "$2")
      shift 2
      ;;
    *)
      echo "Unknown option: $1" >&2
      exit 1
      ;;
  esac
done

if [[ ${#CERT_ARGS[@]} -eq 0 ]]; then
  CERT_ARGS=(--controller-name=sealed-secrets --controller-namespace=kube-system)
fi

while IFS= read -r line || [[ -n "$line" ]]; do
  [[ -z "$line" || "$line" == \#* ]] && continue
  if [[ "$line" != *=* ]]; then
    echo "Skipping invalid line (missing '=')." >&2
    exit 1
  fi
  key="${line%%=*}"
  value="${line#*=}"
  encrypted="$(printf '%s' "$value" | kubeseal "${CERT_ARGS[@]}" --raw --from-file=/dev/stdin --scope strict --namespace "$NAMESPACE" --name "$SECRET_NAME")"
  printf '%s: "%s"\n' "$key" "$encrypted"
done
