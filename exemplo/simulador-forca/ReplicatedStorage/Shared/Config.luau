-- Todos os números de balanceamento do jogo ficam aqui.
local Config = {}

-- DataStore
Config.DATASTORE_NAME = "PlayerData_v1"
Config.AUTOSAVE_INTERVAL = 120 -- segundos

-- Dados iniciais de um jogador novo
Config.DEFAULT_DATA = {
	Strength = 0,
	Rebirths = 0,
	Coins = 0,
	-- Loja (ficam como atributos no Player; sobrevivem ao rebirth)
	Upgrade_Gloves = 0,
	Upgrade_Wallet = 0,
	OwnedTools = "", -- ids separados por vírgula
	EquippedTool = "",
}

-- Chaves salvas como atributo do Player (as outras vão em leaderstats/Coins)
Config.ATTRIBUTE_KEYS = { "Upgrade_Gloves", "Upgrade_Wallet", "OwnedTools", "EquippedTool" }

-- Treino
Config.BASE_STRENGTH_PER_CLICK = 1
Config.TRAIN_COOLDOWN = 0.25 -- segundos entre cliques aceitos pelo servidor

-- Zonas de treino: ficar em cima da zona multiplica o ganho.
-- Precisa ter a força mínima para usar. Fora de zona = x1.
Config.ZONES = {
	{ Id = "Dumbbells", Name = "Halteres", Required = 50, Multiplier = 2, Position = Vector3.new(40, 10, 0), Color = Color3.fromRGB(80, 160, 255) },
	{ Id = "PunchBag", Name = "Saco de Pancada", Required = 500, Multiplier = 5, Position = Vector3.new(80, 10, 0), Color = Color3.fromRGB(255, 150, 60) },
	{ Id = "Boulders", Name = "Pedras Gigantes", Required = 5000, Multiplier = 15, Position = Vector3.new(120, 10, 0), Color = Color3.fromRGB(170, 90, 255) },
}
Config.ZONE_SIZE = Vector3.new(24, 1, 24)
Config.ZONE_HEIGHT = 15 -- altura acima do piso que ainda conta como "dentro"

function Config.getZone(id: string?)
	for _, z in Config.ZONES do
		if z.Id == id then
			return z
		end
	end
	return nil
end

-- Chefes: chegue perto e aperte o prompt. Vence se tiver a força mínima.
Config.BOSSES = {
	{ Id = "Bully", Name = "Valentão", Required = 200, Reward = 10, Scale = 1.5, Position = Vector3.new(0, 10, 60), Color = Color3.fromRGB(200, 60, 60) },
	{ Id = "Giant", Name = "Gigante", Required = 3000, Reward = 100, Scale = 3, Position = Vector3.new(60, 10, 60), Color = Color3.fromRGB(120, 60, 200) },
}
Config.BOSS_COOLDOWN = 20 -- segundos até poder lutar de novo com o mesmo chefe

function Config.getBoss(id: string?)
	for _, b in Config.BOSSES do
		if b.Id == id then
			return b
		end
	end
	return nil
end

-- Loja: upgrades permanentes em níveis
Config.UPGRADES = {
	{ Id = "Gloves", Name = "Luvas de Treino", Description = "+25% de força por treino", BonusPerLevel = 0.25, BaseCost = 25, CostGrowth = 1.8, MaxLevel = 10, Icon = "🥊" },
	{ Id = "Wallet", Name = "Carteira", Description = "+20% de moedas dos chefes", BonusPerLevel = 0.2, BaseCost = 40, CostGrowth = 1.9, MaxLevel = 10, Icon = "👛" },
}

function Config.getUpgrade(id: string?)
	for _, u in Config.UPGRADES do
		if u.Id == id then
			return u
		end
	end
	return nil
end

function Config.getUpgradeCost(upgrade, level: number): number
	return math.floor(upgrade.BaseCost * upgrade.CostGrowth ^ level)
end

-- Loja: ferramentas equipáveis (compra uma vez, equipa uma por vez)
Config.TOOLS = {
	{ Id = "LightDumbbell", Name = "Halter Leve", Multiplier = 1.5, Cost = 50, Icon = "🏋️" },
	{ Id = "HeavyDumbbell", Name = "Halter Pesado", Multiplier = 3, Cost = 300, Icon = "💪" },
	{ Id = "TitanHammer", Name = "Martelo do Titã", Multiplier = 6, Cost = 2000, Icon = "🔨" },
}

function Config.getTool(id: string?)
	for _, t in Config.TOOLS do
		if t.Id == id then
			return t
		end
	end
	return nil
end

-- Multiplicador total de força por treino (sem a zona)
function Config.getTrainMultiplier(rebirths: number, glovesLevel: number, equippedToolId: string?): number
	local mult = Config.getMultiplier(rebirths)
	local gloves = Config.getUpgrade("Gloves")
	mult *= 1 + (glovesLevel or 0) * gloves.BonusPerLevel
	local tool = Config.getTool(equippedToolId)
	if tool then
		mult *= tool.Multiplier
	end
	return mult
end

function Config.getBossReward(baseReward: number, walletLevel: number): number
	local wallet = Config.getUpgrade("Wallet")
	return math.floor(baseReward * (1 + (walletLevel or 0) * wallet.BonusPerLevel))
end

-- Rebirth
Config.REBIRTH_BASE_COST = 1000 -- força necessária para o 1º rebirth
Config.REBIRTH_COST_GROWTH = 2.5 -- cada rebirth custa X vezes mais
Config.REBIRTH_MULTIPLIER_BONUS = 0.5 -- +50% de ganho por rebirth

function Config.getMultiplier(rebirths: number): number
	return 1 + rebirths * Config.REBIRTH_MULTIPLIER_BONUS
end

function Config.getRebirthCost(rebirths: number): number
	return math.floor(Config.REBIRTH_BASE_COST * Config.REBIRTH_COST_GROWTH ^ rebirths)
end

return Config
