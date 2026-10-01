; ==============================================================================
; Nozzle Wipe / Brush Macro (RepRapFirmware 3)
; Coordinates: Brush spans X50 to X100 at Y305, contact at Z7.5
; ==============================================================================

; --- 1. Safety Check: Ensure Axes Are Homed ---
if !move.axes[0].homed || !move.axes[1].homed || !move.axes[2].homed
    M118 P0 S"Homing axes prior to wiping..."
    G28

; --- 2. Heat the Nozzle ---
; Sets a default cleaning temp (180°C softens plastic without drooling).
; You can override this by passing 'S' when calling: M98 P"wipe.g" S215
var targetTemp = 180

if exists(param.S)
    set var.targetTemp = param.S
elif state.currentTool >= 0 && tools[state.currentTool].active[0] > 140
                       ; If the tool is already assigned a working temperature, match it
    set var.targetTemp = tools[state.currentTool].active[0]

M118 P0 S{"Heating nozzle to " ^ var.targetTemp ^ "C..."}
M104 S{var.targetTemp} ; Set target temperature
M116 S5                ; Wait until within 5°C of target

; --- 3. Approach the Brush ---
G90                    ; Absolute coordinates
G1 Z15 F1800           ; Raise to clearance height to avoid bed clips
G1 X45 Y305 F6000      ; Rapid move to staging position (just outside brush)
G1 Z7.5 F600           ; Lower nozzle to brush contact height

; --- 4. Scrubbing Routine ---
; Performs 5 back-and-forth wipe passes at 100 mm/s (F6000)
while iterations < 5
    G1 X100 Y305 F6000 ; Forward stroke across brush
    G1 X50  Y305 F6000 ; Reverse stroke across brush

; --- 4. Scrubbing Routine ---
; Performs 5 back-and-forth wipe passes at 100 mm/s (F6000)
while iterations < 5
    G1 X100 Y305 F12000 ; Forward stroke across brush
    G1 X50  Y305 F12000 ; Reverse stroke across brush

; Flick exit stroke to sever any lingering ooze
G1 X105 Y305 F9000

; --- 5. Exit & Clearance ---
G1 Z15 F1800           ; Lift off brush
G1 X100 Y285 F6000     ; Move bed/head away from the brush envelope
M118 P0 S"Nozzle wiping complete."

if !exists(param.A)
    M568 P0 S0 A0                           ; hotend off — standalone homing, not part of a print start