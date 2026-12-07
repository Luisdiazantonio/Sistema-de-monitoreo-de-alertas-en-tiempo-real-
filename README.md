# Sistema de Monitoreo de Alertas en Tiempo Real

Herramienta de monitoreo en vivo para sistemas Linux que captura, filtra y visualiza eventos críticos del sistema (RAM, disco, hardware y seguridad) en una interfaz gráfica de escritorio.

---

## Archivos del Proyecto

* **`monitor.sh` (Shell / Bash):** Orquestador principal. Detecta automáticamente los archivos de logs del sistema (o `journalctl`) y conecta el flujo de datos en tiempo real hacia AWK y Perl.
* **`parser.awk` (AWK):** Motor de filtrado. Limpia el ruido técnico de los registros, da formato legible a la fecha/hora y clasifica cada alerta por nivel de gravedad (`CRITICO`, `ALERTA`, `INFO`).
* **`interfaz.pl` (Perl / Tk):** Interfaz gráfica de usuario (GUI). Muestra los contadores en tiempo real y una tabla con código de colores conforme ocurren los eventos.

---

## Instalación de Lenguajes y Dependencias

Antes de ejecutar el sistema, instala **Bash**, **GNU Awk (`gawk`)** y **Perl** junto con su módulo gráfico **Tk**:

* **Ubuntu / Debian / Linux Mint:**
  ```bash
  sudo apt update && sudo apt install -y bash gawk perl perl-tk

  chmod +x monitor.sh parser.awk interfaz.pl

  ./monitor.sh
´´´

  ## Instalación de Lenguajes y Dependencias
  
* **Probar nivel INFO (Tarjeta verde):**
  ```bash
  logger "sshd[1234]: Accepted password for luis from 192.168.1.50 port 22 ssh2"
´´´
* **Probar nivel ALERTA (Tarjeta amarilla):**
  ```bash
  logger "sshd[1234]: Failed password for invalid user admin from 203.0.113.45 port 54321 ssh2"
´´´
* **Probar nivel CRITICO (Tarjeta roja + pitido bell()):**
  ```bash
  logger "kernel: Out of memory: Killed process 9999 (chrome) total-vm:4096000kB"
´´´
* **Probar nivel CRITICO (Tarjeta roja + pitido bell()):**
  ```bash
  logger "kernel: EXT4-fs error (device sda1): No space left on device"
´´´
