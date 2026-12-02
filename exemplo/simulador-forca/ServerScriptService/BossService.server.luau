-- Luta com chefes: o jogador aciona o ProximityPrompt do chefe.
-- Vence se a força for >= Required; ganha moedas. Cada chefe tem cooldown por jogador.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local BossResult = ReplicatedStorage.Remotes.BossResult
local bossesFolder = workspace:WaitForChild("Map"):WaitForChild("Bosses")

-- cooldowns[player][bossId] = os.clock() da última vitória
local cooldowns: { [Player]: { [string]: number } } = {}

local function onFight(player: Player, boss)
	local ls = player:FindFirstChild("leaderstats")
	local coins = player:FindFirstChild("Coins")
	if not ls or not coins then
		return
	end

	cooldowns[player] = cooldowns[player] or {}
	local last = cooldowns[player][boss.Id]
	if last then
		local left = Config.BOSS_COOLDOWN - (os.clock() - last)
		if left > 0 then
			BossResult:FireClient(player, { Boss = boss.Name, Result = "Cooldown", Seconds = math.ceil(left) })
			return
		end
	end

	if ls.Strength.Value >= boss.Required then
		cooldowns[player][boss.Id] = os.clock()
		local reward = Config.getBossReward(boss.Reward, player:GetAttribute("Upgrade_Wallet") or 0)
		coins.Value += reward
		BossResult:FireClient(player, { Boss = boss.Name, Result = "Win", Reward = reward })
	else
		BossResult:FireClient(player, { Boss = boss.Name, Result = "Lose", Required = boss.Required })
	end
end

for _, npc in bossesFolder:GetChildren() do
	local boss = Config.getBoss(npc:GetAttribute("BossId"))
	local prompt = npc:FindFirstChild("FightPrompt", true)
	if boss and prompt then
		prompt.Triggered:Connect(function(player)
			onFight(player, boss)
		end)
	else
		warn("[BossService] Chefe sem config ou prompt:", npc.Name)
	end
end

Players.PlayerRemoving:Connect(function(player)
	cooldowns[player] = nil
end)
