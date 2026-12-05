#!/bin/bash

# Cambiar al directorio donde está ubicado este script
DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$DIR" || exit 1

echo "Iniciando Sistema de Monitoreo de Alertas en Tiempo Real..."

# Detectar fuentes de logs disponibles en el sistema
LOGS=()
[ -f /var/log/syslog ]   && LOGS+=("/var/log/syslog")
[ -f /var/log/auth.log ] && LOGS+=("/var/log/auth.log")
[ -f /var/log/messages ] && LOGS+=("/var/log/messages")
[ -f /var/log/secure ]   && LOGS+=("/var/log/secure")

# Ejecutar todo el flujo en un solo comando conectado
if [ ${#LOGS[@]} -gt 0 ]; then
    echo "Monitoreando archivos: ${LOGS[*]}"
    sudo tail -n 20 -F "${LOGS[@]}" 2>/dev/null | awk -f ./parser.awk | perl ./interfaz.pl
else
    echo "Usando systemd journalctl en vivo..."
    sudo journalctl -n 20 -f -o short-iso 2>/dev/null | awk -f ./parser.awk | perl ./interfaz.pl
fi