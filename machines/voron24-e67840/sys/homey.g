; ██╗  ██╗ ██████╗ ███╗   ███╗███████╗    ██╗   ██╗
; ██║  ██║██╔═══██╗████╗ ████║██╔════╝    ╚██╗ ██╔╝
; ███████║██║   ██║██╔████╔██║█████╗       ╚████╔╝
; ██╔══██║██║   ██║██║╚██╔╝██║██╔══╝        ╚██╔╝
; ██║  ██║╚██████╔╝██║ ╚═╝ ██║███████╗       ██║
; ╚═╝  ╚═╝ ╚═════╝ ╚═╝     ╚═╝╚══════╝       ╚═╝
;
; ┌────────────────────────────────────────────────────┐
; │  homey.g  -  Home Y Axis  (G28 Y)                  │
; └────────────────────────────────────────────────────┘
;
;  Called when homing Y only.
;  Lifts Z first to avoid crashes, homes Y with a
;  two-pass approach for accuracy, then lowers Z.
;
; ────────────────────────────────────────────────────────

G91               ; Switch to relative positioning
G1 H2 Z5 F6000    ; Lift Z 5mm to clear any obstacles

if sensors.endstops[1].triggered = true     ; if we're hard against the endstop we need to move away
	M564 H0 S0
	G1 Y-20 F1200
	M564 H1 S1
	M400
	if sensors.endstops[1].triggered = true
		abort "Y Endstop appears to be faulty.  Still in triggered state."

; ── Step 1: Home Y — fast pass ───────────────────────────
G1 H1 Y350 F1800 ; Move quickly to Y endstop (stops on trigger)
if result != 0
	abort "Print cancelled due to error during fast homing"

; ── Step 2: Home Y — slow pass (accuracy) ────────────────
G1 Y-5 F6000    ; Back off 5mm from endstop
G1 H1 Y350 F360  ; Move slowly back to Y endstop
if result != 0
	abort "Print cancelled due to error during slow homing"
G1 Y-5 F6000    ; Back off 5mm from endstop

G1 H2 Z-5 F6000   ; Lower Z back to original height
G90               ; Switch back to absolute positioning
