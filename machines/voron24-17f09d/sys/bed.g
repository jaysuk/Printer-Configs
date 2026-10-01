; ██████╗ ███████╗██████╗        ░██████╗
; ██╔══██╗██╔════╝██╔══██╗      ██╔════╝
; ██████╔╝█████╗  ██║  ██║      ██║  ███╗
; ██╔══██╗██╔══╝  ██║  ██║      ██║   ██║
; ██████╔╝███████╗██████╔╝      ╚██████╔╝
; ╚═════╝ ╚══════╝╚═════╝        ╚═════╝
;
; ┌─────────────────────────────────────────┐
; │  bed.g  -  Automatic Bed Compensation   │
; └─────────────────────────────────────────┘
;
;  Called automatically when G32 is run.
;  Clears any existing bed transform, then probes
;  the bed and applies mesh compensation.
;
; ─────────────────────────────────────────────

M290 R0 S0    ;  clear baby stepping
M561          ;  reset all bed adjustments
M400          ;  flush move queue

if !move.axes[0].homed || !move.axes[1].homed || !move.axes[2].homed
  echo "not all axes homed, homing axes first"
  G28

M98 P"0:/macros/SZP/initial_approach"

G30 K0 P0 X30 Y270 Z-99999   ; Leadscrew 0 (Rear-Left)
G30 K0 P1 X270 Y270 Z-99999  ; Leadscrew 1 (Rear-Right)
G30 K0 P2 X270 Y70 Z-99999   ; Leadscrew 2 (Front-Right)
G30 K0 P3 X30 Y70 Z-99999 S4 ; Leadscrew 3 (Front-Left)
echo "Current rough pass deviation: " ^ move.calibration.initial.deviation

M98 P"0:/macros/SZP/touch_mode"

G30 K0 P0 X30 Y270 Z-99999
G30 K0 P1 X270 Y270 Z-99999
G30 K0 P2 X270 Y70 Z-99999
G30 K0 P3 X30 Y70 Z-99999 S4
echo "Current touch pass deviation: " ^ move.calibration.initial.deviation

while move.calibration.initial.deviation > 0.008
        if iterations >= 5
            echo "Warning: Max QGL attempts reached. Final deviation: " ^ move.calibration.final.deviation
            break
        echo "Deviation over threshold. Executing pass" , iterations+2, "deviation", move.calibration.initial.deviation
        G30 K0 P0 X30 Y270 Z-99999
        G30 K0 P1 X270 Y270 Z-99999
        G30 K0 P2 X270 Y70 Z-99999
        G30 K0 P3 X30 Y70 Z-99999 S4
        echo "Current deviation: " ^ move.calibration.final.deviation
        continue
echo "Final deviation: " ^ move.calibration.final.deviation
G1 X{(move.axes[0].min + move.axes[0].max)/2 - sensors.probes[0].offsets[0]} Y{(move.axes[1].min + move.axes[1].max)/2 - sensors.probes[0].offsets[1]} Z5 F18000 
