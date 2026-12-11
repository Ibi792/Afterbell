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
local BondsService = require(script.Services.BondsService)
local DialogueService = require(script.Services.DialogueService)
local NpcService = require(script.Services.NpcService)

WorldBuilder.start()
CalendarService.start(remotes)
StatsService.start(remotes)
BondsService.start()
DialogueService.start(remotes)
NpcService.start()
SaveService.start()

print("[Afterbell] Server ready")
