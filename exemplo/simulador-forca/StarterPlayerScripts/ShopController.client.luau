-- Janela da loja: lista upgrades e ferramentas e manda pedidos ao servidor.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local Config = require(ReplicatedStorage.Shared.Config)
local ShopRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Shop")

local player = Players.LocalPlayer
local hud = player:WaitForChild("PlayerGui"):WaitForChild("HUD")
local shopButton = hud:WaitForChild("ShopButton")
local frame = hud:WaitForChild("ShopFrame")
local list = frame.List
local status = frame.Status
local upgradesTab = frame.Tabs.UpgradesTab
local toolsTab = frame.Tabs.ToolsTab
local coins = player:WaitForChild("Coins")

-- A ferramenta fica sempre na mão: esconde a barra de itens padrão
pcall(function()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end)

local TAB_ON = Color3.fromRGB(255, 190, 40)
local TAB_OFF = Color3.fromRGB(60, 60, 75)
local BUY = Color3.fromRGB(70, 200, 110)
local LOCKED = Color3.fromRGB(90, 90, 100)
local EQUIPPED = Color3.fromRGB(80, 140, 255)

local currentTab = "Upgrades"
local busy = false

local function ownedSet(): { [string]: boolean }
	local set = {}
	for id in string.gmatch(player:GetAttribute("OwnedTools") or "", "[^,]+") do
		set[id] = true
	end
	return set
end

local function makeRow(name: string, order: number, titleText: string, subText: string, buttonText: string, buttonColor: Color3, onClick)
	local row = Instance.new("Frame")
	row.Name = name
	row.LayoutOrder = order
	row.Size = UDim2.new(1, -8, 0, 70)
	row.BackgroundColor3 = Color3.fromRGB(40, 40, 55)
	Instance.new("UICorner", row).CornerRadius = UDim.new(0, 12)

	local t = Instance.new("TextLabel")
	t.BackgroundTransparency = 1
	t.Position = UDim2.fromOffset(12, 6)
	t.Size = UDim2.new(1, -170, 0, 32)
	t.Font = Enum.Font.GothamBlack
	t.TextScaled = true
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.TextColor3 = Color3.new(1, 1, 1)
	t.Text = titleText
	t.Parent = row

	local s = Instance.new("TextLabel")
	s.BackgroundTransparency = 1
	s.Position = UDim2.fromOffset(12, 40)
	s.Size = UDim2.new(1, -170, 0, 22)
	s.Font = Enum.Font.GothamBold
	s.TextScaled = true
	s.TextXAlignment = Enum.TextXAlignment.Left
	s.TextColor3 = Color3.fromRGB(200, 200, 210)
	s.Text = subText
	s.Parent = row

	local b = Instance.new("TextButton")
	b.Name = "Action"
	b.AnchorPoint = Vector2.new(1, 0.5)
	b.Position = UDim2.new(1, -10, 0.5, 0)
	b.Size = UDim2.fromOffset(145, 50)
	b.BackgroundColor3 = buttonColor
	b.Font = Enum.Font.GothamBlack
	b.TextScaled = true
	b.TextColor3 = Color3.new(1, 1, 1)
	b.Text = buttonText
	b.AutoButtonColor = onClick ~= nil
	Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
	local p = Instance.new("UIPadding", b)
	p.PaddingTop = UDim.new(0, 8)
	p.PaddingBottom = UDim.new(0, 8)
	p.PaddingLeft = UDim.new(0, 6)
	p.PaddingRight = UDim.new(0, 6)
	b.Parent = row
	if onClick then
		b.Activated:Connect(onClick)
	end

	row.Parent = list
end

local render -- declarado antes para ser usado em request

local function request(action: string, id: string)
	if busy then
		return
	end
	busy = true
	local ok, success, message = pcall(function()
		return ShopRemote:InvokeServer(action, id)
	end)
	busy = false
	if not ok then
		status.TextColor3 = Color3.fromRGB(255, 110, 110)
		status.Text = "Erro de conexão, tente de novo"
	else
		status.TextColor3 = success and Color3.fromRGB(140, 255, 160) or Color3.fromRGB(255, 110, 110)
		status.Text = (success and "✅ " or "❌ ") .. tostring(message)
	end
	render()
end

local function renderUpgrades()
	for i, u in Config.UPGRADES do
		local level = player:GetAttribute("Upgrade_" .. u.Id) or 0
		local title = u.Icon .. " " .. u.Name .. "  (" .. level .. "/" .. u.MaxLevel .. ")"
		if level >= u.MaxLevel then
			makeRow(u.Id, i, title, u.Description, "MÁX", LOCKED, nil)
		else
			local cost = Config.getUpgradeCost(u, level)
			local color = coins.Value >= cost and BUY or LOCKED
			makeRow(u.Id, i, title, u.Description, "💰 " .. cost, color, function()
				request("BuyUpgrade", u.Id)
			end)
		end
	end
end

local function renderTools()
	local owned = ownedSet()
	local equipped = player:GetAttribute("EquippedTool") or ""
	for i, t in Config.TOOLS do
		local title = t.Icon .. " " .. t.Name
		local sub = "x" .. t.Multiplier .. " força por treino"
		if equipped == t.Id then
			makeRow(t.Id, i, title, sub, "EQUIPADO", EQUIPPED, function()
				request("EquipTool", "")
			end)
		elseif owned[t.Id] then
			makeRow(t.Id, i, title, sub, "EQUIPAR", BUY, function()
				request("EquipTool", t.Id)
			end)
		else
			local color = coins.Value >= t.Cost and BUY or LOCKED
			makeRow(t.Id, i, title, sub, "💰 " .. t.Cost, color, function()
				request("BuyTool", t.Id)
			end)
		end
	end
end

render = function()
	if not frame.Visible then
		return
	end
	for _, child in list:GetChildren() do
		if child:IsA("Frame") then
			child:Destroy()
		end
	end
	upgradesTab.BackgroundColor3 = currentTab == "Upgrades" and TAB_ON or TAB_OFF
	toolsTab.BackgroundColor3 = currentTab == "Tools" and TAB_ON or TAB_OFF
	frame.Title.Text = "🛒 Loja   💰 " .. coins.Value
	if currentTab == "Upgrades" then
		renderUpgrades()
	else
		renderTools()
	end
end

shopButton.Activated:Connect(function()
	frame.Visible = not frame.Visible
	status.Text = ""
	render()
end)
frame.Close.Activated:Connect(function()
	frame.Visible = false
end)
upgradesTab.Activated:Connect(function()
	currentTab = "Upgrades"
	render()
end)
toolsTab.Activated:Connect(function()
	currentTab = "Tools"
	render()
end)

coins.Changed:Connect(render)
for _, key in Config.ATTRIBUTE_KEYS do
	player:GetAttributeChangedSignal(key):Connect(render)
end
