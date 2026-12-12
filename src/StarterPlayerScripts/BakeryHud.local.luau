-- BakeryHud: small screen for the player. It only reads server state.
local Players = game:GetService('Players')
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local RunService = game:GetService('RunService')
local UserInputService = game:GetService('UserInputService')

local player = Players.LocalPlayer
local playerGui = player:WaitForChild('PlayerGui')

local FONT = Enum.Font.FredokaOne
local DARK = Color3.fromRGB(35, 30, 26)
local GOLD = Color3.fromRGB(255, 226, 150)
local CREAM = Color3.fromRGB(250, 240, 225)
local GREY = Color3.fromRGB(200, 200, 200)
local RED = Color3.fromRGB(255, 120, 120)
local GREEN = Color3.fromRGB(150, 255, 160)
local YELLOW = Color3.fromRGB(250, 210, 90)

local function ui(class, props)
  local inst = Instance.new(class)
  local parent = props.Parent
  props.Parent = nil
  for k, v in pairs(props) do inst[k] = v end
  inst.Parent = parent
  return inst
end

local gui = ui('ScreenGui', {
  Name = 'BakeryHud',
  ResetOnSpawn = false,
  Enabled = (player:GetAttribute('InMainMenu') ~= true),
  Parent = playerGui,
})
player:GetAttributeChangedSignal('InMainMenu'):Connect(function()
  gui.Enabled = (player:GetAttribute('InMainMenu') ~= true)
end)

local function panel(pos, size, anchor)
  local f = ui('Frame', {
    Position = pos, Size = size, AnchorPoint = anchor or Vector2.new(0, 0),
    BackgroundColor3 = DARK, BackgroundTransparency = 0.15, BorderSizePixel = 0, Parent = gui,
  })
  ui('UICorner', { CornerRadius = UDim.new(0, 10), Parent = f })
  return f
end

local moneyPanel = panel(UDim2.new(0, 16, 0, 56), UDim2.new(0, 190, 0, 84))
ui('TextLabel', {
  Text = 'KEDAI KEK', Font = FONT, TextScaled = true, BackgroundTransparency = 1,
  TextColor3 = CREAM, Size = UDim2.new(1, -20, 0, 20), Position = UDim2.new(0, 10, 0, 6),
  TextXAlignment = Enum.TextXAlignment.Left, Parent = moneyPanel,
})
local cashLabel = ui('TextLabel', {
  Text = 'RM0', Font = FONT, TextScaled = true, BackgroundTransparency = 1,
  TextColor3 = GOLD, Size = UDim2.new(1, -20, 0, 32), Position = UDim2.new(0, 10, 0, 26),
  TextXAlignment = Enum.TextXAlignment.Left, Parent = moneyPanel,
})
local servedLabel = ui('TextLabel', {
  Text = 'Served 0', Font = FONT, TextScaled = true, BackgroundTransparency = 1,
  TextColor3 = GREY, Size = UDim2.new(1, -20, 0, 18), Position = UDim2.new(0, 10, 0, 60),
  TextXAlignment = Enum.TextXAlignment.Left, Parent = moneyPanel,
})

local orderPanel = panel(UDim2.new(1, -16, 0, 56), UDim2.new(0, 210, 0, 74), Vector2.new(1, 0))
ui('TextLabel', {
  Text = 'NEXT ORDER', Font = FONT, TextScaled = true, BackgroundTransparency = 1,
  TextColor3 = GREY, Size = UDim2.new(1, -20, 0, 16), Position = UDim2.new(0, 10, 0, 6),
  TextXAlignment = Enum.TextXAlignment.Left, Parent = orderPanel,
})
local orderLabel = ui('TextLabel', {
  Text = 'No customer yet', Font = FONT, TextScaled = true, BackgroundTransparency = 1,
  TextColor3 = CREAM, Size = UDim2.new(1, -20, 0, 26), Position = UDim2.new(0, 10, 0, 22),
  TextXAlignment = Enum.TextXAlignment.Left, Parent = orderPanel,
})
local barBack = ui('Frame', {
  Size = UDim2.new(1, -20, 0, 10), Position = UDim2.new(0, 10, 0, 54),
  BackgroundColor3 = Color3.fromRGB(70, 64, 58), BorderSizePixel = 0, Parent = orderPanel,
})
ui('UICorner', { CornerRadius = UDim.new(0, 4), Parent = barBack })
local barFill = ui('Frame', {
  Size = UDim2.fromScale(0, 1), BackgroundColor3 = GREEN, BorderSizePixel = 0, Parent = barBack,
})
ui('UICorner', { CornerRadius = UDim.new(0, 4), Parent = barFill })

