-- KitchenManager: BatterCounter, Oven, FrostingCounter, TrashBin (server-authoritative).
local ServerScriptService = game:GetService('ServerScriptService')
local Cake = require(ServerScriptService:WaitForChild('CakeModule'))

local map = workspace:WaitForChild('BakeryMap')
local stations = map:WaitForChild('Stations')

-- Oven tuning. BakeTime and UpgradeCost are attributes on Oven.Body so every
-- script and every player reads the same values (AGENTS.md section 2).
local BAKE_DEFAULT, BAKE_MIN = 4, 1.5
local BAKE_STEP = 1
local UPGRADE_COST_DEFAULT, UPGRADE_COST_STEP = 50, 50
local BURN_TIME, BURN_WARN_TIME = 10, 2

local function body(name)
  return stations:WaitForChild(name):WaitForChild('Body')
end

local RED = Color3.fromRGB(255, 120, 120)
local GREEN = Color3.fromRGB(140, 255, 150)

-- BatterCounter -------------------------------------------------------------
local batter = body('BatterCounter')
batter:WaitForChild('ProximityPrompt').Triggered:Connect(function(player)
  if not Cake.guard(player, batter, 'batter') then return end
  if Cake.hasCake(player) then
    Cake.notify(player, 'You already have a cake!', RED)
    return
  end
  Cake.give(player, Cake.newCake('Raw', 'None'))
  Cake.notify(player, 'Got batter!', GREEN)
end)

-- Oven ----------------------------------------------------------------------
local oven = body('Oven')
local ovenPrompt = oven:WaitForChild('ProximityPrompt')
oven:SetAttribute('IsOccupied', false)
oven:SetAttribute('Stage', 'Empty')
oven:SetAttribute('BakeStart', 0)
if oven:GetAttribute('BakeTime') == nil then oven:SetAttribute('BakeTime', BAKE_DEFAULT) end
if oven:GetAttribute('UpgradeCost') == nil then oven:SetAttribute('UpgradeCost', UPGRADE_COST_DEFAULT) end

local function newSound(name, id, volume, speed)
  local s = Instance.new('Sound')
  s.Name = name
  s.SoundId = id
  s.Volume = volume
  s.PlaybackSpeed = speed
  s.RollOffMaxDistance = 60
  s.Parent = oven
  return s
end

local ding = newSound('Ding', 'rbxasset://sounds/electronicpingshort.wav', 1, 1)
local burnWarn = newSound('BurnWarning', 'rbxasset://sounds/metal.ogg', 0.8, 1.3)
local burnSfx = newSound('Burned', 'rbxasset://sounds/impact_water.mp3', 0.9, 0.75)

local timerGui = Instance.new('BillboardGui')
timerGui.Name = 'BakeTimer'
timerGui.Adornee = oven
timerGui.Size = UDim2.fromOffset(200, 36)
timerGui.StudsOffsetWorldSpace = Vector3.new(0, 5.8, 0)
timerGui.AlwaysOnTop = true
timerGui.MaxDistance = 100
timerGui.Enabled = false
timerGui.Parent = oven
local timerLabel = Instance.new('TextLabel')
timerLabel.Size = UDim2.fromScale(1, 1)
timerLabel.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
timerLabel.BackgroundTransparency = 0.2
timerLabel.TextColor3 = Color3.new(1, 1, 1)
timerLabel.Font = Enum.Font.FredokaOne
timerLabel.TextScaled = true
timerLabel.Parent = timerGui
local corner = Instance.new('UICorner')
corner.CornerRadius = UDim.new(0, 8)
corner.Parent = timerLabel

local function ovenElapsed()
  return workspace:GetServerTimeNow() - oven:GetAttribute('BakeStart')
end

local function bakeTime()
  local t = oven:GetAttribute('BakeTime')
  if typeof(t) == 'number' then return t end
  return BAKE_DEFAULT
end

local burnWarned, burnPlayed = false, false

local function clearOven()
  oven:SetAttribute('IsOccupied', false)
  oven:SetAttribute('Stage', 'Empty')
  burnWarned, burnPlayed = false, false
end

local function startOven()
  burnWarned, burnPlayed = false, false
  oven:SetAttribute('BakeStart', workspace:GetServerTimeNow())
  oven:SetAttribute('Stage', 'Baking')
  oven:SetAttribute('IsOccupied', true)
