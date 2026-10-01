; ███████╗████████╗ █████╗ ████████╗██╗   ██╗███████╗
; ██╔════╝╚══██╔══╝██╔══██╗╚══██╔══╝██║   ██║██╔════╝
; ███████╗   ██║   ███████║   ██║   ██║   ██║███████╗
; ╚════██║   ██║   ██╔══██║   ██║   ██║   ██║╚════██║
; ███████║   ██║   ██║  ██║   ██║   ╚██████╔╝███████║
; ╚══════╝   ╚═╝   ╚═╝  ╚═╝   ╚═╝    ╚═════╝ ╚══════╝
;
; ┌─────────────────────────────────────────────────────────┐
; │  SET_STATUS.g  -  Stealthburner LED Status Control      │
; └─────────────────────────────────────────────────────────┘
;
;  Sets the Stealthburner logo LED (index 1) to a colour
;  representing the current machine state, and controls
;  the nozzle LEDs (index 2 & 3) independently.
;
;  Call with a status string:
;    M98 P"0:/macros/SET_STATUS.g" S"idle"
;    M98 P"0:/macros/SET_STATUS.g" S"homing"
;    M98 P"0:/macros/SET_STATUS.g" S"probing"
;    M98 P"0:/macros/SET_STATUS.g" S"heating"
;    M98 P"0:/macros/SET_STATUS.g" S"printing"
;    M98 P"0:/macros/SET_STATUS.g" S"paused"
;    M98 P"0:/macros/SET_STATUS.g" S"cancelled"
;    M98 P"0:/macros/SET_STATUS.g" S"cooling"
;    M98 P"0:/macros/SET_STATUS.g" S"off"
;
;  LED strip layout (M950 C"124.rgbled"):
;    Index 1  →  Logo LED  (status colour)
;    Index 2  →  Nozzle LED left
;    Index 3  →  Nozzle LED right
;
;  M150 format:  M150 E<index> R<red> U<green> B<blue> P<brightness> F0
;    F0 = apply immediately (not buffered)
;
; ─────────────────────────────────────────────────────────────

; ── Read the requested status ─────────────────────────────────────────────────
var status = { param.S }

; ── Logo LED — colour by status ───────────────────────────────────────────────
if { var.status == "idle" }
    M150 E0 R255 U255 B255 P50  S1 F1 ; White (dim)  —  ready and waiting

elif { var.status == "homing" }
    M150 E0 R255 U200 B0   P255 S1 F1 ; Yellow       —  axes moving to endstops

elif { var.status == "probing" }
    M150 E0 R0   U200 B255 P255 S1 F1 ; Cyan         —  bed probing / mesh

elif { var.status == "heating" }
    M150 E0 R255 U80  B0   P255 S1 F1 ; Orange       —  waiting for temperature

elif { var.status == "printing" }
    M150 E0 R0   U200 B0   P255 S1 F1 ; Green        —  actively printing

elif { var.status == "paused" }
    M150 E0 R255 U140 B0   P255 S1 F1 ; Amber        —  print paused

elif { var.status == "cancelled" }
    M150 E0 R255 U0   B0   P255 S1 F1 ; Red          —  print cancelled or stopped

elif { var.status == "cooling" }
    M150 E0 R0   U50  B255 P150 S1 F1 ; Blue         —  cooling down after print

elif { var.status == "off" }
    M150 E0 R0   U0   B0   P0   S1 F1 ; Off          —  LEDs fully dark

; ── Nozzle LEDs — white while printing, off otherwise ─────────────────────────
if { var.status == "printing" }
    M150 E0 R255 U255 B255 P255 S2 F0    ; Both nozzle LEDs — white
else
    M150 E0 R0 U0 B0 P0 S2 F0            ; Both nozzle LEDs — off
