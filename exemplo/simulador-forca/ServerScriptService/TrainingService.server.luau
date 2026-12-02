-- Recebe pedidos de treino do cliente e decide o ganho no servidor.
-- O cliente nunca diz quanto ganhou: só pede "treinar".
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local TrainRemote = ReplicatedStorage.Remotes.Train

local lastTrain: { [Player]: number } = {}

TrainRemote.OnServerEvent:Connect(function(player: Player)
	local now = os.clock()
	local last = lastTrain[player]
	if last and now - last < Config.TRAIN_COOLDOWN then
		return -- cliques rápidos demais são ignorados (anti auto-clicker)
	end
	lastTrain[player] = now

	local ls = player:FindFirstChild("leaderstats")
	if not ls then
		return -- dados ainda não carregaram
	end

	-- Rebirth + Luvas + ferramenta equipada (atributos são escritos só pelo servidor)
	local gain = Config.BASE_STRENGTH_PER_CLICK
		* Config.getTrainMultiplier(ls.Rebirths.Value, player:GetAttribute("Upgrade_Gloves") or 0, player:GetAttribute("EquippedTool"))

	-- Bônus da zona (só se tiver a força mínima). ZoneId vem do ZoneService.
	local zone = Config.getZone(player:GetAttribute("ZoneId"))
	if zone and ls.Strength.Value >= zone.Required then
		gain *= zone.Multiplier
	end
	ls.Strength.Value += gain
end)

Players.PlayerRemoving:Connect(function(player)
	lastTrain[player] = nil
end)