end

task.spawn(function()
  while true do
    task.wait(0.2)
    if map:GetAttribute('Paused') == true then
      -- Menu open: keep the bake timer, the label and the stage frozen.
      -- LevelManager shifts BakeStart forward when the menu closes, so the
      -- oven continues from the same second.
    elseif oven:GetAttribute('IsOccupied') then
      local elapsed = ovenElapsed()
      local stage = oven:GetAttribute('Stage')
      local bt = bakeTime()
      if stage == 'Baking' and elapsed >= bt then
        stage = 'Baked'
        oven:SetAttribute('Stage', stage)
        ding:Play()
      end
      if stage == 'Baked' and elapsed >= BURN_TIME then
        stage = 'Burned'
        oven:SetAttribute('Stage', stage)
      end
      if stage == 'Baked' and not burnWarned and elapsed >= BURN_TIME - BURN_WARN_TIME then
        burnWarned = true
        burnWarn:Play()
      end
      if stage == 'Burned' and not burnPlayed then
        burnPlayed = true
        burnSfx:Play()
      end
      timerGui.Enabled = true
      if stage == 'Baking' then
        timerLabel.Text = 'Baking... ' .. math.max(1, math.ceil(bt - elapsed)) .. 's'
        timerLabel.TextColor3 = Color3.new(1, 1, 1)
        ovenPrompt.ActionText = 'Baking...'
      elseif stage == 'Baked' then
        timerLabel.Text = 'Baked! Burns in ' .. math.ceil(BURN_TIME - elapsed) .. 's'
        timerLabel.TextColor3 = Color3.fromRGB(255, 215, 90)
        ovenPrompt.ActionText = 'Take Cake'
      else
        timerLabel.Text = 'Burned!'
        timerLabel.TextColor3 = RED
        ovenPrompt.ActionText = 'Take Cake'
      end
    else
      timerGui.Enabled = false
      ovenPrompt.ActionText = 'Bake Cake'
    end
  end
end)

ovenPrompt.Triggered:Connect(function(player)
  if not Cake.guard(player, oven, 'oven') then return end
  if oven:GetAttribute('IsOccupied') then
    if Cake.hasCake(player) then
      Cake.notify(player, 'Hands full!', RED)
      return
    end
    local stage = oven:GetAttribute('Stage')
    if stage == 'Baking' then
      Cake.notify(player, 'Still baking...', RED)
      return
    end
    if stage ~= 'Baked' and stage ~= 'Burned' then return end
    clearOven()
    Cake.give(player, Cake.newCake(stage, 'None'))
    if stage == 'Burned' then
      Cake.notify(player, 'Oh no, it is burned!', RED)
    else
      Cake.notify(player, 'Fresh baked cake!', GREEN)
    end
  else
    local held = Cake.getHeld(player)
    if not held or held:GetAttribute('Stage') ~= 'Raw' then
      Cake.notify(player, 'Hold a Raw cake first!', RED)
      return
    end
    held:Destroy()
    startOven()
  end
end)

-- Upgrades --------------------------------------------------------------------

-- Three floor pads in the shop. Cost and level live in Attributes on each pad.

-- The server owns every value; the client only shows the sign text.

local pads = map:WaitForChild('UpgradePads')

local UPGRADE_RULES = {

  OvenSpeed = { cost = 50, step = 50, levels = 3 },

  Patience = { cost = 100, step = 75, levels = 3 },

  PayRate = { cost = 100, step = 100, levels = 3 },

}

local UPGRADE_NAMES = { OvenSpeed = 'Oven Speed', Patience = 'Patience', PayRate = 'Pay Rate' }

if map:GetAttribute('PatienceBonus') == nil then map:SetAttribute('PatienceBonus', 0) end

if map:GetAttribute('PayBonus') == nil then map:SetAttribute('PayBonus', 0) end


local function padText(pad)

  local kind = pad:GetAttribute('Upgrade')

  local rule = UPGRADE_RULES[kind]

  local name = UPGRADE_NAMES[kind] or 'Upgrade'

  if not rule then return name end

  local level = pad:GetAttribute('Level') or 0

  if level >= rule.levels then return name .. '  Lv' .. rule.levels .. '  MAX' end

  return name .. '  Lv' .. level .. '  RM' .. (pad:GetAttribute('Cost') or rule.cost)

