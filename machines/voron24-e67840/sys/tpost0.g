; ████████╗██████╗  ██████╗ ███████╗████████╗    ████████╗ ██████╗
; ╚══██╔══╝██╔══██╗██╔═══██╗██╔════╝╚══██╔══╝    ╚══██╔══╝██╔═████╗
;    ██║   ██████╔╝██║   ██║███████╗   ██║           ██║   ██║██╔██║
;    ██║   ██╔═══╝ ██║   ██║╚════██║   ██║           ██║   ████╔╝██║
;    ██║   ██║     ╚██████╔╝███████║   ██║           ██║   ╚██████╔╝
;    ╚═╝   ╚═╝      ╚═════╝ ╚══════╝   ╚═╝           ╚═╝    ╚═════╝
;
; ┌────────────────────────────────────────────────────┐
; │  tpost0.g  -  Tool 0 Post-Select                   │
; └────────────────────────────────────────────────────┘
;
;  Called automatically after tool 0 has been selected.
;  Waits for the tool's heaters to reach their target
;  temperatures before allowing printing to continue.
;
; ────────────────────────────────────────────────────────

M98 P"0:/macros/SET_STATUS.g" S"heating"  ; Logo: orange — waiting for tool 0 to reach temperature
M116 P0                                   ; wait for all heaters on tool 0 to reach target temperature
M98 P"0:/macros/SET_STATUS.g" S"idle"     ; Logo: white (dim) — tool 0 at temperature, ready
