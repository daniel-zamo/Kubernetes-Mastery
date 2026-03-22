#!/bin/bash

# ==============================================================================
# Script: 005_manage_snapshots.sh
# Uso: ./005_manage_snapshots.sh {save|restore|list} [nombre_snapshot]
# ==============================================================================

readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
readonly FILE_NODES="${SCRIPT_DIR}/nodes.csv"
readonly ACTION=$1
readonly SNAP_NAME=${2:-"fresh-install"}

function manage_snap() {
    local hostname=$1
    case $ACTION in
        save)
            echo "--- Creando snapshot [$SNAP_NAME] para $hostname ---"
            virsh snapshot-create-as "$hostname" "$SNAP_NAME" "Estado del laboratorio: $SNAP_NAME" --atomic
            ;;
        restore)
            echo "--- Revirtiendo $hostname a [$SNAP_NAME] ---"
            virsh snapshot-revert "$hostname" "$SNAP_NAME"
            ;;
        list)
            echo "--- Snapshots para $hostname ---"
            virsh snapshot-list "$hostname"
            ;;
    esac
}

# --- Main ---
[[ -z "$ACTION" ]] && { echo "Uso: $0 {save|restore|list} [nombre]"; exit 1; }

tail -n +2 "${FILE_NODES}" | while IFS=',' read -r hostname ram vcpus ip; do
    manage_snap "$hostname"
done
