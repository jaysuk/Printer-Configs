; ██████╗ ██╗      ██████╗ ██████╗  █████╗ ██╗     ███████╗
; ██╔════╝ ██║     ██╔═══██╗██╔══██╗██╔══██╗██║     ██╔════╝
; ██║  ███╗██║     ██║   ██║██████╔╝███████║██║     ███████╗
; ██║   ██║██║     ██║   ██║██╔══██╗██╔══██║██║     ╚════██║
; ╚██████╔╝███████╗╚██████╔╝██████╔╝██║  ██║███████╗███████║
;  ╚═════╝ ╚══════╝ ╚═════╝ ╚═════╝ ╚═╝  ╚═╝╚══════╝╚══════╝
;
; ┌───────────────────────────────────────────────────────────┐
; │  globals.g  -  Global Variable Initialisation             │
; └───────────────────────────────────────────────────────────┘
;
;  Initialises all global variables used across macros.
;  Called from config.g at startup.  Safe to call more than
;  once — each variable is only created if it does not already
;  exist (so live values are never overwritten on a restart).
;
; ────────────────────────────────────────────────────────────

; ── Slicer temperatures ───────────────────────────────────────────────────────
if !exists(global.slicerBedTemp)
    global slicerBedTemp = 0                ; bed temp received from slicer (°C)
if !exists(global.slicerBedTempOverride)
    global slicerBedTempOverride = false    ; false = use slicer value; true overrides it
if !exists(global.slicerHotendTemp)
    global slicerHotendTemp = 0             ; hotend temp received from slicer (°C)
if !exists(global.slicerHotendTempOverride)
    global slicerHotendTempOverride = false ; false = use slicer value; true overrides it

; ── Chamber soak ──────────────────────────────────────────────────────────────
if !exists(global.soakTime)
    global soakTime = 15                    ; soak duration in minutes (used for ABS / ASA)
if !exists(global.soakTimeOverride)
    global soakTimeOverride = false         ; true = skip soak regardless of soakTime

; ── Safety overrides ──────────────────────────────────────────────────────────
if !exists(global.chamberCheckOverride)
    global chamberCheckOverride = false     ; true = skip chamber temperature check
if !exists(global.overrideBedOff)
    global overrideBedOff = false           ; true = leave bed heater on after print ends
if !exists(global.overrideHotendOff)
    global overrideHotendOff = false        ; true = leave hotend on after print ends

; ── Nozzle & probe settings ───────────────────────────────────────────────────
if !exists(global.nozzleDiameterInstalled)
    global nozzleDiameterInstalled = 0.6    ; installed nozzle diameter (mm) — must match slicer profile
if !exists(global.nozzleProbeTemperature)
    global nozzleProbeTemperature = 175     ; hotend temperature used during Z probing (°C)

; ── Print state ───────────────────────────────────────────────────────────────
if !exists(global.Cancelled)
    global Cancelled = false                ; set to true to cancel a deferred or in-progress sequence

; ── Mesh generation ───────────────────────────────────────────────────────────
if !exists(global.generateMesh)
    global generateMesh = false             ; true = generate a fresh mesh at print start
if !exists(global.generatePrintOnlyMesh)
    global generatePrintOnlyMesh = false    ; true = mesh only over the print area (requires print_area_mesh.g)