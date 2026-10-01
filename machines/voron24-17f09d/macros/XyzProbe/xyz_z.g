; xyz_z.g - Z-only probe for touch plate
; FL-XYZ-PROBE-MACRO-VERSION: 2
; Part of Flexible Layouts' XYZ Probe widget - adapted from the probing concept in
; FelixHauser/Duet-XYZ-Probe, using G38.2 (Straight Probe) instead of M585 so it doesn't touch
; tool offsets. Requires RRF 3.6.0 or later (G38.2's F parameter).
;
; This file is yours to customize. Just leave the param.* variables below alone: they're filled
; in automatically from the widget every time you press a button. If you replace one with a
; fixed number, that field will stop having any effect on this macro.
;
; param.D  Plate Thickness (mm)
; param.I  Feedrate (mm/min)
; param.J  Search overtravel margin (mm)
;
; Probes straight down wherever the machine currently is - use this to re-check Z without
; repeating a full corner probe.

G91

G38.2 Z{-(5 + param.J)} F{param.I} K0
G10 L20 Z{param.D}
G1 Z5 F{param.I}

G90
