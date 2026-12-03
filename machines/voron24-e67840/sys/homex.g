; ██╗  ██╗ ██████╗ ███╗   ███╗███████╗    ██╗  ██╗
; ██║  ██║██╔═══██╗████╗ ████║██╔════╝    ╚██╗██╔╝
; ███████║██║   ██║██╔████╔██║█████╗       ╚███╔╝
; ██╔══██║██║   ██║██║╚██╔╝██║██╔══╝       ██╔██╗
; ██║  ██║╚██████╔╝██║ ╚═╝ ██║███████╗    ██╔╝ ██╗
; ╚═╝  ╚═╝ ╚═════╝ ╚═╝     ╚═╝╚══════╝    ╚═╝  ╚═╝
;
; ┌────────────────────────────────────────────────────┐
; │  homex.g  -  Home X Axis  (G28 X)                  │
; └────────────────────────────────────────────────────┘
;
 ; Called when homing X only.
 ; Lifts Z first to avoid crashes, homes X with a
 ; two-pass approach for accuracy, then lowers Z.

; ────────────────────────────────────────────────────────

G91              ; Switch to relative positioning
G1 H2 Z5 F6000   ; Lift Z 5mm to clear any obstacles

if sensors.endstops[0].triggered
    M564 H0 S0
    G1 X-20 F1200
    M564 H1 S1
    M400
    if sensors.endstops[0].triggered
        abort "X Endstop appears to be faulty.  Still in triggered state."

; ── Step 1: Home X — fast pass ───────────────────────────
G1 H1 X350 F1800 ; Move quickly to X endstop (stops on trigger)
if result != 0
	abort "Print cancelled due to error during fast homing"

; ── Step 2: Home X — slow pass (accuracy) ────────────────
G1 X-5 F6000     ; Back off 5mm from endstop
G1 H1 X350 F360  ; Move slowly back to X endstop
if result != 0
	abort "Print cancelled due to error during slow homing"
G1 X-5 F6000     ; Back off 5mm from endstop

G1 H2 Z-5 F6000  ; Lower Z back to original height
G90              ; Switch back to absolute positioning 