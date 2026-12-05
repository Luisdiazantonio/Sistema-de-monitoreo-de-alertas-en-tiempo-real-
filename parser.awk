#!/usr/bin/awk -f

BEGIN {
    IGNORECASE = 1
}

function obtener_fecha() {
    if ($1 ~ /^[0-9]{4}-[0-9]{2}-[0-9]{2}T/) {
        split($1, partes, "T")
        return partes[1] " " substr(partes[2], 1, 8)
    }
    return $1 " " $2 " " $3
}

# 1. Alertas de Memoria RAM (CRÍTICO)
/out of memory|oom-killer|killed process|cannot allocate memory/ {
    fecha = obtener_fecha()
    proceso = "Proceso desconocido"
    if (match($0, /Killed process [0-9]+ \([^)]+\)/)) {
        proceso = substr($0, RSTART, RLENGTH)
    }
    printf "%s|CRITICO|RAM|Falta de memoria -> %s\n", fecha, proceso
    fflush()
    next
}

# 2. Alertas de Almacenamiento y Disco (CRÍTICO)
/no space left on device|disk full|read-only file system|i\/o error|ext4-fs error|xfs.*error/ {
    fecha = obtener_fecha()
    detalle = "Error en disco o sistema de archivos"
    if ($0 ~ /no space left|disk full/) detalle = "Particion llena (0% espacio disponible)"
    if ($0 ~ /read-only/)               detalle = "Disco montado en SOLO LECTURA por fallo"
    if ($0 ~ /i\/o error/)              detalle = "Fallo fisico de lectura/escritura (I/O)"
    printf "%s|CRITICO|DISCO|%s\n", fecha, detalle
    fflush()
    next
}

# 3A. Accesos Remotos Fallidos (ALERTA)
/failed password|authentication failure|invalid user/ {
    fecha = obtener_fecha()
    ip = "IP desconocida"
    if (match($0, /[0-9]+\.[0-9]+\.[0-9]+\.[0-9]+/)) {
        ip = substr($0, RSTART, RLENGTH)
    }
    printf "%s|ALERTA|SEGURIDAD|Intento de acceso fallido desde %s\n", fecha, ip
    fflush()
    next
}

# 3B. Accesos Remotos Exitosos (INFO)
/accepted (password|publickey)|session opened for user root/ {
    fecha = obtener_fecha()
    usuario = "usuario"
    if (match($0, /for [a-zA-Z0-9_-]+/)) {
        usuario = substr($0, RSTART+4, RLENGTH-4)
    }
    printf "%s|INFO|ACCESO|Inicio de sesion exitoso: %s\n", fecha, usuario
    fflush()
    next
}

# 4. Hardware y Kernel (CRÍTICO)
/kernel panic|temperature above threshold|cpu clock throttled|hardware error|mce:/ {
    fecha = obtener_fecha()
    detalle = "Fallo grave de hardware o kernel"
    if ($0 ~ /temperature|throttled/) detalle = "Sobrecalentamiento de CPU detectado"
    if ($0 ~ /kernel panic/)          detalle = "Caida critica del Kernel"
    printf "%s|CRITICO|HARDWARE|%s\n", fecha, detalle
    fflush()
    next
}