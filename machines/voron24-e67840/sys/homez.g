; ██╗  ██╗ ██████╗ ███╗   ███╗███████╗    ███████╗
; ██║  ██║██╔═══██╗████╗ ████║██╔════╝    ╚══███╔╝
; ███████║██║   ██║██╔████╔██║█████╗        ███╔╝
; ██╔══██║██║   ██║██║╚██╔╝██║██╔══╝       ███╔╝
; ██║  ██║╚██████╔╝██║ ╚═╝ ██║███████╗    ███████╗
; ╚═╝  ╚═╝ ╚═════╝ ╚═╝     ╚═╝╚══════╝    ╚══════╝
;
; ┌────────────────────────────────────────────────────┐
; │  homez.g  -  Home Z Axis  (G28 Z)                  │
; └────────────────────────────────────────────────────┘
;
;  Called when homing Z only (also called by homeall.g).
;  Sequence:
;    1. Configure probe for initial single-point approach
;    2. Home XY if not already done
;    3. Pre-heat nozzle for thermal stability (reduces LDC1612 drift)
;    4. Centre toolhead and take initial Z reference (G30)
;    5. Level the gantry (G32 — adjusts all 4 Z leadscrews)
;    6. Precision single probe with thermal expansion compensation
;    7. Restore probe settings for normal mesh use
;
;  Optional parameter:
;    A  —  if present, the hotend is left on after homing
;          (start_print.g does NOT pass A, so hotend is turned off)
;
; ────────────────────────────────────────────────────────

; ── Phase 1: Ensure XY is homed before attempting Z ──────────────────────────
if !move.axes[0].homed || !move.axes[1].homed
    G28 XY                                  ; home X and Y first

; ── Phase 2: Pre-heat nozzle for thermal stability during probing ─────────────
M98 P"0:/macros/SET_STATUS.g" S"heating"    ; Logo: orange — nozzle pre-heat for thermal stability
M568 P0 S{global.nozzleProbeTemperature} A2 ; heat hotend to probe temperature
M116 P0                                     ; wait for probe temperature

; ── Phase 3: Centre toolhead and take initial Z reference ─────────────────────
M98 P"0:/macros/SET_STATUS.g" S"probing"    ; Logo: cyan — probing bed
G91
G1 H2 Z5                                    ; raise 5 mm (no endstop) for clean downward approach
G90
G1 X{(move.axes[0].min + move.axes[0].max) / 2 - sensors.probes[0].offsets[0]} Y{(move.axes[1].min + move.axes[1].max) / 2 - sensors.probes[0].offsets[1]} F3600
M98 P"0:/macros/SZP/initial_approach"
G30                                         ; single probe — establishes current Z reference

M98 P"0:/sys/nozzle_wipe.g" A1

G1 X{(move.axes[0].min + move.axes[0].max) / 2 - sensors.probes[0].offsets[0]} Y{(move.axes[1].min + move.axes[1].max) / 2 - sensors.probes[0].offsets[1]} F3600

; ── Phase 6: Precision single probe with thermal expansion compensation ───────
M98 P"0:/macros/SZP/touch_mode"
G1 Z5                                       ; raise before final probe
G30                                         ; precision single probe
G1 Z2



; ── Phase 5: Level the gantry ─────────────────────────────────────────────────
G32                                         ; probe all 4 leadscrews and adjust until level

; ── Phase 6: Precision single probe with thermal expansion compensation ───────
M98 P"0:/macros/SZP/touch_mode"
G1 Z5                                       ; raise before final probe
G30                                         ; precision single probe
G1 Z2

M98 P"0:/macros/SZP/scanning_mode"

; ── Turn off hotend unless called with A (e.g. from a heating sequence) ───────
if !exists(param.A)
    M568 P0 S0 A0                           ; hotend off — standalone homing, not part of a print start