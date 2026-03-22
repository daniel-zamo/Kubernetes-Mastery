#!/bin/bash

# ==============================================================================
# Script: cleanup_kvm_kubeadm_node.sh
# Descripción: Limpieza de laboratorios KVM.
# Requisito: Debe ejecutarse como ROOT.
# ==============================================================================

# 1. VERIFICACIÓN DE SUPERUSUARIO
if [[ $EUID -ne 0 ]]; then
   echo "ERROR: Este script debe ejecutarse con privilegios de ROOT (sudo)."
   exit 1
fi

# 2. DETERMINACIÓN DE RUTAS
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
# Apuntamos al CSV del provisionador por convención
readonly FILE_CSV="${SCRIPT_DIR}/create_kvm_kubeadm_node.csv"

# 3. VALIDACIÓN
if [[ ! -f "$FILE_CSV" ]]; then
    echo "ERROR: No se encontró el archivo de referencia [${FILE_CSV}]."
    exit 1
fi

# 4. LIMPIEZA
tail -n +2 "${FILE_CSV}" | while IFS=',' read -r hostname ram vcpus ip; do
    echo ">>> LIMPIANDO RECURSOS: ${hostname}"

    if virsh dominfo "${hostname}" &>/dev/null; then
        # Forzar apagado si está corriendo
        virsh destroy "${hostname}" 2>/dev/null
        # Borrar definición y discos asociados
        virsh undefine "${hostname}" --remove-all-storage --nvram > /dev/null
        echo "[OK] Nodo ${hostname} eliminado."
    else
        echo "[SKIP] Nodo ${hostname} no encontrado."
    fi
done

# Refrescar pool para liberar espacio en el sistema de archivos
virsh pool-refresh kvm-images &>/dev/null
echo ">>> LIMPIEZA FINALIZADA."
