; ██╗  ██╗ ██████╗ ███╗   ███╗███████╗     █████╗ ██╗     ██╗
; ██║  ██║██╔═══██╗████╗ ████║██╔════╝    ██╔══██╗██║     ██║
; ███████║██║   ██║██╔████╔██║█████╗      ███████║██║     ██║
; ██╔══██║██║   ██║██║╚██╔╝██║██╔══╝      ██╔══██║██║     ██║
; ██║  ██║╚██████╔╝██║ ╚═╝ ██║███████╗    ██║  ██║███████╗███████╗
; ╚═╝  ╚═╝ ╚═════╝ ╚═╝     ╚═╝╚══════╝    ╚═╝  ╚═╝╚══════╝╚══════╝
;
; ┌────────────────────────────────────────────────────┐
; │  homeall.g  -  Home All Axes  (G28)                │
; └────────────────────────────────────────────────────┘
;
;  Called automatically when G28 is run.
;  Sequence:
;    1. Lift Z to clear any obstacles
;    2. Home X + Y simultaneously (fast pass)
;    3. Back off and re-home X + Y (slow pass for accuracy)
;    4. Home Z
;
; ────────────────────────────────────────────────────────
M98 P"0:/macros/SET_STATUS.g" S"homing"   ; Logo: yellow — axes moving to endstops
M98 P"homey.g"
M98 P"homex.g"
if exists(param.A)
    M98 P"homez.g" A{param.A}
else
    M98 P"homez.g"
M98 P"0:/macros/SET_STATUS.g" S"idle"     ; Logo: white (dim) — homing complete