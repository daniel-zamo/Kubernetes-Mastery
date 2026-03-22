<div align="center">

# ☸️ Kubernetes Mastery: Road to CKA & Beyond ☸️

[![Kubernetes Version](https://img.shields.io/badge/Kubernetes-v1.35-blue?logo=kubernetes&logoColor=white)](https://kubernetes.io/)
[![Ubuntu Version](https://img.shields.io/badge/Ubuntu-24.04%20LTS-orange?logo=ubuntu&logoColor=white)](https://ubuntu.com/)
[![Infrastructure](https://img.shields.io/badge/Infrastructure-KVM%20%2F%20Libvirt-red?logo=linux&logoColor=white)](#)
[![Certification](https://img.shields.io/badge/Certification-CKA%20Prep-brightgreen?logo=cncf&logoColor=white)](https://training.linuxfoundation.org/certification/certified-kubernetes-administrator-cka/)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](https://opensource.org/licenses/MIT)

**Log de notas, código e instrucciones para la certificación CKA y el dominio avanzado de K8s.**

---

[🎯 Objetivo](#-objetivo) • [🏗️ Estructura](#️-estructura-del-repositorio) • [🛠️ Filosofía](#️-filosofía-de-trabajo) • [🚀 Quick Start](#-quick-start)

</div>

## 🎯 Objetivo
Este repositorio es mi **"Grial de Infraestructura"**. Centraliza el conocimiento práctico necesario para dominar Kubernetes desde las bases, siguiendo las mejores prácticas de **Infrastructure as Code (IaC)** y metodologías **DevOps**. 

El foco principal es la preparación para el **Certified Kubernetes Administrator (CKA)**, pero con una visión extendida hacia la administración de clústeres reales en producción.

## 🏗️ Estructura del Repositorio
Siguiendo un paradigma de diseño modular y autónomo:

*   **📂 [01_infrastructure](./01_infraestructure):** El "Motor" del laboratorio.
    *   **[002_k8s_provisioner_kvm](./01_infraestructure/002_k8s_provisioner_kvm):** Provisión automatizada de nodos Ubuntu 24.04 sobre KVM/Libvirt con inyección de red en frío (`libguestfs-tools`).
*   **📂 02_exam_scenarios (WIP):** Escenarios de examen prácticos (RBAC, Troubleshooting, ETCD Backup, Network Policies).
*   **📂 03_cheat_sheets (WIP):** Atajos de teclado, rituales de terminal y configuraciones optimizadas para `vim` y `kubectl`.

## 🛠️ Filosofía de Trabajo
- **Automatización Radical:** "Si tienes que hacerlo dos veces, escríbelo en un script".
- **Infraestructura Inmutable:** Uso de `cloud-init` y `virt-customize` para garantizar nodos idénticos y predecibles.
- **Enfoque en el Examen:** Simulación de entornos reales con tiempos de despliegue optimizados (< 4 min por clúster).

## 🚀 Quick Start
Para desplegar un clúster v1.35 desde cero:

```bash
# 1. Clonar el repositorio
git clone git@github.com:daniel-zamo/Kubernetes-Mastery.git

# 2. Desplegar infraestructura base (KVM Host)
sudo ./01_infraestructure/002_k8s_provisioner_kvm/create_kvm_kubeadm_node.sh

# 3. Acceder y configurar
ssh candidate@10.0.0.10
```

---

<div align="center">

*"The only way to learn Kubernetes is to break Kubernetes."*

</div>

