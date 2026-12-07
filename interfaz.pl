#!/usr/bin/perl
use strict;
use warnings;
use Tk;
use Tk::NoteBook;

# Contadores en tiempo real
my ($cnt_critico, $cnt_alerta, $cnt_info, $cnt_procesos) = (0, 0, 0, 0);
my %por_categoria = (
    RAM       => 0,
    DISCO     => 0,
    SEGURIDAD => 0,
    ACCESO    => 0,
    HARDWARE  => 0,
    OTROS     => 0,
);

# Ventana Principal
my $mw = MainWindow->new;
$mw->title("Sistema de Monitoreo de Alertas en Tiempo Real");
$mw->geometry("1020x680");
$mw->configure(-bg => "#18181b");

# --- ENCABEZADO ---
my $header = $mw->Frame(-bg => "#27272a", -pady => 10)->pack(-fill => "x");
$header->Label(
    -text => "SISTEMA DE MONITOREO DE ALERTAS EN TIEMPO REAL",
    -font => ["Arial", 13, "bold"],
    -bg   => "#27272a",
    -fg   => "#38bdf8"
)->pack();

# --- CONTENEDOR DE PESTAÑAS (NOTEBOOK) ---
my $notebook = $mw->NoteBook(
    -background          => "#18181b",
    -foreground          => "#e4e4e7",
    -backpagecolor       => "#18181b",
    -inactivebackground  => "#27272a",
    -focuscolor          => "#38bdf8",
    -font                => ["Arial", 10, "bold"],
    -tabpadx             => 18,
    -tabpady             => 6,
)->pack(-fill => "both", -expand => 1, -padx => 15, -pady => 5);

# ==============================================================================
# MONITOR DE ALERTAS EN VIVO
# ==============================================================================
my $tab_alertas = $notebook->add(
    "alertas",
    -label => "Monitor de Alertas"
);
$tab_alertas->configure(-bg => "#18181b");

my $tabla_alertas = $tab_alertas->Scrolled(
    "Text",
    -scrollbars => "oe",
    -bg         => "#09090b",
    -fg         => "#e4e4e7",
    -font       => ["Monospace", 10],
    -height     => 18
)->pack(-padx => 8, -pady => 8, -fill => "both", -expand => 1);

$tabla_alertas->tagConfigure("HEADER",  -foreground => "#a1a1aa", -font => ["Monospace", 10, "bold"]);
$tabla_alertas->tagConfigure("CRITICO", -foreground => "#f87171", -font => ["Monospace", 10, "bold"]);
$tabla_alertas->tagConfigure("ALERTA",  -foreground => "#facc15");
$tabla_alertas->tagConfigure("INFO",    -foreground => "#4ade80");

my $hdr_alertas = sprintf("%-21s %-11s %-12s %s\n", "FECHA/HORA", "NIVEL", "CATEGORIA", "DIAGNOSTICO");
$tabla_alertas->insert("end", $hdr_alertas, "HEADER");
$tabla_alertas->insert("end", "-" x 98 . "\n", "HEADER");

# ==============================================================================
# PROCESOS EN EJECUCIÓN
# ==============================================================================
my $tab_procesos = $notebook->add(
    "procesos",
    -label => "Procesos en Ejecucion"
);
$tab_procesos->configure(-bg => "#18181b");

my $tabla_proc = $tab_procesos->Scrolled(
    "Text",
    -scrollbars => "oe",
    -bg         => "#09090b",
    -fg         => "#cbd5e1",
    -font       => ["Monospace", 10],
    -height     => 18
)->pack(-padx => 8, -pady => 8, -fill => "both", -expand => 1);

$tabla_proc->tagConfigure("PROC_HEADER", -foreground => "#38bdf8", -font => ["Monospace", 10, "bold"]);
$tabla_proc->tagConfigure("PROC_CRIT",   -foreground => "#f87171", -font => ["Monospace", 10, "bold"]);
$tabla_proc->tagConfigure("PROC_WARN",   -foreground => "#facc15");
$tabla_proc->tagConfigure("PROC_NORMAL", -foreground => "#cbd5e1");

# ==============================================================================
# RESUMEN Y DIAGNÓSTICO EJECUTIVO
# ==============================================================================
my $tab_resumen = $notebook->add(
    "resumen",
    -label     => "Resumen y Diagnostico",
    -raisecmd  => \&actualizar_resumen
);
$tab_resumen->configure(-bg => "#18181b");

my $texto_resumen = $tab_resumen->Scrolled(
    "Text",
    -scrollbars => "oe",
    -bg         => "#09090b",
    -fg         => "#e4e4e7",
    -font       => ["Monospace", 10],
    -height     => 18
)->pack(-padx => 8, -pady => 8, -fill => "both", -expand => 1);

$texto_resumen->tagConfigure("TITULO", -foreground => "#38bdf8", -font => ["Monospace", 11, "bold"]);
$texto_resumen->tagConfigure("CRIT",   -foreground => "#f87171", -font => ["Monospace", 10, "bold"]);
$texto_resumen->tagConfigure("WARN",   -foreground => "#facc15", -font => ["Monospace", 10, "bold"]);
$texto_resumen->tagConfigure("OK",     -foreground => "#4ade80", -font => ["Monospace", 10, "bold"]);
$texto_resumen->tagConfigure("SUB",    -foreground => "#a1a1aa");

# --- BARRA INFERIOR DE CONTROLES ---
my $footer = $mw->Frame(-bg => "#18181b", -pady => 8)->pack(-fill => "x", -padx => 15);