end


local function buyUpgrade(pad, player)

  local kind = pad:GetAttribute('Upgrade')

  local rule = UPGRADE_RULES[kind]

  if not rule then return end

  if not Cake.guard(player, pad, 'upgrade') then return end

  local level = pad:GetAttribute('Level') or 0

  if level >= rule.levels then

    Cake.notify(player, 'This upgrade is already maxed!', RED)

    return

  end

  if kind == 'OvenSpeed' and bakeTime() <= BAKE_MIN then

    pad:SetAttribute('Level', rule.levels)

    pad:SetAttribute('Cost', 0)

    Cake.notify(player, 'Oven is already at max speed!', RED)

    return

  end

  local stats = player:FindFirstChild('leaderstats')

  local rm = stats and stats:FindFirstChild('RM')

  if not rm then return end

  local cost = pad:GetAttribute('Cost') or rule.cost

  if rm.Value < cost then

    Cake.notify(player, 'Need RM' .. cost .. ' for this upgrade', RED)

    return

  end

  rm.Value -= cost

  pad:SetAttribute('Level', level + 1)

  pad:SetAttribute('Cost', cost + rule.step)

  local msg

  if kind == 'OvenSpeed' then

    local newTime = math.max(BAKE_MIN, bakeTime() - BAKE_STEP)

    oven:SetAttribute('BakeTime', newTime)

    msg = 'Oven speed up! Bake time ' .. string.format('%.1f', newTime) .. 's'

  elseif kind == 'Patience' then

    map:SetAttribute('PatienceBonus', (map:GetAttribute('PatienceBonus') or 0) + 10)

    msg = 'Customers wait 10s longer!'

  else

    map:SetAttribute('PayBonus', (map:GetAttribute('PayBonus') or 0) + 5)

    msg = 'Each cake pays RM5 more!'

  end

  local label = pad:FindFirstChild('UpgradeGui') and pad.UpgradeGui:FindFirstChild('Background') and pad.UpgradeGui.Background:FindFirstChild('TextLabel')

  if label then label.Text = padText(pad) end

  Cake.notify(player, msg, GREEN)

end


for _, pad in ipairs(pads:GetChildren()) do

  local rule = UPGRADE_RULES[pad:GetAttribute('Upgrade') or '']

  if pad:IsA('BasePart') and rule then

    if pad:GetAttribute('Level') == nil then pad:SetAttribute('Level', 0) end

    if pad:GetAttribute('Cost') == nil then pad:SetAttribute('Cost', rule.cost) end

    local gui = pad:WaitForChild('UpgradeGui')

    local label = gui:WaitForChild('Background'):WaitForChild('TextLabel')

    label.Text = padText(pad)

    pad:WaitForChild('ProximityPrompt').Triggered:Connect(function(player)

      buyUpgrade(pad, player)

    end)

  end

end


-- FrostingCounter -----------------------------------------------------------
local frostBody = body('FrostingCounter')
local function bindFrosting(promptName, frosting)
  frostBody:WaitForChild(promptName).Triggered:Connect(function(player)
    if not Cake.guard(player, frostBody, 'frost') then return end
    local held = Cake.getHeld(player)
    if not held then
      Cake.notify(player, 'Hold a Baked cake!', RED)
      return
    end
    if held:GetAttribute('Stage') ~= 'Baked' then
      Cake.notify(player, 'Cake must be Baked!', RED)
      return
    end
    if held:GetAttribute('Frosting') ~= 'None' then
      Cake.notify(player, 'Already frosted!', RED)
      return
    end
    held:SetAttribute('Frosting', frosting)
    Cake.applyVisual(held)
    Cake.notify(player, frosting .. ' frosting added!', GREEN)
  end)
end
bindFrosting('StrawberryPrompt', 'Strawberry')
bindFrosting('ChocolatePrompt', 'Chocolate')

bindFrosting('VanillaPrompt', 'Vanilla')

-- TrashBin ------------------------------------------------------------------
local trash = body('TrashBin')
trash:WaitForChild('ProximityPrompt').Triggered:Connect(function(player)
  if not Cake.guard(player, trash, 'trash') then return end
  local held = Cake.getHeld(player)
  if not held then
    Cake.notify(player, 'Nothing to trash!', RED)
    return
  end
  held:Destroy()
  Cake.notify(player, 'Trashed!', Color3.fromRGB(200, 200, 200))
end)

