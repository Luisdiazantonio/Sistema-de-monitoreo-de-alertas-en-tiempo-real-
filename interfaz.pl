#!/usr/bin/perl
use strict;
use warnings;
use Tk;

# Contadores en tiempo real
my ($cnt_critico, $cnt_alerta, $cnt_info) = (0, 0, 0);

# Ventana Principal
my $mw = MainWindow->new;
$mw->title("Sistema de Monitoreo de Alertas en Tiempo Real");
$mw->geometry("950x550");
$mw->configure(-bg => "#18181b");

# --- ENCABEZADO ---
my $header = $mw->Frame(-bg => "#27272a", -pady => 10)->pack(-fill => "x");
$header->Label(
    -text => "SISTEMA DE MONITOREO DE ALERTAS EN TIEMPO REAL",
    -font => ["Arial", 13, "bold"],
    -bg   => "#27272a",
    -fg   => "#38bdf8"
)->pack();

# --- PANEL DE CONTADORES (KPIs) ---
my $kpi_frame = $mw->Frame(-bg => "#18181b", -pady => 10)->pack(-fill => "x", -padx => 15);

# Tarjeta Críticos
my $card_crit = $kpi_frame->Frame(-bg => "#450a0a", -bd => 1, -relief => "solid", -padx => 20, -pady => 8)->pack(-side => "left", -expand => 1, -fill => "x", -padx => 5);
$card_crit->Label(-text => "CRITICOS", -font => ["Arial", 9, "bold"], -bg => "#450a0a", -fg => "#fca5a5")->pack();
my $lbl_crit = $card_crit->Label(-textvariable => \$cnt_critico, -font => ["Arial", 18, "bold"], -bg => "#450a0a", -fg => "#ef4444")->pack();

# Tarjeta Advertencias
my $card_warn = $kpi_frame->Frame(-bg => "#422006", -bd => 1, -relief => "solid", -padx => 20, -pady => 8)->pack(-side => "left", -expand => 1, -fill => "x", -padx => 5);
$card_warn->Label(-text => "ADVERTENCIAS", -font => ["Arial", 9, "bold"], -bg => "#422006", -fg => "#fde047")->pack();
my $lbl_warn = $card_warn->Label(-textvariable => \$cnt_alerta, -font => ["Arial", 18, "bold"], -bg => "#422006", -fg => "#eab308")->pack();

# Tarjeta Informativos
my $card_info = $kpi_frame->Frame(-bg => "#052e16", -bd => 1, -relief => "solid", -padx => 20, -pady => 8)->pack(-side => "left", -expand => 1, -fill => "x", -padx => 5);
$card_info->Label(-text => "INFORMATIVOS", -font => ["Arial", 9, "bold"], -bg => "#052e16", -fg => "#86efac")->pack();
my $lbl_info = $card_info->Label(-textvariable => \$cnt_info, -font => ["Arial", 18, "bold"], -bg => "#052e16", -fg => "#22c55e")->pack();

# --- ÁREA DE REGISTROS EN VIVO ---
my $tabla = $mw->Scrolled(
    "Text",
    -scrollbars => "oe",
    -bg         => "#09090b",
    -fg         => "#e4e4e7",
    -font       => ["Monospace", 10],
    -height     => 18
)->pack(-padx => 15, -pady => 5, -fill => "both", -expand => 1);

# Estilos de color por severidad
$tabla->tagConfigure("HEADER",  -foreground => "#a1a1aa", -font => ["Monospace", 10, "bold"]);
$tabla->tagConfigure("CRITICO", -foreground => "#f87171", -font => ["Monospace", 10, "bold"]);
$tabla->tagConfigure("ALERTA",  -foreground => "#facc15");
$tabla->tagConfigure("INFO",    -foreground => "#4ade80");

# Encabezado de columnas
my $encabezado = sprintf("%-21s %-11s %-12s %s\n", "FECHA/HORA", "NIVEL", "CATEGORIA", "DIAGNOSTICO");
$tabla->insert("end", $encabezado, "HEADER");
$tabla->insert("end", "-" x 92 . "\n", "HEADER");

# --- BARRA INFERIOR DE CONTROLES ---
my $footer = $mw->Frame(-bg => "#18181b", -pady => 8)->pack(-fill => "x", -padx => 15);

$footer->Button(
    -text    => "Limpiar Pantalla",
    -bg      => "#27272a",
    -fg      => "#ffffff",
    -command => sub {
        $tabla->delete("3.0", "end");
        ($cnt_critico, $cnt_alerta, $cnt_info) = (0, 0, 0);
    }
)->pack(-side => "left");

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

        # Actualizar contadores
        if ($nivel eq "CRITICO") { $cnt_critico++; $mw->bell(); } # Pitido en críticos
        elsif ($nivel eq "ALERTA") { $cnt_alerta++; }
        else { $cnt_info++; }

        my $fila = sprintf("%-21s %-11s %-12s %s\n", $fecha, "[$nivel]", $cat, $msg);
        $tabla->insert("end", $fila, $nivel);
        $tabla->see("end");
    }
});

MainLoop;