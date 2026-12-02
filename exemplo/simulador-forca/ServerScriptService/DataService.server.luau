-- Carrega, mantém e salva os dados dos jogadores.
-- Os valores ficam visíveis no placar via leaderstats.
local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Config = require(ReplicatedStorage.Shared.Config)

local store = DataStoreService:GetDataStore(Config.DATASTORE_NAME)

-- loaded[player] = true só se os dados carregaram bem.
-- Se o carregamento falhar, NÃO salvamos (evita apagar progresso real).
local loaded: { [Player]: boolean } = {}

local function keyFor(player: Player): string
	return "Player_" .. player.UserId
end

local function createLeaderstats(player: Player, data)
	local leaderstats = Instance.new("Folder")
	leaderstats.Name = "leaderstats"

	local strength = Instance.new("NumberValue")
	strength.Name = "Strength"
	strength.Value = data.Strength
	strength.Parent = leaderstats

	local rebirths = Instance.new("IntValue")
	rebirths.Name = "Rebirths"
	rebirths.Value = data.Rebirths
	rebirths.Parent = leaderstats

	-- Moedas ficam fora do placar, mas no Player
	local coins = Instance.new("IntValue")
	coins.Name = "Coins"
	coins.Value = data.Coins
	coins.Parent = player

	-- Dados da loja ficam como atributos (só o servidor altera)
	for _, key in Config.ATTRIBUTE_KEYS do
		player:SetAttribute(key, data[key])
	end

	leaderstats.Parent = player
end

local function readData(player: Player)
	local ls = player:FindFirstChild("leaderstats")
	local coins = player:FindFirstChild("Coins")
	if not ls or not coins then
		return nil
	end
	local data = {
		Strength = ls.Strength.Value,
		Rebirths = ls.Rebirths.Value,
		Coins = coins.Value,
	}
	for _, key in Config.ATTRIBUTE_KEYS do
		local value = player:GetAttribute(key)
		if value == nil then
			value = Config.DEFAULT_DATA[key]
		end
		data[key] = value
	end
	return data
end

local function loadPlayer(player: Player)
	local success, result = pcall(function()
		return store:GetAsync(keyFor(player))
	end)

	local data = table.clone(Config.DEFAULT_DATA)
	if success then
		if type(result) == "table" then
			for k, v in result do
				if data[k] ~= nil then
					data[k] = v
				end
			end
		end
		loaded[player] = true
	else
		warn("[DataService] Falha ao carregar", player.Name, result)
	end

	if player.Parent then
		createLeaderstats(player, data)
	end
end

local function savePlayer(player: Player)
	if not loaded[player] then
		return
	end
	local data = readData(player)
	if not data then
		return
	end
	local success, err = pcall(function()
		store:UpdateAsync(keyFor(player), function()
			return data
		end)
	end)
	if not success then
		warn("[DataService] Falha ao salvar", player.Name, err)
	end
end

Players.PlayerAdded:Connect(loadPlayer)
for _, p in Players:GetPlayers() do
	task.spawn(loadPlayer, p)
end

Players.PlayerRemoving:Connect(function(player)
	savePlayer(player)
	loaded[player] = nil
end)

-- Autosave periódico
task.spawn(function()
	while true do
		task.wait(Config.AUTOSAVE_INTERVAL)
		for _, p in Players:GetPlayers() do
			task.spawn(savePlayer, p)
		end
	end
end)

-- Salva todo mundo antes do servidor fechar
game:BindToClose(function()
	local pending = 0
	for _, p in Players:GetPlayers() do
		pending += 1
		task.spawn(function()
			savePlayer(p)
			pending -= 1
		end)
	end
	while pending > 0 do
		task.wait()
	end
end)
