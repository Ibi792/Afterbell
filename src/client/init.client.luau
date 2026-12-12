--!strict
-- Client entry point. Starts UI controllers.

local CalendarHud = require(script.Controllers.CalendarHud)
local DialogueHud = require(script.Controllers.DialogueHud)
local QuizHud = require(script.Controllers.QuizHud)
local StatsHud = require(script.Controllers.StatsHud)
local ZoneHud = require(script.Controllers.ZoneHud)

task.spawn(CalendarHud.start)
task.spawn(StatsHud.start)
task.spawn(ZoneHud.start)
task.spawn(DialogueHud.start)
task.spawn(QuizHud.start)
