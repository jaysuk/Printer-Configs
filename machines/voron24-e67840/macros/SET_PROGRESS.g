; ██████╗ ██████╗  ██████╗  ██████╗ ██████╗ ███████╗███████╗███████╗
; ██╔══██╗██╔══██╗██╔═══██╗██╔════╝ ██╔══██╗██╔════╝██╔════╝██╔════╝
; ██████╔╝██████╔╝██║   ██║██║  ███╗██████╔╝█████╗  ███████╗███████╗
; ██╔═══╝ ██╔══██╗██║   ██║██║   ██║██╔══██╗██╔══╝  ╚════██║╚════██║
; ██║     ██║  ██║╚██████╔╝╚██████╔╝██║  ██║███████╗███████║███████║
; ╚═╝     ╚═╝  ╚═╝ ╚═════╝  ╚═════╝ ╚═╝  ╚═╝╚══════╝╚══════╝╚══════╝
;
; ┌─────────────────────────────────────────────────────────────────┐
; │  SET_PROGRESS.g  -  Print Progress LED via Layer Change Hook    │
; └─────────────────────────────────────────────────────────────────┘
;
;  Blends the logo LED from green → blue as the print progresses,
;  using current Z height vs maximum Z height as the progress ratio.
;
;  Called from preFlight's "After layer change G-code" field:
;
;    M98 P"0:/macros/SET_PROGRESS.g" L[layer_z] T[max_layer_z]
;
;  Parameters:
;    L  =  current layer Z height in mm   (preFlight: [layer_z])
;    T  =  maximum layer Z height in mm   (preFlight: [max_layer_z])
;
;  Progress is calculated as L / T, so no total layer count needed.
;
;  Colour blend:
;    0%   →  Green  (R0   G200 B0)
;    50%  →  Teal   (R0   G100 B100)
;    100% →  Blue   (R0   G0   B200)
;
;  LED layout:
;    Index 1  →  Logo LED  (progress colour)
;    Index 2  →  Nozzle left  (white — set by start macro)
;    Index 3  →  Nozzle right (white — set by start macro)
;
; ─────────────────────────────────────────────────────────────────────

; ── Guard: do nothing if parameters are missing or invalid ───────────
if !exists(param.L) || !exists(param.T)
    echo "SET_PROGRESS.g: missing L or T parameter — skipping"
    M99

if { param.T <= 0 }
    M99

; ── Calculate progress as a 0.0–1.0 ratio ────────────────────────────
var ratio = { min(param.L / param.T, 1.0) }

; ── Blend logo LED: green (0%) → teal (50%) → blue (100%) ────────────
var green = { max(0,   floor(200 - (var.ratio * 200))) }
var blue  = { min(200, floor(var.ratio * 200)) }

M150 E0 R0 U{var.green} B{var.blue} P255 S1 F1 ; Logo LED (progress colour)
M150 E0 R255 U255 B255 P255 S2 F0             ; Keep both nozzle LEDs illuminated white

; ── Echo progress to console ─────────────────────────────────────────
echo "Progress: " ^ param.L ^ "mm of " ^ param.T ^ "mm (" ^ floor(var.ratio * 100) ^ "%)"
