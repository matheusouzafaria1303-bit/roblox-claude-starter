-- Loja de moedas: upgrades permanentes e ferramentas equipáveis.
-- O cliente chama Remotes.Shop:InvokeServer(acao, id); o servidor valida tudo.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerStorage = game:GetService("ServerStorage")

local Config = require(ReplicatedStorage.Shared.Config)
local ShopRemote = ReplicatedStorage.Remotes.Shop
local toolTemplates = ServerStorage:WaitForChild("ShopTools")

local REQUEST_COOLDOWN = 0.3
local lastRequest: { [Player]: number } = {}

local function ownedList(player: Player): { string }
	local raw = player:GetAttribute("OwnedTools") or ""
	local list = {}
	for id in string.gmatch(raw, "[^,]+") do
		table.insert(list, id)
	end
	return list
end

local function owns(player: Player, toolId: string): boolean
	return table.find(ownedList(player), toolId) ~= nil
end

-- Coloca a ferramenta equipada na mão do personagem (remove a anterior)
local function giveEquippedTool(player: Player)
	local character = player.Character
	local backpack = player:FindFirstChildOfClass("Backpack")
	if not character or not backpack then
		return
	end
	for _, container in { character, backpack } do
		for _, item in container:GetChildren() do
			if item:IsA("Tool") and item:GetAttribute("ShopTool") then
				item:Destroy()
			end
		end
	end

	local id = player:GetAttribute("EquippedTool")
	local template = id and id ~= "" and toolTemplates:FindFirstChild(id)
	if not template then
		return
	end
	local tool = template:Clone()
	tool:SetAttribute("ShopTool", true)
	tool.Parent = backpack
	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid:EquipTool(tool)
	end
end

local function buyUpgrade(player: Player, coins: IntValue, id: string)
	local upgrade = Config.getUpgrade(id)
	if not upgrade then
		return false, "Upgrade inválido"
	end
	local key = "Upgrade_" .. upgrade.Id
	local level = player:GetAttribute(key) or 0
	if level >= upgrade.MaxLevel then
		return false, "Nível máximo"
	end
	local cost = Config.getUpgradeCost(upgrade, level)
	if coins.Value < cost then
		return false, "Moedas insuficientes"
	end
	coins.Value -= cost
	player:SetAttribute(key, level + 1)
	return true, upgrade.Name .. " nível " .. (level + 1)
end

local function buyTool(player: Player, coins: IntValue, id: string)
	local tool = Config.getTool(id)
	if not tool then
		return false, "Item inválido"
	end
	if owns(player, id) then
		return false, "Você já tem"
	end
	if coins.Value < tool.Cost then
		return false, "Moedas insuficientes"
	end
	coins.Value -= tool.Cost
	local list = ownedList(player)
	table.insert(list, id)
	player:SetAttribute("OwnedTools", table.concat(list, ","))
	player:SetAttribute("EquippedTool", id) -- equipa na hora
	return true, "Comprou " .. tool.Name
end

local function equipTool(player: Player, id: string)
	if id == "" then
		player:SetAttribute("EquippedTool", "")
		return true, "Desequipado"
	end
	local tool = Config.getTool(id)
	if not tool or not owns(player, id) then
		return false, "Você não tem esse item"
	end
	player:SetAttribute("EquippedTool", id)
	return true, "Equipou " .. tool.Name
end

ShopRemote.OnServerInvoke = function(player: Player, action: any, id: any)
	if type(action) ~= "string" or type(id) ~= "string" then
		return false, "Pedido inválido"
	end
	local now = os.clock()
	if lastRequest[player] and now - lastRequest[player] < REQUEST_COOLDOWN then
		return false, "Calma!"
	end
	lastRequest[player] = now

	local coins = player:FindFirstChild("Coins")
	if not coins then
		return false, "Dados ainda carregando"
	end

	if action == "BuyUpgrade" then
		return buyUpgrade(player, coins, id)
	elseif action == "BuyTool" then
		return buyTool(player, coins, id)
	elseif action == "EquipTool" then
		return equipTool(player, id)
	end
	return false, "Ação desconhecida"
end

local function onPlayer(player: Player)
	player.CharacterAdded:Connect(function()
		task.wait() -- deixa o Backpack ser criado
		giveEquippedTool(player)
	end)
	-- quando os dados carregam ou o jogador troca de item
	player:GetAttributeChangedSignal("EquippedTool"):Connect(function()
		giveEquippedTool(player)
	end)
end

Players.PlayerAdded:Connect(onPlayer)
for _, p in Players:GetPlayers() do
	onPlayer(p)
end

Players.PlayerRemoving:Connect(function(player)
	lastRequest[player] = nil
end)