local levelPanel = panel(UDim2.new(0, 16, 0, 150), UDim2.new(0, 190, 0, 62))
local levelLabel = ui('TextLabel', {
  Text = 'Level 1-1', Font = FONT, TextScaled = true, BackgroundTransparency = 1,
  TextColor3 = GOLD, Size = UDim2.new(1, -20, 0, 24), Position = UDim2.new(0, 10, 0, 6),
  TextXAlignment = Enum.TextXAlignment.Left, Parent = levelPanel,
})
local goalLabel = ui('TextLabel', {
  Text = '0 / 5 cakes', Font = FONT, TextScaled = true, BackgroundTransparency = 1,
  TextColor3 = CREAM, Size = UDim2.new(1, -20, 0, 22), Position = UDim2.new(0, 10, 0, 32),
  TextXAlignment = Enum.TextXAlignment.Left, Parent = levelPanel,
})

-- Result banner: shown when the server ends a level.
local resultPanel = ui('Frame', {
  Name = 'ResultPanel',
  AnchorPoint = Vector2.new(0.5, 0.5),
  Position = UDim2.fromScale(0.5, 0.42),
  Size = UDim2.fromOffset(420, 200),
  BackgroundColor3 = DARK,
  BackgroundTransparency = 0.05,
  BorderSizePixel = 0,
  Visible = false,
  ZIndex = 10,
  Parent = gui,
})
ui('UICorner', { CornerRadius = UDim.new(0, 16), Parent = resultPanel })
ui('UIStroke', { Color = GOLD, Thickness = 2.5, Parent = resultPanel })
local resultTitle = ui('TextLabel', {
  Name = 'Title', Text = '', Font = FONT, TextScaled = true, BackgroundTransparency = 1,
  TextColor3 = GOLD, Size = UDim2.new(1, -32, 0, 44), Position = UDim2.new(0, 16, 0, 20),
  Parent = resultPanel,
})
local resultStars = ui('TextLabel', {
  Name = 'Stars', Text = '', Font = FONT, TextScaled = true, BackgroundTransparency = 1,
  TextColor3 = GOLD, Size = UDim2.new(1, -32, 0, 34), Position = UDim2.new(0, 16, 0, 70),
  Parent = resultPanel,
})
local resultBtn = ui('TextButton', {
  Name = 'Action', Text = 'NEXT LEVEL', Font = FONT, TextScaled = true,
  BackgroundColor3 = GREEN, TextColor3 = DARK,
  Size = UDim2.new(1, -64, 0, 46), Position = UDim2.new(0.5, 0, 0, 124),
  AnchorPoint = Vector2.new(0.5, 0), Parent = resultPanel,
})
ui('UICorner', { CornerRadius = UDim.new(0, 10), Parent = resultBtn })
ui('UIStroke', { Color = GOLD, Thickness = 2, Parent = resultBtn })
resultBtn.Activated:Connect(function()
  local remotes = ReplicatedStorage:FindFirstChild('BakeryRemotes')
  local start = remotes and remotes:FindFirstChild('StartRound')
  if start then start:FireServer() end
  resultPanel.Visible = false
end)

-- First person locks the mouse to the screen centre, so the cursor cannot
-- reach the button. Show the cursor while the result card is up.
local resultUnlocked = false
local function setResultUnlocked(on)
  if resultUnlocked == on then return end
  resultUnlocked = on
  if on then
    player.CameraMode = Enum.CameraMode.Classic
    UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    UserInputService.MouseIconEnabled = true
  elseif player:GetAttribute('Setting_Camera') ~= 'Third Person' then
    player.CameraMode = Enum.CameraMode.LockFirstPerson
  else
    player.CameraMode = Enum.CameraMode.Classic
    UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    UserInputService.MouseIconEnabled = true
  end
