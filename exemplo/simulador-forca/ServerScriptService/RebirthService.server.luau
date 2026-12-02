-- Rebirth: zera a força e dá +1 rebirth (multiplicador permanente).
-- O servidor confere o custo; o cliente só pede.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local RebirthRemote = ReplicatedStorage.Remotes.Rebirth

local REBIRTH_COOLDOWN = 1 -- segundos, evita pedidos repetidos
local lastRebirth: { [Player]: number } = {}

RebirthRemote.OnServerEvent:Connect(function(player: Player)
	local now = os.clock()
	local last = lastRebirth[player]
	if last and now - last < REBIRTH_COOLDOWN then
		return
	end
	lastRebirth[player] = now

	local ls = player:FindFirstChild("leaderstats")
	if not ls then
		return
	end

	local cost = Config.getRebirthCost(ls.Rebirths.Value)
	if ls.Strength.Value < cost then
		return
	end

	ls.Strength.Value = 0
	ls.Rebirths.Value += 1
end)

Players.PlayerRemoving:Connect(function(player)
	lastRebirth[player] = nil
end)