-- HoldingTable --------------------------------------------------------------
-- Parking spot for a wrong/unwanted cake so it does not have to be trashed.
-- State lives in Slot1..Slot3 attributes on the table Body as 'Stage|Frosting'.
local holdBody = body('HoldingTable')
local SLOT_COUNT = 3
local slotFolder = Instance.new('Folder')
slotFolder.Name = 'SlotCakes'
slotFolder.Parent = holdBody.Parent
local holdLabel = holdBody:WaitForChild('StationLabel'):WaitForChild('TextLabel')

local function slotPosition(i)
  return holdBody.Position + Vector3.new(0, holdBody.Size.Y / 2 + 0.5, (i - 2) * 2.2)
end

local function renderSlot(i)
  local oldCake = slotFolder:FindFirstChild('Cake' .. i)
  if oldCake then oldCake:Destroy() end
  local data = holdBody:GetAttribute('Slot' .. i)
  if not data or data == '' then return end
  local stage, frosting = string.match(data, '^(%w+)|(%w+)$')
  local pos = slotPosition(i)
  local cake = Instance.new('Part')
  cake.Name = 'Cake' .. i
  cake.Size = Vector3.new(2, 1, 2)
  cake.Position = pos
  cake.Color = Cake.STAGE_COLORS[stage] or Cake.STAGE_COLORS.Raw
  cake.Material = Enum.Material.SmoothPlastic
  cake.Anchored = true
  cake.CanCollide = false
  local fc = Cake.FROSTING_COLORS[frosting]
  if fc then
    local top = Instance.new('Part')
    top.Name = 'Topping'
    top.Size = Vector3.new(2.1, 0.4, 2.1)
    top.Position = pos + Vector3.new(0, 0.7, 0)
    top.Color = fc
    top.Material = Enum.Material.SmoothPlastic
    top.Anchored = true
    top.CanCollide = false
    top.Parent = cake
  end
  cake.Parent = slotFolder
end

local function refreshTable()
  local count = 0
  for i = 1, SLOT_COUNT do
    local d = holdBody:GetAttribute('Slot' .. i)
    if d and d ~= '' then count += 1 end
    renderSlot(i)
  end
  holdBody:SetAttribute('IsOccupied', count >= SLOT_COUNT)
  holdLabel.Text = 'Holding\nTable (' .. count .. '/' .. SLOT_COUNT .. ')'
end

for i = 1, SLOT_COUNT do holdBody:SetAttribute('Slot' .. i, '') end
refreshTable()

holdBody:WaitForChild('PlacePrompt').Triggered:Connect(function(player)
  if not Cake.guard(player, holdBody, 'holdplace') then return end
  local held = Cake.getHeld(player)
  if not held then
    Cake.notify(player, 'Hold a cake first!', RED)
    return
  end
  for i = 1, SLOT_COUNT do
    local d = holdBody:GetAttribute('Slot' .. i)
    if not d or d == '' then
      holdBody:SetAttribute('Slot' .. i, held:GetAttribute('Stage') .. '|' .. held:GetAttribute('Frosting'))
      held:Destroy()
      refreshTable()
      Cake.notify(player, 'Cake saved on table', GREEN)
      return
    end
  end
  Cake.notify(player, 'Table is full!', RED)
end)

holdBody:WaitForChild('TakePrompt').Triggered:Connect(function(player)
  if not Cake.guard(player, holdBody, 'holdtake') then return end
  if Cake.hasCake(player) then
    Cake.notify(player, 'Hands full!', RED)
    return
  end
  for i = 1, SLOT_COUNT do
    local d = holdBody:GetAttribute('Slot' .. i)
    if d and d ~= '' then
      local stage, frosting = string.match(d, '^(%w+)|(%w+)$')
      holdBody:SetAttribute('Slot' .. i, '')
      refreshTable()
      Cake.give(player, Cake.newCake(stage, frosting))
      Cake.notify(player, 'Picked up cake', GREEN)
      return
    end
  end
  Cake.notify(player, 'Table is empty!', RED)
end)
