# K8s Lab Provisioner (KVM/Ubuntu 24.04) - v1.35

Este laboratorio automatiza el despliegue de infraestructura base para un clúster Kubernetes v1.35 utilizando **KVM/Libvirt** y **Cloud-Init**. Está diseñado para simular el entorno de examen **CKA (Certified Kubernetes Administrator)**.

## 🚀 Características del Laboratorio
- **OS:** Ubuntu 24.04 LTS (Noble Numbat).
- **K8s Version:** v1.35 (Stable).
- **Runtime:** `containerd` con `SystemdCgroup` driver habilitado.
- **Red:** IPs Estáticas inyectadas vía `virt-customize`.
- **Automatización:** Binarios (`kubeadm`, `kubelet`, `kubectl`) pre-instalados en el despliegue.
- **Acceso:** Usuario `candidate` con privilegios `sudo` sin password.

## 🛠 Requisitos del Anfitrión (Host)
- **KVM/Libvirt** instalado y activo.
- **Storage Pool:** `kvm-images` (o el definido en el script).
- **Network Bridge:** `br0` configurado con salida a internet.
- **Herramientas:** `libguestfs-tools` (para `virt-customize`) y `envsubst`.

## 📂 Estructura de Archivos
- `001_create_kvm_kubeadm_node.sh`: Orquestador principal de provisión.
- `800_cleanup_cluster_kvm_vms.sh`: Script de destrucción y limpieza total.
- `nodes.csv`: Definición de topología (Hostname, RAM, VCPUs, IP).
- `user-data.yaml`: Plantilla de Cloud-Init para la post-instalación de paquetes y rituales K8s.

## 📖 Guía de Uso Rápido

### Fase 1: Provisión de Infraestructura
Desde el host KVM, ejecuta el despliegue:
```bash
./001_create_kvm_kubeadm_node.sh
```

### Fase 2: Bootstrap del Clúster (Manual para Práctica CKA)
Una vez que los nodos estén operativos (`READY` vía SSH), accede al Master:

1. **Inicializar Master (`cluster1-master1`):**
   ```bash
   sudo kubeadm init --pod-network-cidr=192.168.0.0/16 --node-name cluster1-master1
   ```
2. **Configurar acceso (Kubeconfig):**
   ```bash
   mkdir -p $HOME/.kube
   sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
   sudo chown $(id -u):$(id -g) $HOME/.kube/config
   ```
3. **Instalar CNI (Calico):**
   ```bash
   kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.27.3/manifests/tigera-operator.yaml
   kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.27.3/manifests/custom-resources.yaml
   ```

### Fase 3: Unión de Workers
Ejecuta el comando `join` generado en el master en cada uno de tus nodos worker:
```bash
sudo kubeadm join 172.17.17.1:6443 --token <token> --discovery-token-ca-cert-hash sha256:<hash>
## 🧹 Limpieza
Para borrar todos los nodos y liberar espacio en el disco:
```bash
./800_cleanup_cluster_kvm_vms.sh
```

---
*Este laboratorio sigue las directrices oficiales de [Kubernetes.io](https://kubernetes.io/docs/setup/production-environment/tools/kubeadm/install-kubeadm/)*