$footer->Button(
    -text    => "Limpiar Alertas",
    -bg      => "#27272a",
    -fg      => "#ffffff",
    -command => sub {
        $tabla_alertas->delete("3.0", "end");
        ($cnt_critico, $cnt_alerta, $cnt_info) = (0, 0, 0);
        %por_categoria = map { $_ => 0 } keys %por_categoria;
        actualizar_resumen();
    }
)->pack(-side => "left");

$footer->Button(
    -text    => "Refrescar Procesos",
    -bg      => "#0369a1",
    -fg      => "#ffffff",
    -command => \&actualizar_procesos
)->pack(-side => "left", -padx => 10);

$footer->Button(
    -text    => "Salir",
    -bg      => "#991b1b",
    -fg      => "#ffffff",
    -command => sub { exit 0; }
)->pack(-side => "right");

# --- LECTURA EN TIEMPO REAL DESDE AWK (STDIN) ---
$mw->fileevent(\*STDIN, 'readable', sub {
    my $linea = <STDIN>;
    if (defined $linea) {
        chomp($linea);
        my ($fecha, $nivel, $cat, $msg) = split(/\|/, $linea, 4);
        return unless defined $msg;

        my $tag = "INFO";
        if ($nivel eq "CRITICO") {
            $cnt_critico++;
            $tag = "CRITICO";
            $mw->bell();
        }
        elsif ($nivel eq "ALERTA" || $nivel eq "ADVERTENCIA") {
            $cnt_alerta++;
            $tag = "ALERTA";
        }
        else {
            $cnt_info++;
            $tag = "INFO";
        }

        # Contabilizar por categoría para la pestaña 3
        my $cat_key = exists $por_categoria{uc($cat)} ? uc($cat) : "OTROS";
        $por_categoria{$cat_key}++;

        my $fila = sprintf("%-21s %-11s %-12s %s\n", $fecha, "[$nivel]", $cat, $msg);
        $tabla_alertas->insert("end", $fila, $tag);
        $tabla_alertas->see("end");
    }
});

# --- SUBRUTINA PARA ACTUALIZAR PROCESOS EN EJECUCIÓN ---
sub actualizar_procesos {
    my @todos = `ps -eo pid,user,%cpu,%mem,stat,comm --sort=-%cpu --no-headers`;
    $cnt_procesos = scalar(@todos);

    $tabla_proc->delete("1.0", "end");
    my $hdr_proc = sprintf("%-8s %-14s %-8s %-8s %-8s %s\n", "PID", "USUARIO", "%CPU", "%MEM", "ESTADO", "PROCESO");
    $tabla_proc->insert("end", $hdr_proc, "PROC_HEADER");
    $tabla_proc->insert("end", "-" x 98 . "\n", "PROC_HEADER");

    my $limite = ($#todos < 24) ? $#todos : 24;
    for my $i (0 .. $limite) {
        my $l = $todos[$i];
        chomp($l);
        $l =~ s/^\s+//;
        my ($pid, $user, $cpu, $mem, $stat, $comm) = split(/\s+/, $l, 6);
        next unless defined $comm;

        my $fila = sprintf("%-8s %-14s %-8s %-8s %-8s %s\n", $pid, $user, "$cpu%", "$mem%", $stat, $comm);

        my $tag = "PROC_NORMAL";
        if ($cpu >= 50.0 || $mem >= 50.0) {
            $tag = "PROC_CRIT";
        }
        elsif ($cpu >= 25.0 || $mem >= 25.0) {
            $tag = "PROC_WARN";
        }

        $tabla_proc->insert("end", $fila, $tag);
    }
}

# --- SUBRUTINA PARA ACTUALIZAR EL RESUMEN EJECUTIVO (PESTAÑA 3) ---
sub actualizar_resumen {
    $texto_resumen->delete("1.0", "end");

    $texto_resumen->insert("end", "================================================================================\n", "SUB");
    $texto_resumen->insert("end", " RESUMEN Y DIAGNOSTICO DEL SISTEMA\n", "TITULO");
    $texto_resumen->insert("end", "================================================================================\n\n", "SUB");

    $texto_resumen->insert("end", "1. DISTRIBUCION POR SEVERIDAD:\n", "TITULO");
    $texto_resumen->insert("end", sprintf("   * Eventos Criticos (Accion inmediata): %d\n", $cnt_critico), "CRIT");
    $texto_resumen->insert("end", sprintf("   * Alertas de Seguridad / Advertencias: %d\n", $cnt_alerta),  "WARN");
    $texto_resumen->insert("end", sprintf("   * Eventos Informativos:                %d\n", $cnt_info),  "OK");
    $texto_resumen->insert("end", sprintf("   * Procesos Activos                     %d\n\n", $cnt_procesos),"OK");

    $texto_resumen->insert("end", "2. INCIDENTES POR SUBSISTEMA:\n", "TITULO");
    $texto_resumen->insert("end", sprintf("   - Memoria RAM:        %d eventos\n", $por_categoria{RAM}));
    $texto_resumen->insert("end", sprintf("   - Almacenamiento:     %d eventos\n", $por_categoria{DISCO}));
    $texto_resumen->insert("end", sprintf("   - Seguridad SSH:      %d eventos\n", $por_categoria{SEGURIDAD}));
    $texto_resumen->insert("end", sprintf("   - Accesos Exitosos:   %d eventos\n", $por_categoria{ACCESO}));
    $texto_resumen->insert("end", sprintf("   - Hardware / Kernel:  %d eventos\n\n", $por_categoria{HARDWARE}));
}

# Inicializar paneles y programar actualización periódica de procesos
actualizar_procesos();
actualizar_resumen();
$mw->repeat(3000, \&actualizar_procesos);

MainLoop;