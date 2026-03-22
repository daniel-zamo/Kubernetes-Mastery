# K8s Lab Provisioner (KVM / Ubuntu 24.04) - v1.35

Este repositorio contiene la suite de automatización para desplegar infraestructura base de Kubernetes v1.35 sobre **KVM/Libvirt**. Diseñado específicamente para la preparación del examen **CKA**, este entorno utiliza un enfoque híbrido de `virt-customize` (inyección de red) y `cloud-init` (configuración de runtime y binarios).

## 📊 Especificaciones del Laboratorio
- **Nodos:** 1 Master (`cluster1-master1`), 3 Workers (`cluster1-worker1-3`).
- **OS:** Ubuntu 24.04 LTS (Noble Numbat).
- **Runtime:** `containerd` con `SystemdCgroup` habilitado.
- **K8s:** v1.35 (Kubeadm, Kubelet, Kubectl pre-instalados).
- **Red:** IPs Estáticas (10.0.0.10-13) inyectadas directamente al disco.
- **Acceso:** Usuario `candidate` con privilegios `sudo` sin contraseña.

## 📂 Estructura del Proyecto
El laboratorio reside en el directorio `001_k8s_provisioner_kvm/`:
- `create_kvm_kubeadm_node.sh`: Script principal (Requiere **root**).
- `create_kvm_kubeadm_node.csv`: Inventario de nodos (IP, RAM, CPU).
- `create_kvm_kubeadm_node.yaml`: Definición de Cloud-Init.
- `cleanup_kvm_kubeadm_node.sh`: Script de destrucción y limpieza.

## 🚀 Guía de Despliegue Rápido

### 1. Provisión de Infraestructura
Ejecuta el orquestador desde la raíz o desde el directorio del módulo:
```bash
sudo ./001_k8s_provisioner_kvm/create_kvm_kubeadm_node.sh
```

### 2. Bootstrap del Clúster (Manual para CKA)
Accede al Master vía SSH (`ssh candidate@10.0.0.10`):

#### A. Inicializar Master:
```bash
sudo kubeadm init --pod-network-cidr=192.168.0.0/16 --node-name cluster1-master1
```
#### B. Configurar Kubeconfig:
```bash
mkdir -p $HOME/.kube
sudo cp -i /etc/kubernetes/admin.conf $HOME/.kube/config
sudo chown $(id -u):$(id -g) $HOME/.kube/config
```
#### C. Instalar CNI (Calico):
```bash
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.27.3/manifests/tigera-operator.yaml
kubectl create -f https://raw.githubusercontent.com/projectcalico/calico/v3.27.3/manifests/custom-resources.yaml
```

### 3. Unión de Workers
Ejecuta el comando `join` generado en el master en cada nodo worker (`10.0.0.11-13`).

## 🧹 Limpieza Total
Para liberar recursos y borrar discos:
```bash
sudo ./001_k8s_provisioner_kvm/cleanup_kvm_kubeadm_node.sh
```
