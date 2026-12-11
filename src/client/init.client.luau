--!strict
-- Client entry point. Starts UI controllers.

local CalendarHud = require(script.Controllers.CalendarHud)
local StatsHud = require(script.Controllers.StatsHud)

task.spawn(CalendarHud.start)
task.spawn(StatsHud.start)
