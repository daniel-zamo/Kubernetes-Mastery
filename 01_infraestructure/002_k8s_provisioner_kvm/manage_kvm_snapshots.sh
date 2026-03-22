#!/bin/bash

# ==============================================================================
# Script: manage_kvm_snapshots.sh
# Descripción: Gestión atómica de snapshots para el clúster K8s.
# Requisito: Debe ejecutarse como ROOT.
# Uso: ./manage_kvm_snapshots.sh {save|restore|delete|list} [nombre_snapshot]
# ==============================================================================

# 1. VERIFICACIÓN DE SUPERUSUARIO (Root Check)
if [[ $EUID -ne 0 ]]; then
   echo "ERROR: Este script debe ejecutarse con privilegios de ROOT (sudo)."
   exit 1
fi

# 2. DETERMINACIÓN DINÁMICA DE PATHS
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
# Referencia al CSV del provisionador (Fuente única de verdad)
readonly FILE_CSV="${SCRIPT_DIR}/create_kvm_kubeadm_node.csv"

# 3. VARIABLES DE ACCIÓN
readonly ACTION=$1
readonly SNAP_NAME=${2:-"fresh-install"}

# 4. VALIDACIÓN DE ENTRADA
if [[ -z "$ACTION" ]]; then
    echo "Uso: $0 {save|restore|delete|list} [nombre_snapshot]"
    exit 1
fi

if [[ ! -f "$FILE_CSV" ]]; then
    echo "ERROR: No se encontró el archivo de referencia [${FILE_CSV}]."
    exit 1
fi

# 5. FUNCIÓN DE GESTIÓN ATÓMICA
function manage_snap() {
    local hostname=$1
    
    # Verificar si el dominio existe antes de operar
    if ! virsh dominfo "${hostname}" &>/dev/null; then
        echo "[SKIP] Nodo ${hostname} no encontrado."
        return
    fi

    case $ACTION in
        save)
            echo ">>> [SAVE] Creando snapshot [$SNAP_NAME] para $hostname..."
            virsh snapshot-create-as "$hostname" "$SNAP_NAME" "Checkpoint: $SNAP_NAME" --atomic
            ;;
        restore)
            echo ">>> [RESTORE] Revirtiendo $hostname al punto [$SNAP_NAME]..."
            virsh snapshot-revert "$hostname" "$SNAP_NAME"
            ;;
        delete)
            echo ">>> [DELETE] Eliminando snapshot [$SNAP_NAME] de $hostname..."
            virsh snapshot-delete "$hostname" "$SNAP_NAME"
            ;;
        list)
            echo ">>> Snapshots activos para $hostname:"
            virsh snapshot-list "$hostname"
            ;;
        *)
            echo "Acción no válida: $ACTION"
            exit 1
            ;;
    esac
}

# 6. ITERACIÓN SOBRE EL CSV
tail -n +2 "${FILE_CSV}" | while IFS=',' read -r hostname ram vcpus ip; do
    manage_snap "$hostname"
done

echo "----------------------------------------------------------------"
echo "OPERACIÓN DE SNAPSHOT [$ACTION] FINALIZADA"
echo "----------------------------------------------------------------"
