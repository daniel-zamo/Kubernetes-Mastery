# Ciclo de Vida del Laboratorio K8s: Workflow Operativo

Este documento describe la dinámica de trabajo para operar el laboratorio de forma ágil, permitiendo la experimentación destructiva y la recuperación rápida de estados.

## 1. Fase de Despliegue (Día 0)
Crea la infraestructura base pre-configurada.
- **Comando:** `sudo ./create_kvm_kubeadm_node.sh`
- **Estado:** Nodos con SO listo, Swap off, Containerd activo y binarios de K8s instalados.

## 2. Puntos de Control (Checkpoints)
La eficiencia en el estudio CKA depende de no repetir tareas triviales. Se recomienda el uso de snapshots de Libvirt en momentos clave.

### Checkpoint "Fresh": Pre-K8s
Guardar una vez que los nodos son accesibles por SSH pero antes de `kubeadm init`.
- **Uso:** Practicar la instalación del clúster desde cero repetidamente.

### Checkpoint "Ready": Cluster Operativo
Guardar una vez que todos los nodos están en estado `Ready` y el CNI está instalado.
- **Uso:** Punto de partida para ejercicios de RBAC, Troubleshoting de Pods y Network Policies.

## 3. Dinámica de Entrenamiento CKA
El flujo sugerido para cada sesión de estudio es:
1.  **Restaurar** al punto "Ready".
2.  **Ejecutar** escenario (ej. Backup de ETCD).
3.  **Validar** resultados.
4.  **Destruir/Restaurar** para el siguiente escenario.

## 4. Resolución de Fallos Críticos
Si el clúster sufre una degradación irreparable en la capa de certificados o red:
1.  Ejecutar `sudo ./cleanup_kvm_kubeadm_node.sh`.
2.  Ejecutar `sudo ./create_kvm_kubeadm_node.sh`.
*Tiempo estimado de recuperación total: < 4 minutos.*

## 5. Teardown de Infraestructura
Al finalizar la jornada de estudio, se deben eliminar los recursos para evitar el consumo de CPU/RAM innecesario en el host Rocky Linux.
- **Comando:** `sudo ./cleanup_kvm_kubeadm_node.sh`

---
*Nota: Este flujo garantiza que el profesional (o estudiante) se centre en la orquestación de Kubernetes y no en la depuración de problemas de virtualización.*

