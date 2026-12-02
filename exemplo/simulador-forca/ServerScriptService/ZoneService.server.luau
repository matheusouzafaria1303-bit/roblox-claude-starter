-- Descobre em qual zona de treino cada jogador está e grava no atributo "ZoneId".
-- Feito no servidor, então o cliente não consegue mentir a zona.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local zonesFolder = workspace:WaitForChild("Map"):WaitForChild("Zones")

local CHECK_INTERVAL = 0.3

local function zoneAt(position: Vector3): string
	for _, model in zonesFolder:GetChildren() do
		local pad = model:FindFirstChild("Pad")
		if pad then
			local rel = pad.CFrame:PointToObjectSpace(position)
			local half = pad.Size / 2
			if math.abs(rel.X) <= half.X and math.abs(rel.Z) <= half.Z and rel.Y >= 0 and rel.Y <= Config.ZONE_HEIGHT then
				return pad:GetAttribute("ZoneId") or ""
			end
		end
	end
	return ""
end

while true do
	for _, player in Players:GetPlayers() do
		local character = player.Character
		local root = character and character:FindFirstChild("HumanoidRootPart")
		local id = root and zoneAt(root.Position) or ""
		if player:GetAttribute("ZoneId") ~= id then
			player:SetAttribute("ZoneId", id)
		end
	end
	task.wait(CHECK_INTERVAL)
end
