; tfree2.g
; called when tool 2 is freed

var x = global.tool2x
var y1 = global.tool2y1
var y2 = global.tool2y2
var y3 = global.tool2y3
var y4 = global.tool2y4

;Drop the bed
G91
G1 Z4 F1000
G90

;Purge nozzle
;M98 P"purge.g"

;Move In
G53 G1 X{var.x} Y{var.y4} F50000
G53 G1 X{var.x} Y{var.y1} F50000
G53 G1 X{var.x} Y{var.y2} F50000
G53 G1 X{var.x} Y{var.y3} F5000

;Open Coupler
M98 P"/macros/Coupler - Unlock"

;fan off
M106 P4 S0

;Move Out
G53 G1 X{var.x} Y{var.y4} F50000

