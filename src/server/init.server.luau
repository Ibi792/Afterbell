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
local PartyService = require(script.Services.PartyService)
local InventoryService = require(script.Services.InventoryService)
local WalletService = require(script.Services.WalletService)
local GearService = require(script.Services.GearService)
local SettingsService = require(script.Services.SettingsService)
local LevelService = require(script.Services.LevelService)
local HangoutService = require(script.Services.HangoutService)
local EchoService = require(script.Services.EchoService)
local QuizService = require(script.Services.QuizService)
local CombatService = require(script.Services.CombatService)
local UndersideService = require(script.Services.UndersideService)
local CrewService = require(script.Services.CrewService)
local SideBondService = require(script.Services.SideBondService)
local OutfitService = require(script.Services.OutfitService)
local ShopService = require(script.Services.ShopService)

WorldBuilder.start()
CalendarService.start(remotes)
StatsService.start(remotes)
BondsService.start()
DialogueService.start(remotes)
PartyService.start()
InventoryService.start()
WalletService.start()
GearService.start(remotes)
SettingsService.start(remotes)
LevelService.start()
HangoutService.start(remotes)
SideBondService.start(remotes)
OutfitService.start(remotes)
EchoService.start(remotes)
QuizService.start(remotes)
CombatService.start(remotes)
UndersideService.start(remotes)
CrewService.start(remotes)
task.spawn(ShopService.start, remotes) -- may wait for the hub map
SaveService.start()

print("[Afterbell] Server ready")
