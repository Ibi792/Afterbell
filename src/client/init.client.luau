--!strict
-- Client entry point. Starts UI controllers.

local BondHud = require(script.Controllers.BondHud)
local CalendarHud = require(script.Controllers.CalendarHud)
local DialogueHud = require(script.Controllers.DialogueHud)
local NpcController = require(script.Controllers.NpcController)
local QuizHud = require(script.Controllers.QuizHud)
local StatsHud = require(script.Controllers.StatsHud)
local ZoneHud = require(script.Controllers.ZoneHud)

task.spawn(CalendarHud.start)
task.spawn(StatsHud.start)
task.spawn(ZoneHud.start)
task.spawn(DialogueHud.start)
task.spawn(QuizHud.start)
task.spawn(NpcController.start)
task.spawn(BondHud.start)
