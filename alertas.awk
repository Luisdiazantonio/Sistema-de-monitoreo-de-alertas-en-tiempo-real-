#!/usr/bin/awk -f

BEGIN {
    IGNORECASE = 1

    # Colores ANSI
    ROJO     = "\033[1;31m"
    AMARILLO = "\033[1;33m"
    VERDE    = "\033[1;32m"
    CIAN     = "\033[1;36m"
    GRIS     = "\033[0;90m"
    RESET    = "\033[0m"

    # Contadores
    criticos = 0; advertencias = 0; info = 0

    # Encabezado de tabla
    printf "\n%-16s %-11s %-12s %s\n", "FECHA/HORA", "NIVEL", "CATEGORIA", "DIAGNOSTICO RESUMIDO"
    print "--------------------------------------------------------------------------------"
}

# Función auxiliar para extraer fecha estándar de syslog (ej: Dec  5 13:10:01)
function obtener_fecha() {
    # Si el primer campo tiene formato ISO (ej: 2026-12-05T12:09:01.606220-06:00)
    if ($1 ~ /^[0-9]{4}-[0-9]{2}-[0-9]{2}T/) {
        # 1. Separar fecha y hora usando la 'T' como divisor
        split($1, partes, "T")
        fecha_iso = partes[1] # Resultado: 2026-12-05
        
        # 2. Quedarnos solo con HH:MM:SS (los primeros 8 caracteres tras la T)
        hora_limpia = substr(partes[2], 1, 8) # Resultado: 12:09:01
        
        return fecha_iso " " hora_limpia
    }
    
    # Si es un log clásico (ej: Dec 5 13:10:01), lo devuelve como antes
    return $1 " " $2 " " $3
}

# 1. Memoria RAM (CRÍTICO)
/out of memory|oom-killer|killed process|cannot allocate memory/ {
    fecha = obtener_fecha()
    # Intentar extraer el nombre del proceso afectado si existe
    proceso = "Desconocido"
    if (match($0, /Killed process [0-9]+ \([^)]+\)/)) {
        proceso = substr($0, RSTART, RLENGTH)
    }
    printf "%-16s " ROJO "%-11s" RESET " %-12s %s\n", fecha, "[CRITICO]", "RAM", "Falta de memoria -> " proceso
    criticos++
    next
}

# 2. Almacenamiento y Disco (CRÍTICO / ADVERTENCIA)
/no space left on device|disk full|read-only file system|i\/o error|ext4-fs error|xfs.*error/ {
    fecha = obtener_fecha()
    detalle = "Error general en disco o sistema de archivos"
    if ($0 ~ /no space left|disk full/) detalle = "Particion llena (0% espacio disponible)"
    if ($0 ~ /read-only/)               detalle = "Disco montado en SOLO LECTURA por fallo"
    if ($0 ~ /i\/o error/)              detalle = "Fallo fisico de lectura/escritura (I/O)"

    printf "%-16s " ROJO "%-11s" RESET " %-12s %s\n", fecha, "[CRITICO]", "DISCO", detalle
    criticos++
    next
}

# 3A. Accesos Remotos Fallidos (ADVERTENCIA - Agrupados por IP al final)
/failed password|authentication failure|invalid user/ {
    # Extraer dirección IP si aparece en la línea
    ip = "IP desconocida"
    if (match($0, /[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/)) {
        ip = substr($0, RSTART, RLENGTH)
    }
    ataques_ssh[ip]++
    advertencias++
    next
}

# 3B. Accesos Remotos Exitosos (INFO)
/accepted (password|publickey)|session opened for user root/ {
    fecha = obtener_fecha()
    usuario = "usuario"
    if (match($0, /for [a-zA-Z0-9_-]+/)) {
        usuario = substr($0, RSTART+4, RLENGTH-4)
    }
    printf "%-16s " VERDE "%-11s" RESET " %-12s %s\n", fecha, "[INFO]", "ACCESO", "Inicio de sesion exitoso: " usuario
    info++
    next
}

# 4. Hardware y Kernel (CRÍTICO)
/kernel panic|temperature above threshold|cpu clock throttled|hardware error|mce:/ {
    fecha = obtener_fecha()
    detalle = "Fallo grave de hardware o kernel"
    if ($0 ~ /temperature|throttled/) detalle = "Sobrecalentamiento de CPU detectado"
    if ($0 ~ /kernel panic/)          detalle = "Reinicio/caida critica del Kernel"

    printf "%-16s " ROJO "%-11s" RESET " %-12s %s\n", fecha, "[CRITICO]", "HARDWARE", detalle
    criticos++
    next
}

END {
    # Mostrar resumen de ataques SSH agrupados (evita spam en pantalla)
    for (ip in ataques_ssh) {
        printf "%-16s " AMARILLO "%-11s" RESET " %-12s %s (%d intentos)\n", "RESUMEN SSH", "[ALERTA]", "SEGURIDAD", "Fuerza bruta bloqueada desde " ip, ataques_ssh[ip]
    }

    print "--------------------------------------------------------------------------------"
    print " RESUMEN EJECUTIVO PARA ADMINISTRACION"
    print "--------------------------------------------------------------------------------"
    printf " " ROJO "● Eventos Criticos (Accion inmediata): %d" RESET "\n", criticos
    printf " " AMARILLO "● Advertencias de Seguridad:          %d" RESET "\n", advertencias
    printf " " VERDE "● Eventos Informativos:               %d" RESET "\n", info

    # Sugerencias automáticas según lo encontrado
    if (criticos > 0 || advertencias > 0) {
        print "\n ACCIONES SUGERIDAS:"
        if (criticos > 0)     print "  -> Revisar uso de RAM/Disco con 'free -h' y 'df -h' o inspeccionar 'dmesg -T'."
        if (advertencias > 0) print "  -> Verificar IPs sospechosas y considerar bloqueo con Fail2Ban o UFW."
    } else {
        print "\n Estado del sistema: Sin anomalias graves detectadas."
    }
    print "================================================================================\n"
}