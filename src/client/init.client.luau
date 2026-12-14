--!strict
-- Client entry point. Starts UI controllers.

local BattleHud = require(script.Controllers.BattleHud)
local BondHud = require(script.Controllers.BondHud)
local CalendarHud = require(script.Controllers.CalendarHud)
local DialogueHud = require(script.Controllers.DialogueHud)
local EchoPickHud = require(script.Controllers.EchoPickHud)
local NpcController = require(script.Controllers.NpcController)
local QuizHud = require(script.Controllers.QuizHud)
local StatsHud = require(script.Controllers.StatsHud)
local UndersideHud = require(script.Controllers.UndersideHud)
local ZoneHud = require(script.Controllers.ZoneHud)

task.spawn(CalendarHud.start)
task.spawn(StatsHud.start)
task.spawn(ZoneHud.start)
task.spawn(DialogueHud.start)
task.spawn(QuizHud.start)
task.spawn(EchoPickHud.start)
task.spawn(NpcController.start)
task.spawn(BondHud.start)
task.spawn(BattleHud.start)
task.spawn(UndersideHud.start)
