; ██████╗  █████╗ ██╗   ██╗███████╗███████╗
; ██╔══██╗██╔══██╗██║   ██║██╔════╝██╔════╝
; ██████╔╝███████║██║   ██║███████╗█████╗
; ██╔═══╝ ██╔══██║██║   ██║╚════██║██╔══╝
; ██║     ██║  ██║╚██████╔╝███████║███████╗
; ╚═╝     ╚═╝  ╚═╝ ╚═════╝ ╚══════╝╚══════╝
;
; ┌────────────────────────────────────────────────────┐
; │  pause.g  -  Pause Print  (M25)                    │
; └────────────────────────────────────────────────────┘
;
;  Called automatically when a print is paused.
;  Sequence:
;    1. Retract filament to prevent ooze
;    2. Lift Z to clear the print
;    3. Park toolhead at X=0 Y=0 (front-left corner)
;
; ────────────────────────────────────────────────────────

M83            ; Switch extruder to relative mode
G1 E-1.2 F3600 ; Retract 1.2mm of filament to prevent ooze (direct-drive safe)

G91            ; Switch to relative positioning
if move.axes[2].machinePosition < (move.axes[2].max - 5)
    G1 Z5 F1200 ; Lift Z 5mm to clear the print surface
G90            ; Switch back to absolute positioning

G1 X300 Y300 F6000                         ; park toolhead at rear-right corner
M98 P"0:/macros/SET_STATUS.g" S"paused"   ; Logo: amber — print paused
