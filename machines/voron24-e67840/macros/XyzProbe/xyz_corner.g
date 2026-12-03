; xyz_corner.g - XYZ corner probe for touch plate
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

; Move from the jogged start position to the plate's center and probe Z
G1 Z5 F{param.I}
G1 X{(param.G / 2 - param.E) * param.A} Y{(param.H / 2 - param.F) * param.B} F{param.I}
G38.2 Z{-(5 + param.J)} F{param.I} K0
G10 L20 Z{param.D}
G1 Z5 F{param.I}

; Pause here (retracted, so Cancel leaves the endmill clear rather than at the touch point). RRF
; doesn't roll back the G10 L20 above on a cancelled macro, so the message says so plainly.
M291 R"Z Probed" P{"Z zeroed. Cancelling now KEEPS this Z offset. Continue to the X edge?"} S3

; Move past the X edge, drop to plate-side height, probe inward
G1 X{(param.G / 2 + 5 + param.C / 2) * param.A * -1} F{param.I}
G1 Z{-5 - param.D / 2} F{param.I}
G38.2 X{(param.G / 2 + 5 + param.C / 2 + param.J) * param.A} F{param.I} K0
G10 L20 X{(param.E + param.C / 2) * -1 * param.A}
G1 X{-5 * param.A} F{param.I}
G1 Z{5 + param.D / 2} F{param.I}

; Pause here (retracted). Cancelling keeps both the Z and X offsets already set above.
M291 R"X Probed" P{"X zeroed. Cancelling now KEEPS Z+X offsets. Continue to the Y edge?"} S3

; Move past the Y edge, drop to plate-side height, probe inward
G1 X{(5 + param.G / 2) * param.A} Y{(param.H / 2 + 5 + param.C / 2) * param.B * -1} F{param.I}
G1 Z{-5 - param.D / 2} F{param.I}
G38.2 Y{(param.H / 2 + 5 + param.C / 2 + param.J) * param.B} F{param.I} K0
G10 L20 Y{(param.F + param.C / 2) * -1 * param.B}
G1 Y{-5 * param.B} F{param.I}
G1 Z{5 + param.D / 2} F{param.I}

; Pause here (retracted). Cancelling keeps all three offsets already set above.
M291 R"Y Probed" P{"Y zeroed. Cancelling now KEEPS all three offsets."} S3

; Return to the newly-set zero
G1 X{(param.G / 2 - param.E) * param.A * -1} F{param.I}
G90
G1 X0 Y0 F{param.I}
