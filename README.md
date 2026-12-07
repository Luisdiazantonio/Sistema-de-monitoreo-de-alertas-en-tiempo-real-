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
