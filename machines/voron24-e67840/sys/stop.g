; ███████╗████████╗ ██████╗ ██████╗
; ██╔════╝╚══██╔══╝██╔═══██╗██╔══██╗
; ███████╗   ██║   ██║   ██║██████╔╝
; ╚════██║   ██║   ██║   ██║██╔═══╝
; ███████║   ██║   ╚██████╔╝██║
; ╚══════╝   ╚═╝    ╚═════╝ ╚═╝
;
; ┌────────────────────────────────────────────────────┐
; │  stop.g  -  Stop / Cancel Print  (M0)              │
; └────────────────────────────────────────────────────┘
;
;  Called automatically when M0 (Stop) is processed,
;  such as when a print is cancelled via the web interface.
;  Add commands here to run on cancel — e.g. park the
;  toolhead, turn off heaters, or retract filament.
;
; ────────────────────────────────────────────────────────

M98 P"0:/macros/SET_STATUS.g" S"cancelled"                                                   ; Logo: red — print cancelled

; stop.g
; called when M0 (Stop) is run (e.g. when a print from SD card is cancelled)
; 
M106 P0 S0                                                                                   ; turn off the print cooling fan
M220 S100                                                                                    ; reset speed factor override percentage to 100%
M221 D0 S100                                                                                 ; reset extrude factor override percentage to 100%
if heat.heaters[1].current > heat.coldRetractTemperature                                     ; check extruder is hot enough to retract
    G1 E-2 F300                                                                              ; retract the filament a bit before lifting the nozzle to release some of the pressure
G90                                                                                          ; absolute positioning
if {(move.axes[2].machinePosition) < (move.axes[2].max - 10)}                                ; check if there's sufficient space to raise head
    M291 P{"Raising head to...  " ^ (move.axes[2].machinePosition+5)}  R"Raising head" S0 T5 ; message box to announce movement
    G1 Z{move.axes[2].machinePosition+5} F9000                                               ; move Z up a bit
G1 X{(move.axes[0].min+move.axes[0].max)/2} Y{move.axes[1].max-5}                            ; move print head to the back centre
M400                                                                                         ; wait for current moves to finish
if !global.overrideHotendOff                                                                 ; check if hotend should be turned off
    M568 P0 R0 S0 A0                                                                         ; set T0 and temps off
if !global.overrideBedOff                                                                    ; check if bed should be turned off
    M140 S-273.1                                                                             ; set heated bed heater off 
    G5001                                                                                    ; Turn off the bed fans
    M98 P"0:/sys/bed_tuning.g" A0                                                            ; set the bed type back to no fans
G92 E0                                                                                       ; reset extrusion position
M18 X Y E0                                                                                   ; disable XY & E only — keep Z powered to prevent gantry drop!
set global.slicerHotendTempOverride = false                                                  ; reset extruder temp override
set global.slicerBedTempOverride = false                                                     ; reset bed temp override