end

local hint = ui('TextLabel', {
  Text = '', Font = FONT, TextScaled = true, TextWrapped = true,
  Position = UDim2.new(0.5, 0, 1, -160), Size = UDim2.new(0, 400, 0, 46), AnchorPoint = Vector2.new(0.5, 0),
  BackgroundColor3 = DARK, BackgroundTransparency = 0.25, TextColor3 = CREAM, Parent = gui,
})
ui('UICorner', { CornerRadius = UDim.new(0, 10), Parent = hint })

local menuBtn = ui('TextButton', {
  Name = 'MenuButton',
  Text = UserInputService.TouchEnabled and 'MENU' or 'MENU [M]',
  Font = FONT,
  TextScaled = true,
  Position = UDim2.new(1, -16, 0, 138),
  Size = UDim2.new(0, 114, 0, 32),
  AnchorPoint = Vector2.new(1, 0),
  BackgroundColor3 = DARK,
  BackgroundTransparency = 0.15,
  TextColor3 = GOLD,
  Parent = gui,
})
ui('UICorner', { CornerRadius = UDim.new(0, 8), Parent = menuBtn })
ui('UIStroke', { Color = GOLD, Thickness = 1.5, Parent = menuBtn })
menuBtn.Activated:Connect(function()
  player:SetAttribute('InMainMenu', true)
end)

local crosshair = ui('Frame', {
  Name = 'Crosshair',
  AnchorPoint = Vector2.new(0.5, 0.5),
  Position = UDim2.fromScale(0.5, 0.5),
  Size = UDim2.fromOffset(6, 6),
  BackgroundColor3 = CREAM,
  BorderSizePixel = 0,
  Parent = gui,
})
ui('UICorner', { CornerRadius = UDim.new(1, 0), Parent = crosshair })
ui('UIStroke', { Color = DARK, Thickness = 1.5, Parent = crosshair })

local function syncCrosshair()
  crosshair.Visible = (player:GetAttribute('InMainMenu') ~= true)
    and (player:GetAttribute('Setting_Camera') ~= 'Third Person')
end
syncCrosshair()
player:GetAttributeChangedSignal('InMainMenu'):Connect(syncCrosshair)
player:GetAttributeChangedSignal('Setting_Camera'):Connect(syncCrosshair)

UserInputService.InputBegan:Connect(function(input, gameProcessed)
  if gameProcessed then return end
  if input.KeyCode == Enum.KeyCode.M and player:GetAttribute('InMainMenu') ~= true then
    player:SetAttribute('InMainMenu', true)
  end
end)

local function frontCustomer()
  local folder = workspace:FindFirstChild('Customers')
  if not folder then return nil end
  local best, bestZ = nil, nil
  for _, m in ipairs(folder:GetChildren()) do
    if m:GetAttribute('Arrived') and m:GetAttribute('State') == 'Waiting' then
      local root = m:FindFirstChild('HumanoidRootPart')
      if root then
        local z = root.Position.Z
        if bestZ == nil or z < bestZ then
          best, bestZ = m, z
        end
      end
    end
  end
  return best
end

local function findCake(container)
  if not container then return nil end
  for _, c in ipairs(container:GetChildren()) do
    if c:IsA('Tool') and (c:GetAttribute('IsCake') == true or c:GetAttribute('Stage') ~= nil) then
      return c
    end
  end
  return nil
end

local function heldTool()
  return findCake(player.Character) or findCake(player:FindFirstChildOfClass('Backpack'))
end

local function hintText()
  local tool = heldTool()
  if not tool then return 'Grab batter at the Batter Counter', CREAM end
  local stage = tool:GetAttribute('Stage')
  if stage == 'Raw' then return 'Bake the batter at the Oven', CREAM end
  if stage == 'Burned' then return 'Burned! Throw it in the Trash Bin', RED end
  local frosting = tool:GetAttribute('Frosting')
  if frosting and frosting ~= 'None' then return 'Serve the cake at the front window', GREEN end
  return 'Add frosting at the Frosting Counter', CREAM
end

