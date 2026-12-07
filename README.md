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

  ## Pruebas de alerta
  
* **1. Alertas de Seguridad SSH (ALERTA — Amarillo)**
  ```bash
  logger -t sshd "Failed password for root from 185.220.101.45 port 51234 ssh2"
  ```
  
  ```bash
  logger -t sshd "Invalid user administrador from 45.33.32.156 port 49812"
  ```

  ```bash
  logger -t sshd "pam_unix(sshd:auth): authentication failure; logname= uid=0 euid=0 tty=ssh ruser= rhost=192.168.1.200 user=ubuntu"
  ```

  ```bash
  for i in {1..5}; do logger -t sshd "Failed password for invalid user test$i from 203.0.113.99 port 4000$i ssh2"; sleep 0.5; done
  ```

* **Accesos SSH Exitosos (INFO — Verde)**
  ```bash
  logger -t sshd "Accepted password for luis from 192.168.1.15 port 54321 ssh2"
  ```

  ```bash
  logger -t sshd "Accepted publickey for deploy from 10.0.0.25 port 60112 ssh2: RSA SHA256:xyz123"
  ```

  ```bash
  logger -t sshd "pam_unix(sshd:session): session opened for user root(uid=0) by (uid=0)"
  ```

* **Alertas Críticas de Sistema (CRITICO — Rojo + Pitido)**
  ```bash
  logger -t kernel "Out of memory: Killed process 8432 (java) total-vm:4194304kB, anon-rss:2097152kB"
  ```

  ```bash
  logger -t kernel "EXT4-fs error (device sda1): ext4_journal_check_start: No space left on device"
  ```

  ```bash
  logger -t kernel "CPU0: Core temperature above threshold, cpu clock throttled (total events = 1)"
  ```
