; ███████╗████████╗ █████╗ ██████╗ ████████╗
; ██╔════╝╚══██╔══╝██╔══██╗██╔══██╗╚══██╔══╝
; ███████╗   ██║   ███████║██████╔╝   ██║
; ╚════██║   ██║   ██╔══██║██╔══██╗   ██║
; ███████║   ██║   ██║  ██║██║  ██║   ██║
; ╚══════╝   ╚═╝   ╚═╝  ╚═╝╚═╝  ╚═╝   ╚═╝
;
; ┌────────────────────────────────────────────────────┐
; │  start_print.g  -  Print Start Sequence            │
; └────────────────────────────────────────────────────┘
;
;  Called from the slicer's start G-code.
;  Sequence:
;    1. Validate nozzle diameter matches slicer profile
;    2. Heat bed (and optionally soak for ABS/ASA)
;    3. Home all axes
;    4. Level the gantry (G32)
;    5. Load or generate bed mesh
;    6. Heat hotend to printing temperature
;    7. Hand off to the print
;
;  Parameters (must be set in slicer start G-code):
;    A = first layer bed temperature (°C)
;    B = filament type string  e.g. "ABS", "PLA"
;    C = first layer hotend temperature (°C)
;    D = nozzle diameter the model was sliced for (mm)
;    E = print area min X (mm)   — used only when generatePrintOnlyMesh = true
;    F = print area max X (mm)   — used only when generatePrintOnlyMesh = true
;    H = print area min Y (mm)   — used only when generatePrintOnlyMesh = true
;    J = print area max Y (mm)   — used only when generatePrintOnlyMesh = true
;
;  Note: G, M, N and T cannot be used as parameter names in custom G-code files.
;
; ────────────────────────────────────────────────────────

var bed_heat_type = 0

; ── Reset cancellation flag ───────────────────────────────────────────────────
set global.Cancelled = false

; ── Store slicer temperatures in globals (only if not overridden) ─────────────
if exists(param.A) && !global.slicerBedTempOverride
    set global.slicerBedTemp = param.A
if exists(param.C) && !global.slicerHotendTempOverride
    set global.slicerHotendTemp = param.C

; ── Validate nozzle diameter ──────────────────────────────────────────────────
if exists(param.D)
    if global.nozzleDiameterInstalled != param.D
        abort "Nozzle diameter mismatch: printer has " ^ global.nozzleDiameterInstalled ^ " mm, gcode expects " ^ param.D ^ " mm"

if exists(param.B) && (param.B == "ABS" || param.B == "ASA")
    set var.bed_heat_type = 1
    G5000

M98 P"0:/sys/bed_tuning.g" A{var.bed_heat_type}

; ── Heat bed ──────────────────────────────────────────────────────────────────
M98 P"0:/macros/SET_STATUS.g" S"heating"                  ; Logo: orange — heating bed
M190 S{global.slicerBedTemp}                              ; heat to bed temperature (slicer or override)

; ── Chamber soak (ABS / ASA only) ────────────────────────────────────────────
if exists(param.B) && (param.B == "ABS" || param.B == "ASA")
    if !global.soakTimeOverride && global.soakTime != 0
        M98 P"start_after_delay.g" S{global.soakTime}

; ── Check for cancellation before homing ──────────────────────────────────────
if global.Cancelled
    M291 P"Print has been cancelled" S0 T3
    G4 S3
    abort "Print cancelled."
else
    M98 P"0:/macros/SET_STATUS.g" S"homing"               ; Logo: yellow — homing axes
    M98 P"homeall.g" A1                                   ; home all axes (A1 keeps hotend pre-heated for print start)

; ── Bed mesh ──────────────────────────────────────────────────────────────────
M98 P"0:/macros/SET_STATUS.g" S"probing"                  ; Logo: cyan — probing mesh (may already be set)

if global.generateMesh
    if global.generatePrintOnlyMesh && exists(param.E) && exists(param.F) && exists(param.H) && exists(param.J)
        M98 P"print_mesh_area.g" A{param.E} B{param.F} C{param.H} D{param.J}
    else
        G29                                               ; generate full mesh
else
    G29 S1                                                ; load saved mesh

; ── Heat hotend to printing temperature ───────────────────────────────────────
M98 P"0:/macros/SET_STATUS.g" S"heating"                  ; Logo: orange — heating hotend
M568 P0 S{global.slicerHotendTemp} A2                     ; heat to hotend temperature (slicer or override)
M116 P0                                                   ; wait for hotend to reach temperature

; ── Ready — hand off to the print ─────────────────────────────────────────────
M98 P"0:/macros/SET_STATUS.g" S"printing"                 ; Logo: green, nozzle: white — printing
