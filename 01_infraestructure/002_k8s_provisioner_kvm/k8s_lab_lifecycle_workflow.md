
# Guía de Flujo de Trabajo: Ciclo de Vida del Laboratorio K8s

Este documento define el procedimiento estándar para operar el laboratorio de Kubernetes v1.35 sobre KVM, garantizando la máxima eficiencia y capacidad de recuperación ante fallos.

## 1. Fase de Aprovisionamiento (Día 0)
Crea la infraestructura base pre-configurada (Ubuntu 24.04 + Containerd + Binarios K8s).
- **Comando:** `sudo ./create_kvm_kubeadm_node.sh`
- **Verificación:** Acceso SSH exitoso a todos los nodos con el usuario `candidate`.

## 2. Punto de Control "Alpha": Fresh Install
Antes de iniciar `kubeadm`, guardamos el estado del sistema operativo puro.
- **Comando:** `sudo ./manage_kvm_snapshots.sh save fresh-install`
- **Propósito:** Si el `kubeadm init` o la configuración de red inicial fallan, volvemos aquí en segundos.

## 3. Fase de Bootstrap (Día 1)
Configuración manual del clúster para desarrollar memoria muscular.
1. **Master:** Ejecutar `kubeadm init` y aplicar el CNI (Calico).
2. **Workers:** Unir los nodos al clúster con `kubeadm join`.
3. **Validación:** `kubectl get nodes` debe mostrar todos los nodos en `Ready`.

## 4. Punto de Control "Bravo": Cluster Ready
Guardamos el estado del clúster funcional antes de realizar prácticas destructivas.
- **Comando:** `sudo ./manage_kvm_snapshots.sh save cluster-ready`
- **Propósito:** Este es el punto de retorno principal. Permite practicar escenarios avanzados (ETCD, RBAC, Troubleshooting) partiendo de un clúster sano.

## 5. Dinámica de Entrenamiento
- **Para repetir una práctica:** `sudo ./manage_kvm_snapshots.sh restore cluster-ready`
- **Para practicar la instalación desde cero:** `sudo ./manage_kvm_snapshots.sh restore fresh-install`

## 6. Limpieza y Teardown
Liberación total de recursos del host anfitrión.
- **Comando:** `sudo ./cleanup_kvm_kubeadm_node.sh`

---
**Nota Técnica:** El uso de snapshots permite una experimentación agresiva. Si un nodo queda inaccesible tras una mala configuración de red o certificados, la restauración es inmediata.

