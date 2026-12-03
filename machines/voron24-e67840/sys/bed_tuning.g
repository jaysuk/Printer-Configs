
;  Parameters (must be set in slicer start G-code):
;    A = whether bed fans are required

var bed_fans = false

if exists(param.A)
    if param.A == 1
        set var.bed_fans = true

if var.bed_fans
    ; Bed fans running
    M307 H0 R1.928 K1.439:0.000 D1.08 E1.35 S1.00 B0
else
    ; No Bed Fans Running
    M307 H0 R1.793 K0.817:0.000 D1.08 E1.35 S1.00 B0