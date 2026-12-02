-- Liga o input de treino ao servidor e mantém a HUD atualizada.
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Config = require(ReplicatedStorage.Shared.Config)
local TrainRemote = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("Train")
local gameplayContext = ReplicatedStorage:WaitForChild("Inputs"):WaitForChild("GameplayContext")
local trainAction = gameplayContext:WaitForChild("Train")
local rebirthAction = gameplayContext:WaitForChild("Rebirth")
local RebirthRemote = ReplicatedStorage.Remotes:WaitForChild("Rebirth")

local player = Players.LocalPlayer
local hud = player:WaitForChild("PlayerGui"):WaitForChild("HUD")
local strengthLabel = hud.StatsPanel.StrengthLabel
local multiplierLabel = hud.StatsPanel.MultiplierLabel
local zoneLabel = hud.StatsPanel.ZoneLabel
local trainButton = hud.TrainButton
local rebirthButton = hud.RebirthButton
local coinsLabel = hud.CoinsPanel.CoinsLabel
local toast = hud.Toast
local BossResult = ReplicatedStorage.Remotes:WaitForChild("BossResult")

-- Formata números grandes: 1500 -> 1.5K
local SUFFIXES = { "", "K", "M", "B", "T", "Qa", "Qi" }
local function formatNumber(n: number): string
	local i = 1
	while math.abs(n) >= 1000 and i < #SUFFIXES do
		n /= 1000
		i += 1
	end
	if i == 1 then
		if n % 1 ~= 0 then
			return string.format("%.1f", n)
		end
		return tostring(math.floor(n))
	end
	return string.format("%.1f%s", n, SUFFIXES[i])
end

local function bounce()
	local base = UDim2.fromOffset(220, 70)
	trainButton.Size = UDim2.fromOffset(200, 64)
	TweenService:Create(trainButton, TweenInfo.new(0.12, Enum.EasingStyle.Back), { Size = base }):Play()
end

trainAction.Pressed:Connect(function()
	TrainRemote:FireServer()
	bounce()
end)

local leaderstats = player:WaitForChild("leaderstats")
local strength = leaderstats:WaitForChild("Strength")
local rebirths = leaderstats:WaitForChild("Rebirths")

local REBIRTH_READY = Color3.fromRGB(70, 200, 110)
local REBIRTH_LOCKED = Color3.fromRGB(90, 90, 100)

rebirthAction.Pressed:Connect(function()
	if strength.Value >= Config.getRebirthCost(rebirths.Value) then
		RebirthRemote:FireServer()
	end
end)

local ZONE_OK = Color3.fromRGB(140, 255, 160)
local ZONE_LOCKED = Color3.fromRGB(255, 110, 110)
local ZONE_NONE = Color3.fromRGB(180, 200, 220)

local function refresh()
	strengthLabel.Text = "💪 " .. formatNumber(strength.Value)

	local mult = Config.getTrainMultiplier(rebirths.Value, player:GetAttribute("Upgrade_Gloves") or 0, player:GetAttribute("EquippedTool"))
	local zone = Config.getZone(player:GetAttribute("ZoneId"))
	if zone and strength.Value >= zone.Required then
		mult *= zone.Multiplier
		zoneLabel.Text = "📍 " .. zone.Name .. " (x" .. zone.Multiplier .. ")"
		zoneLabel.TextColor3 = ZONE_OK
	elseif zone then
		zoneLabel.Text = "🔒 " .. zone.Name .. ": precisa de " .. formatNumber(zone.Required) .. " de força"
		zoneLabel.TextColor3 = ZONE_LOCKED
	else
		zoneLabel.Text = "Vá até uma zona para treinar mais rápido"
		zoneLabel.TextColor3 = ZONE_NONE
	end
	multiplierLabel.Text = string.format("+%s por treino", formatNumber(Config.BASE_STRENGTH_PER_CLICK * mult))

	local cost = Config.getRebirthCost(rebirths.Value)
	local nextBonus = Config.getMultiplier(rebirths.Value + 1)
	if strength.Value >= cost then
		rebirthButton.Text = string.format("REBIRTH (R)\nx%.1f", nextBonus)
		rebirthButton.BackgroundColor3 = REBIRTH_READY
	else
		rebirthButton.Text = "REBIRTH\n💪 " .. formatNumber(cost)
		rebirthButton.BackgroundColor3 = REBIRTH_LOCKED
	end
end

strength.Changed:Connect(refresh)
rebirths.Changed:Connect(refresh)
player:GetAttributeChangedSignal("ZoneId"):Connect(refresh)
player:GetAttributeChangedSignal("Upgrade_Gloves"):Connect(refresh)
player:GetAttributeChangedSignal("EquippedTool"):Connect(refresh)
refresh()

-- Moedas
local coins = player:WaitForChild("Coins")
local function refreshCoins()
	coinsLabel.Text = "💰 " .. formatNumber(coins.Value)
end
coins.Changed:Connect(refreshCoins)
refreshCoins()

-- Aviso temporário no centro da tela
local toastToken = 0
local function showToast(text: string, color: Color3)
	toastToken += 1
	local my = toastToken
	toast.Text = text
	toast.TextColor3 = color
	toast.Visible = true
	task.delay(2.5, function()
		if toastToken == my then
			toast.Visible = false
		end
	end)
end

BossResult.OnClientEvent:Connect(function(info)
	if info.Result == "Win" then
		showToast("🏆 Você venceu o " .. info.Boss .. "! +💰 " .. info.Reward, Color3.fromRGB(140, 255, 160))
	elseif info.Result == "Lose" then
		showToast("💫 " .. info.Boss .. " é forte demais! Precisa de 💪 " .. formatNumber(info.Required), Color3.fromRGB(255, 120, 120))
	elseif info.Result == "Cooldown" then
		showToast("⏳ " .. info.Boss .. " está se recuperando: " .. info.Seconds .. "s", Color3.fromRGB(255, 220, 120))
	end
end)
