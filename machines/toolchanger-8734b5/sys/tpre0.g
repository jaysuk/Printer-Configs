; tpre0.g
; called before tool 0 is selected
var x = global.tool0x
var y1 = global.tool0y1
var y2 = global.tool0y2
var y3 = global.tool0y3
var y4 = global.tool0y4

;Unlock Coupler
M98 P"/macros/Coupler - Unlock"

;Move to location
G53 G1 X{var.x} Y{var.y1} F50000

;Move in
G53 G1 X{var.x} Y{var.y2} F50000

;Collect
G53 G1 X{var.x} Y{var.y3} F2500

;Close Coupler
M98 P"/macros/Coupler - Lock"

;WARNING! WARNING! WARNING! WARNING! WARNING! WARNING! WARNING! WARNING! WARNING! WARNING! WARNING! WARNING!
;if you are using non-standard length hotends ensure the bed is lowered enough BEFORE undocking the tool!
G91
G1 Z10 F1000
G90

;Move Out
G53 G1 X{var.x} Y{var.y4} F4000
