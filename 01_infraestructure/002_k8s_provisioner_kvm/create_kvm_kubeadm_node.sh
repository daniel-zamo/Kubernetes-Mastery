#!/bin/bash

# ==============================================================================
# Script: create_kvm_kubeadm_node.sh
# Descripción: Provisión portable de nodos K8s v1.35.
# Requisito: Debe ejecutarse como ROOT.
# ==============================================================================

# 1. VERIFICACIÓN DE SUPERUSUARIO (Root Check)
if [[ $EUID -ne 0 ]]; then
   echo "ERROR: Este script debe ejecutarse con privilegios de ROOT (sudo)."
   exit 1
fi

# 2. DETERMINACIÓN DINÁMICA DE PATHS
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" &> /dev/null && pwd)"
readonly BASE_NAME=$(basename "${BASH_SOURCE[0]}" .sh)

readonly FILE_CSV="${SCRIPT_DIR}/${BASE_NAME}.csv"
readonly FILE_YAML="${SCRIPT_DIR}/${BASE_NAME}.yaml"

# 3. VALIDACIÓN DE ARCHIVOS
[[ ! -f "$FILE_CSV" ]] && { echo "ERROR: No existe ${FILE_CSV}"; exit 1; }
[[ ! -f "$FILE_YAML" ]] && { echo "ERROR: No existe ${FILE_YAML}"; exit 1; }

# 4. CONFIGURACIÓN KVM
readonly POOL_NAME='kvm-images'
readonly BASE_IMAGE='noble-server-cloudimg-amd64.img'
readonly GW='172.17.17.17'
readonly DNS1='172.17.17.17'

# --- Función: Metadata Generation ---
function generate_temp_metadata() {
    local hostname=$1
    local temp_file=$(mktemp /tmp/metadata.${hostname}.XXXXXX.yaml)
    echo -e "instance-id: ${hostname}\nlocal-hostname: ${hostname}" > "$temp_file"
    echo "$temp_file"
}

# --- Loop Principal ---
tail -n +2 "${FILE_CSV}" | while IFS=',' read -r hostname ram vcpus ip; do
    echo ">>> PROVISIONANDO: ${hostname} [IP: ${ip}]"

    current_metadata=$(generate_temp_metadata "$hostname")

    # A. Crear Disco
    virsh vol-create-as ${POOL_NAME} ${hostname}.qcow2 20G \
      --format qcow2 --backing-vol ${BASE_IMAGE} --backing-vol-format qcow2 > /dev/null

    DISK_PATH=$(virsh vol-path --pool ${POOL_NAME} ${hostname}.qcow2)

    # B. Inyección de Red y Hostname (virt-customize)
    virt-customize -a "$DISK_PATH" \
      --hostname "$hostname" \
      --write "/etc/netplan/01-netcfg.yaml:
network:
  version: 2
  ethernets:
    enp1s0:
      dhcp4: false
      addresses: [$ip/24]
      routes: [{to: default, via: $GW}]
      nameservers: {addresses: [$DNS1, 8.8.8.8]}" \
      --run-command "rm -f /etc/netplan/50-cloud-init.yaml" \
      --write "/etc/cloud/cloud.cfg.d/99-disable-network-config.cfg:network: {config: disabled}"

    # C. Despliegue KVM
    virt-install \
     --name "${hostname}" --ram "${ram}" --vcpus "${vcpus}" \
     --os-variant ubuntu24.04 --disk path="$DISK_PATH" \
     --network bridge=br0 --graphics none --import \
     --cloud-init user-data="${FILE_YAML}",meta-data="${current_metadata}" \
     --noautoconsole

    rm -f "$current_metadata"
done
