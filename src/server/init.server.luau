--!strict
-- Server entry point. Creates shared remotes, then starts each service in order.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage

local SaveService = require(script.Services.SaveService)
local CalendarService = require(script.Services.CalendarService)
local StatsService = require(script.Services.StatsService)
local WorldBuilder = require(script.Services.WorldBuilder)

WorldBuilder.start()
CalendarService.start(remotes)
StatsService.start(remotes)
SaveService.start()

print("[Afterbell] Server ready")
