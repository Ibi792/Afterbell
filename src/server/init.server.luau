--!strict
-- Server entry point. Creates shared remotes, then starts each service in order.

local ReplicatedStorage = game:GetService("ReplicatedStorage")

local remotes = Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage

local CalendarService = require(script.Services.CalendarService)

CalendarService.start(remotes)

print("[Afterbell] Server ready")
