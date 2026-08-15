; maintenance-daemon.g - usage accumulator
; FL-MAINTENANCE-MACRO-VERSION: 4
; Part of Flexible Layouts' machine maintenance tracking.
;
; This file is yours to customize. Just leave the global.flMaint* variables alone - they're what
; Flexible Layouts reads back to compute spindle-on hours, print hours, filament used, tool changes,
; power-on time and filament-error counts.

if !exists(global.flMaintSpindleIndex)
	M99

; Each of these gets its OWN exists-guard, deliberately not one combined check - global.* variables
; survive a macro-file redeploy (they only clear on an actual reboot), so a machine already running
; an older version of this file may already have flMaintLastPollTime declared while a newer variable
; introduced later (e.g. flMaintLastExtruderPos) is not. A single shared guard would then skip
; seeding the new variable forever, since its guard condition is already false - "unknown variable"
; on every poll, permanently, until the next reboot. Per-variable guards seed each one exactly once,
; whichever poll first finds it missing, regardless of what else already exists.
if !exists(global.flMaintLastPollTime)
	global flMaintLastPollTime = state.upTime
if !exists(global.flMaintUnflushedSec)
	global flMaintUnflushedSec = 0
; Last-seen extruder position/tool are pure poll-to-poll comparison state, not part of the reported
; totals themselves - re-seeding them fresh (rather than persisting them) is correct, since
; move.extruders[].rawPosition itself resets to 0 on every boot too.
if !exists(global.flMaintLastExtruderPos)
	global flMaintLastExtruderPos = 0
if !exists(global.flMaintLastTool)
	global flMaintLastTool = state.currentTool
if !exists(global.flMaintEnabled)
	global flMaintEnabled = true
if !exists(global.flMaintPowerOnSec)
	global flMaintPowerOnSec = 0
; Seeded to the CURRENT status, not "ok" or "noMonitor" - seeding a fixed guess would falsely count
; the very first poll as a transition into (or out of) an error state if the monitor already happened
; to be in one when tracking was set up.
if !exists(global.flMaintLastFilamentStatus) && #sensors.filamentMonitors > 0
	global flMaintLastFilamentStatus = sensors.filamentMonitors[0].status

var dt = state.upTime - global.flMaintLastPollTime
; state.upTime resets to 0 on reboot - without this clamp, a reboot between two polls would show as
; a large negative delta and corrupt the accumulator instead of just losing that one interval.
if var.dt < 0
	set var.dt = 0
set global.flMaintLastPollTime = state.upTime

; Tracking can be paused without undeploying anything - flMaintLastPollTime (above) is kept current
; regardless, so re-enabling later doesn't count the paused interval as a sudden burst of activity.
if !global.flMaintEnabled
	M99

; Power-on time - unlike every other counter below, this is unconditional: it accumulates whenever
; the daemon polls at all (state.upTime itself is "time since boot", not "time since power applied",
; but the two are the same thing on a controller with no sleep/standby state).
set global.flMaintPowerOnSec = global.flMaintPowerOnSec + var.dt
set global.flMaintUnflushedSec = global.flMaintUnflushedSec + var.dt

; Spindle-on hours (CNC/laser). Guarded by #spindles so a machine with no spindle at this index -
; every FFF machine, or a CNC/laser machine before its first spindle is configured - never indexes
; a nonexistent array element (a hard RRF meta-gcode error, which would also abort the FFF tracking
; below since it's the same macro invocation).
if #spindles > global.flMaintSpindleIndex
	var spindleState = spindles[global.flMaintSpindleIndex].state
	if var.spindleState == "forward" || var.spindleState == "reverse"
		set global.flMaintSpindleSec = global.flMaintSpindleSec + var.dt
		set global.flMaintUnflushedSec = global.flMaintUnflushedSec + var.dt

; Print hours (FFF) - accumulated independently of spindle-on time, not derived from the M929 event
; log, so it still works even if the operator declined to enable event logging during setup.
if state.status == "processing"
	set global.flMaintPrintSec = global.flMaintPrintSec + var.dt
	set global.flMaintUnflushedSec = global.flMaintUnflushedSec + var.dt

; Filament used (FFF) - summed across every extruder. rawPosition is the slicer-commanded axis
; position, which G92 E0 resets constantly (virtually every layer/segment in common slicer output) -
; reading it as a running total would be wrong. Instead this diffs consecutive polls and clamps a
; negative delta (a reset happened) to nothing, the exact same defensive technique as the state.upTime
; reboot-clamp above, so a reset only ever loses that one interval rather than corrupting the total.
var totalExtruderPos = 0
; "iterations" is RRF's own built-in loop counter (0-based, auto-incremented on every "continue"
; back to the while-condition) - no need for a hand-rolled index variable.
while iterations < #move.extruders
	set var.totalExtruderPos = var.totalExtruderPos + move.extruders[iterations].rawPosition
var deltaE = var.totalExtruderPos - global.flMaintLastExtruderPos
if var.deltaE > 0
	set global.flMaintFilamentMm = global.flMaintFilamentMm + var.deltaE
set global.flMaintLastExtruderPos = var.totalExtruderPos

; Tool changes (FFF, or any multi-tool machine) - counts only an actual change from the previously
; polled tool, so re-selecting the same tool repeatedly (or a T-code that's a no-op because that tool
; is already active) doesn't inflate the count.
if state.currentTool != global.flMaintLastTool
	set global.flMaintToolChanges = global.flMaintToolChanges + 1
	set global.flMaintLastTool = state.currentTool

; Filament runout/jam/slippage count (extruder 0's monitor only, for now - mirrors the single-spindle
; simplification above). Counts a TRANSITION into a problem status, not every poll spent in one, so a
; sensor sitting in noFilament for several polls while the operator notices and fixes it still counts
; as exactly one event. noDataReceived is deliberately excluded from "problem" - it's the sensor's
; normal pre-extrusion state (no pulses seen yet), not a fault; noMonitor/ok are the two non-problem
; states RRF actually reports.
if #sensors.filamentMonitors > 0
	var fmStatus = sensors.filamentMonitors[0].status
	var fmWasProblem = global.flMaintLastFilamentStatus == "noFilament" || global.flMaintLastFilamentStatus == "tooLittleMovement" || global.flMaintLastFilamentStatus == "tooMuchMovement" || global.flMaintLastFilamentStatus == "sensorError"
	var fmIsProblem = var.fmStatus == "noFilament" || var.fmStatus == "tooLittleMovement" || var.fmStatus == "tooMuchMovement" || var.fmStatus == "sensorError"
	if var.fmIsProblem && !var.fmWasProblem
		set global.flMaintFilamentErrors = global.flMaintFilamentErrors + 1
	set global.flMaintLastFilamentStatus = var.fmStatus

if global.flMaintUnflushedSec >= 600
	M98 P"0:/macros/FlexibleLayouts/maintenance-flush.g"
	set global.flMaintUnflushedSec = 0
