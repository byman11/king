-- Bang xem chi so, chi doc. Chua chay thu trong Roblox.
local Players = game:GetService("Players")
local player = Players.LocalPlayer

-- Duong dan tinh tu LocalPlayer. GIA DINH, chua xac nhan tren game cua ban.
-- nil = chua biet -> hien "?"
local CONFIG = {
	Stats = {
		{ label = "Level", path = nil }, -- vd: "Data.Level"
		{ label = "Race", path = nil },
		{ label = "Beli", path = nil },
		{ label = "Frag", path = nil },
	},
	-- Gia dinh: vat pham la Tool cung ten trong Backpack/Character.
	Tools = { "Godhuman", "Cursed Dual Katana", "Soul Guitar", "Mirror Fractal", "Valkyrie Helm" },
	PullLeverPath = nil, -- BoolValue, chua biet
}

local function read(path)
	if not path then return nil end
	local node = player
	for name in string.gmatch(path, "[^%.]+") do
		node = node:FindFirstChild(name)
		if not node then return nil end
	end
	return node:IsA("ValueBase") and node.Value or nil
end

local function hasTool(name)
	for _, box in { player:FindFirstChildOfClass("Backpack"), player.Character } do
		local item = box:FindFirstChild(name)
		if item and item:IsA("Tool") then return true end
	end
	return false
end

local gui = Instance.new("ScreenGui")
gui.Name = "StatsChecker"
gui.ResetOnSpawn = false

local frame = Instance.new("Frame")
frame.AnchorPoint = Vector2.new(0.5, 0.5)
frame.Position = UDim2.fromScale(0.5, 0.5)
frame.Size = UDim2.fromOffset(520, 300)
frame.BackgroundColor3 = Color3.fromRGB(22, 16, 18)
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)
local stroke = Instance.new("UIStroke", frame)
stroke.Color = Color3.fromRGB(230, 140, 50)
stroke.Thickness = 2

local function label(text, x, y, w, color)
	local l = Instance.new("TextLabel")
	l.BackgroundTransparency = 1
	l.Position = UDim2.fromOffset(x, y)
	l.Size = UDim2.fromOffset(w, 22)
	l.Font = Enum.Font.GothamBold
	l.TextSize = 14
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.TextColor3 = color or Color3.fromRGB(235, 235, 235)
	l.Text = text
	l.Parent = frame
	return l
end

local orange = Color3.fromRGB(240, 170, 80)
label("Stats Checker", 205, 12, 200, orange)
label("Account Stats", 40, 55, 180, orange)
label("Account Items", 320, 55, 180, orange)

local statLabels = {}
for i, s in CONFIG.Stats do
	statLabels[i] = label("", 30, 60 + i * 28, 220)
end

local itemNames = table.clone(CONFIG.Tools)
table.insert(itemNames, "Pull Lever")
local itemLabels = {}
for i, name in itemNames do
	local col, row = (i - 1) % 3, (i - 1) // 3
	itemLabels[name] = label("", 20 + col * 170, 225 + row * 30, 165)
end

local function mark(name, state)
	local l = itemLabels[name]
	l.Text = (state == nil and "? " or "● ") .. name
	l.TextColor3 = state == nil and Color3.fromRGB(150, 150, 150)
		or state and Color3.fromRGB(80, 220, 100)
		or Color3.fromRGB(230, 70, 70)
end

gui.Parent = player:WaitForChild("PlayerGui")

while gui.Parent do
	for i, s in CONFIG.Stats do
		local v = read(s.path)
		statLabels[i].Text = s.label .. ": " .. (v == nil and "?" or tostring(v))
	end
	for _, name in CONFIG.Tools do
		-- khong co trong tui do van co the dang nam trong kho -> "?"
		mark(name, hasTool(name) or nil)
	end
	mark("Pull Lever", read(CONFIG.PullLeverPath))
	task.wait(1)
end