local function isInsideBakery()
  local ch = player.Character
  local root = ch and ch:FindFirstChild('HumanoidRootPart')
  local map = workspace:FindFirstChild('BakeryMap')
  local floor = map and map:FindFirstChild('Floor')
  if not root or not floor then return false end
  local p = root.Position
  return math.abs(p.X - floor.Position.X) <= floor.Size.X / 2 - 0.5
    and math.abs(p.Z - floor.Position.Z) <= floor.Size.Z / 2 - 0.5
end

local function updateInteriorLabels(inside)
  local map = workspace:FindFirstChild('BakeryMap')
  if not map then return end
  local stations = map:FindFirstChild('Stations')
  if stations then
    for _, m in ipairs(stations:GetChildren()) do
      local body = m:FindFirstChild('Body') or (m:IsA('Model') and m.PrimaryPart)
      if body then
        local sl = body:FindFirstChild('StationLabel')
        if sl and sl:IsA('BillboardGui') then
          sl.Enabled = inside
        end
        local bt = body:FindFirstChild('BakeTimer')
        local tl = bt and bt:FindFirstChildOfClass('TextLabel')
        if tl then
          tl.Visible = inside
        end
      end
    end
  end
  local pads = map:FindFirstChild('UpgradePads')
  if pads then
    for _, d in ipairs(pads:GetDescendants()) do
      if d:IsA('BillboardGui') then
        d.Enabled = inside
      end
    end
  end
end

updateInteriorLabels(false)

local acc = 0
RunService.Heartbeat:Connect(function(dt)
  acc += dt
  if acc < 0.2 then return end
  acc = 0
  local stats = player:FindFirstChild('leaderstats')
  local rm = stats and stats:FindFirstChild('RM')
  cashLabel.Text = 'RM' .. (rm and math.floor(rm.Value) or 0)
  servedLabel.Text = 'Served ' .. (player:GetAttribute('Served') or 0)
  local map = workspace:FindFirstChild('BakeryMap')
  if map then
    levelLabel.Text = 'Level ' .. (map:GetAttribute('LevelPlayed') or '1-1')
    goalLabel.Text = (map:GetAttribute('LevelServed') or 0) .. ' / ' .. (map:GetAttribute('LevelGoal') or 5) .. ' cakes'
    local res = map:GetAttribute('LevelResult')
    if res == 'Win' or res == 'Lose' then
      resultPanel.Visible = true
      setResultUnlocked(true)
      resultTitle.Text = map:GetAttribute('LevelResultText') or ''
      resultTitle.TextColor3 = (res == 'Win') and GREEN or RED
      local stars = map:GetAttribute('LevelStars') or 0
      resultStars.Text = string.rep('★', stars) .. string.rep('☆', math.max(0, 3 - stars))
      if res == 'Win' then
        resultBtn.Text = map:GetAttribute('LevelHasNext') and 'NEXT LEVEL' or 'PLAY AGAIN'
        resultBtn.BackgroundColor3 = GREEN
      else
        resultBtn.Text = 'TRY AGAIN'
        resultBtn.BackgroundColor3 = RED
      end
    else
      resultPanel.Visible = false
      setResultUnlocked(false)
    end
  end
  local m = frontCustomer()
  if m then
    local flavor = m:GetAttribute('Frosting') or 'Strawberry'
    orderLabel.Text = flavor .. ' Cake'
    orderLabel.TextColor3 = (flavor == 'Strawberry') and Color3.fromRGB(255, 150, 190)
      or (flavor == 'Chocolate') and Color3.fromRGB(196, 140, 96) or CREAM
    local pat = math.clamp(m:GetAttribute('Patience') or 1, 0, 1)
    barFill.Size = UDim2.fromScale(pat, 1)
    barFill.BackgroundColor3 = (pat > 0.5) and GREEN or (pat > 0.25) and YELLOW or RED
  else
    orderLabel.Text = 'No customer yet'
    orderLabel.TextColor3 = GREY
    barFill.Size = UDim2.fromScale(0, 1)
  end
  hint.Text, hint.TextColor3 = hintText()
  local labelMode = player:GetAttribute('Setting_Labels') or 'Inside'
  if labelMode == 'Always' then
    updateInteriorLabels(true)
  elseif labelMode == 'Hidden' then
    updateInteriorLabels(false)
  else
    updateInteriorLabels(isInsideBakery())
  end
end)
