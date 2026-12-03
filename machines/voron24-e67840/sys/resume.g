; ██████╗ ███████╗███████╗██╗   ██╗███╗   ███╗███████╗
; ██╔══██╗██╔════╝██╔════╝██║   ██║████╗ ████║██╔════╝
; ██████╔╝█████╗  ███████╗██║   ██║██╔████╔██║█████╗
; ██╔══██╗██╔══╝  ╚════██║██║   ██║██║╚██╔╝██║██╔══╝
; ██║  ██║███████╗███████║╚██████╔╝██║ ╚═╝ ██║███████╗
; ╚═╝  ╚═╝╚══════╝╚══════╝ ╚═════╝ ╚═╝     ╚═╝╚══════╝
;
; ┌────────────────────────────────────────────────────┐
; │  resume.g  -  Resume Print                         │
; └────────────────────────────────────────────────────┘
;
;  Called automatically before a paused print resumes.
;  Sequence:
;    1. Return toolhead to above the last print position
;    2. Lower back down to the exact last print position
;    3. Re-prime the nozzle with extruded filament
;
;  Note: R1 restores coordinates saved at the point of pause.
;
; ────────────────────────────────────────────────────────

M98 P"0:/macros/SET_STATUS.g" S"printing"  ; Logo: green, nozzle: white — resuming print

G1 R1 X0 Y0 Z5 F6000 ; Move to 5mm above the last print position (restore coords)
M83                  ; Switch extruder to relative mode
G1 E1.2 F3600        ; Re-prime 1.2mm filament above the print (direct-drive safe)
G1 R1 X0 Y0 Z0 F3000 ; Lower smoothly back down to the exact last print position
