# Guía de Flujo de Trabajo: Ciclo de Vida del Laboratorio K8s

Este documento define el procedimiento estándar para operar el laboratorio de Kubernetes v1.35 sobre KVM, garantizando la máxima eficiencia y capacidad de recuperación ante fallos.

## 1. Fase de Aprovisionamiento (Día 0)
El objetivo es crear la infraestructura base "limpia" (Ubuntu 24.04 + Containerd + K8s Binaries).

1.  **Ejecución:** `./001_create_kvm_kubeadm_node.sh`
2.  **Resultado:** 4 VMs corriendo con IPs estáticas y pre-configuradas.
3.  **Verificación:** Acceso SSH exitoso a todos los nodos.

## 2. Fase de Punto de Control "Alpha" (Snapshots Iniciales)
Antes de configurar Kubernetes, guardamos el estado del sistema operativo puro.

1.  **Comando:** `./005_manage_snapshots.sh save fresh-install`
2.  **Propósito:** Si el `kubeadm init` falla por un error de red o configuración, podemos volver aquí en 2 segundos en lugar de esperar a `virt-install` de nuevo.

## 3. Fase de Bootstrap (Día 1)
Configuración manual del clúster (Fase crítica para la memoria muscular del examen CKA).

1.  **Master:** Ejecutar `kubeadm init` y aplicar el CNI (Calico).
2.  **Workers:** Unir los nodos al clúster con `kubeadm join`.
3.  **Verificación:** `kubectl get nodes` muestra todos los nodos en estado `Ready`.

## 4. Fase de Punto de Control "Bravo" (Cluster Ready)
Guardamos el estado del clúster funcional antes de empezar las prácticas destructivas.

1.  **Comando:** `./005_manage_snapshots.sh save cluster-ready`
2.  **Propósito:** Este es el punto de retorno principal. Si rompes el clúster practicando un backup de ETCD o una política de red compleja, este comando te restaura la salud total instantáneamente.

## 5. Fase de Práctica y Simulación (Entrenamiento CKA)
Ejecución de escenarios de examen (RBAC, Troubleshooting, Storage).

*   **Si el clúster se vuelve inestable:** `./005_manage_snapshots.sh restore cluster-ready`
*   **Si quieres practicar la instalación desde cero:** `./005_manage_snapshots.sh restore fresh-install`

## 6. Fase de Limpieza y Teardown
Liberación total de recursos del host anfitrión.

1.  **Comando:** `./800_cleanup_cluster_kvm_vms.sh`
2.  **Resultado:** VMs destruidas, discos borrados y `known_hosts` del host limpio.

---
**Nota Técnica:** El uso de snapshots incrementales en formato QCOW2 asegura que este flujo consuma el mínimo espacio en disco posible, guardando solo las diferencias entre estados.

