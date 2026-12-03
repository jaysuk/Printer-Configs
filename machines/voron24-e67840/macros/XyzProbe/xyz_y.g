; xyz_y.g - Y-only probe for touch plate
; FL-XYZ-PROBE-MACRO-VERSION: 2
; Part of Flexible Layouts' XYZ Probe widget - adapted from the probing concept in
; FelixHauser/Duet-XYZ-Probe, using G38.2 (Straight Probe) instead of M585 so it doesn't touch
; tool offsets. Requires RRF 3.6.0 or later (G38.2's F parameter).
;
; This file is yours to customize. Just leave the param.* variables below alone: they're filled
; in automatically from the widget every time you press a button. If you replace one with a
; fixed number, that field will stop having any effect on this macro.
;
; param.A  X direction sign (+1 or -1) - which way "into the stock" is for this corner
; param.B  Y direction sign (+1 or -1)
; param.C  Endmill Diameter (mm)
; param.D  Plate Thickness (mm)
; param.E  X-Axis Offset (mm, corner-adjusted)
; param.F  Y-Axis Offset (mm, corner-adjusted)
; param.G  Plate X Dimension (mm, corner-adjusted)
; param.H  Plate Y Dimension (mm, corner-adjusted)
; param.I  Feedrate (mm/min)
; param.J  Search overtravel margin (mm) - how far past the assumed edge each probe searches
;          before giving up

G91

G1 Z5 F{param.I}
G1 X{(param.G / 2 - param.E) * param.A} Y{(param.H / 2 - param.F) * param.B} F{param.I}
G1 Y{(param.H / 2 + 5 + param.C / 2) * param.B * -1} F{param.I}
G1 Z{-5 - param.D / 2} F{param.I}
G38.2 Y{(param.H / 2 + 5 + param.C / 2 + param.J) * param.B} F{param.I} K0
G10 L20 Y{(param.F + param.C / 2) * -1 * param.B}
G1 Y{-5 * param.B} F{param.I}
G1 Z{5 + param.D / 2} F{param.I}
G1 X{(param.G / 2 - param.E) * param.A * -1} F{param.I}

G90
G1 Y0 F{param.I}
