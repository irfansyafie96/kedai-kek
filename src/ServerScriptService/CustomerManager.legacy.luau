-- CustomerManager: spawns NPC customers, queue, patience and serving payouts.
local Debris = game:GetService('Debris')
local ServerScriptService = game:GetService('ServerScriptService')
local Cake = require(ServerScriptService:WaitForChild('CakeModule'))

local map = workspace:WaitForChild('BakeryMap')
local floor = map:WaitForChild('Floor')
local counter = map:WaitForChild('Stations'):WaitForChild('ServingCounter'):WaitForChild('Body')
local servePrompt = counter:WaitForChild('ProximityPrompt')

local cashChime = Instance.new('Sound')
cashChime.Name = 'CashChime'
cashChime.SoundId = 'rbxasset://sounds/electronicpingshort.wav'
cashChime.Volume = 0.6
cashChime.PlaybackSpeed = 1.4
cashChime.RollOffMaxDistance = 60
cashChime.Parent = counter

local SPAWN_INTERVAL, MAX_CUSTOMERS, PATIENCE_BASE = 8, 3, 35
local PAY = { Strawberry = 25, Chocolate = 25, Vanilla = 30 }
local PAY_TIP = 10
local SPEC_X, SPEC_Z = 20.6, 12 -- service window counter inside the shop
local WALK_Y = 3 -- HumanoidRootPart height (shop floor and sidewalk tops are y = 1)
local QUEUE_X, QUEUE_Z, QUEUE_GAP = 14.5, 12, 3.75 -- queue outside, in front of the window
local ORDERS = { 'Strawberry', 'Chocolate', 'Vanilla' }
local SKIN = { Color3.fromRGB(255, 204, 153), Color3.fromRGB(234, 184, 146), Color3.fromRGB(180, 128, 90), Color3.fromRGB(124, 92, 70) }
local SHIRTS = { Color3.fromRGB(80, 140, 220), Color3.fromRGB(220, 90, 90), Color3.fromRGB(110, 190, 110), Color3.fromRGB(230, 190, 70), Color3.fromRGB(160, 110, 210) }

local folder = workspace:FindFirstChild('Customers')
if not folder then
  folder = Instance.new('Folder')
  folder.Name = 'Customers'
  folder.Parent = workspace
end

local queue = {} -- queue[1] is the front customer, at the service window

local function slotPos(i)
  return Vector3.new(QUEUE_X, WALK_Y, QUEUE_Z + QUEUE_GAP * (i - 1))
end

local function levelNumber(key, fallback)
  local v = map:GetAttribute(key)
  if typeof(v) == 'number' then return v end
  return fallback
end

local function roundActive()
  return map:GetAttribute('RoundActive') == true
end

-- The menu asks the server to pause, so patience and spawning stop there too.
local function paused()
  return map:GetAttribute('Paused') == true
end

local function patienceTime()
  return levelNumber('LevelPatience', PATIENCE_BASE) + (map:GetAttribute('PatienceBonus') or 0)
end

-- Rig -------------------------------------------------------------------------
local function newPart(model, name, size, color)
  local p = Instance.new('Part')
  p.Name = name
  p.Size = size
  p.Color = color
  p.Material = Enum.Material.SmoothPlastic
  p.TopSurface = Enum.SurfaceType.Smooth
  p.BottomSurface = Enum.SurfaceType.Smooth
  p.Parent = model
  return p
end

local function joint(name, p0, p1, c0, c1)
  local m = Instance.new('Motor6D')
  m.Name = name
  m.Part0 = p0
  m.Part1 = p1
  m.C0 = c0
  m.C1 = c1
  m.Parent = p0
end

local function makeRig(pos)
  local model = Instance.new('Model')
  model.Name = 'Customer'
  local skin = SKIN[math.random(#SKIN)]
  local shirt = SHIRTS[math.random(#SHIRTS)]
  local pants = Color3.fromRGB(60, 60, 90)
  local root = newPart(model, 'HumanoidRootPart', Vector3.new(2, 2, 1), skin)
  root.Transparency = 1
  local torso = newPart(model, 'Torso', Vector3.new(2, 2, 1), shirt)
  local head = newPart(model, 'Head', Vector3.new(2, 1, 1), skin)
  local rArm = newPart(model, 'Right Arm', Vector3.new(1, 2, 1), skin)
  local lArm = newPart(model, 'Left Arm', Vector3.new(1, 2, 1), skin)
  local rLeg = newPart(model, 'Right Leg', Vector3.new(1, 2, 1), pants)
  local lLeg = newPart(model, 'Left Leg', Vector3.new(1, 2, 1), pants)
  local mesh = Instance.new('SpecialMesh')
  mesh.MeshType = Enum.MeshType.Head
  mesh.Scale = Vector3.new(1.25, 1.25, 1.25)
  mesh.Parent = head
  local face = Instance.new('Decal')
  face.Name = 'face'
  face.Texture = 'rbxasset://textures/face.png'
  face.Parent = head
  local base = CFrame.new(pos)
  root.CFrame = base
  torso.CFrame = base
  head.CFrame = base * CFrame.new(0, 1.5, 0)
  rArm.CFrame = base * CFrame.new(1.5, 0, 0)
  lArm.CFrame = base * CFrame.new(-1.5, 0, 0)
  rLeg.CFrame = base * CFrame.new(0.5, -2, 0)
  lLeg.CFrame = base * CFrame.new(-0.5, -2, 0)
  local rootRot = CFrame.Angles(-math.pi / 2, 0, math.pi)
  joint('RootJoint', root, torso, rootRot, rootRot)
  joint('Neck', torso, head, CFrame.new(0, 1, 0) * rootRot, CFrame.new(0, -0.5, 0) * rootRot)
  local rY, lY = CFrame.Angles(0, math.pi / 2, 0), CFrame.Angles(0, -math.pi / 2, 0)
  joint('Right Shoulder', torso, rArm, CFrame.new(1, 0.5, 0) * rY, CFrame.new(-0.5, 0.5, 0) * rY)
  joint('Left Shoulder', torso, lArm, CFrame.new(-1, 0.5, 0) * lY, CFrame.new(0.5, 0.5, 0) * lY)
  joint('Right Hip', torso, rLeg, CFrame.new(1, -1, 0) * rY, CFrame.new(0.5, 1, 0) * rY)
  joint('Left Hip', torso, lLeg, CFrame.new(-1, -1, 0) * lY, CFrame.new(-0.5, 1, 0) * lY)
  local hum = Instance.new('Humanoid')
  hum.RigType = Enum.HumanoidRigType.R6
  hum.WalkSpeed = 10
  hum.HipHeight = 0
  hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
  hum.Parent = model
  model.PrimaryPart = root
  return model, hum, root, head
end

local function makeGui(head, order)
  local gui = Instance.new('BillboardGui')
  gui.Name = 'OrderGui'
  gui.Adornee = head
  gui.Size = UDim2.fromOffset(190, 62)
  gui.StudsOffsetWorldSpace = Vector3.new(0, 3.2, 0)
  gui.AlwaysOnTop = true
  gui.MaxDistance = 120
  local bg = Instance.new('Frame')
  bg.Size = UDim2.fromScale(1, 1)
  bg.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
  bg.BackgroundTransparency = 0.2
  bg.Parent = gui
  local c = Instance.new('UICorner')
  c.CornerRadius = UDim.new(0, 8)
  c.Parent = bg
  local label = Instance.new('TextLabel')
  label.Size = UDim2.new(1, -8, 0.58, 0)
  label.Position = UDim2.fromOffset(4, 2)
  label.BackgroundTransparency = 1
  label.Text = order .. ' Cake'
  label.TextColor3 = order == 'Strawberry' and Color3.fromRGB(255, 140, 180) or (order == 'Vanilla' and Color3.fromRGB(255, 245, 200) or Color3.fromRGB(190, 130, 90))
  label.Font = Enum.Font.FredokaOne
  label.TextScaled = true
  label.Parent = bg
  local barBack = Instance.new('Frame')
  barBack.Size = UDim2.new(1, -16, 0.2, 0)
  barBack.Position = UDim2.new(0, 8, 0.72, 0)
  barBack.BackgroundColor3 = Color3.fromRGB(70, 70, 70)
  barBack.BorderSizePixel = 0
  barBack.Parent = bg
  local fill = Instance.new('Frame')
  fill.Size = UDim2.fromScale(1, 1)
  fill.BackgroundColor3 = Color3.fromRGB(90, 210, 90)
  fill.BorderSizePixel = 0
  fill.Parent = barBack
  gui.Parent = head
  return label, barBack, fill
end

-- Movement ----------------------------------------------------------------------
local function walk(c, points, onDone)
  c.token += 1
  local token = c.token
  task.spawn(function()
    for _, p in ipairs(points) do
      local t0 = os.clock()
      while c.token == token and c.model.Parent do
        local d = Vector3.new(p.X - c.root.Position.X, 0, p.Z - c.root.Position.Z).Magnitude
        if d < 1.5 or os.clock() - t0 > 15 then break end
        c.humanoid:MoveTo(p)
        task.wait(0.25)
      end
      if c.token ~= token or not c.model.Parent then return end
    end
    if onDone then onDone() end
  end)
end

local function goToSlot(c)
  c.model:SetAttribute('Slot', c.slot)
  local spot = slotPos(c.slot)
  local pts = {}
  if c.root.Position.Z > QUEUE_Z + 8 then
    table.insert(pts, Vector3.new(QUEUE_X, WALK_Y, QUEUE_Z + 9)) -- step onto the line first
  end
  table.insert(pts, spot)
  walk(c, pts, function()
    c.arrived = true
    c.model:SetAttribute('Arrived', true)
    task.spawn(function()
      task.wait(0.2)
      if c.model.Parent and not c.leaving then
        c.root.CFrame = CFrame.lookAt(c.root.Position, Vector3.new(SPEC_X, c.root.Position.Y, SPEC_Z))
      end
    end)
  end)
end

local function reorder()
  for i, c in ipairs(queue) do
    if c.slot ~= i then
      c.slot = i
      goToSlot(c)
    end
  end
end

local function leave(c, happy)
  if c.leaving then return end
  c.leaving = true
  if not happy and roundActive() then
    map:SetAttribute('LevelFailed', (map:GetAttribute('LevelFailed') or 0) + 1)
  end
  local idx = table.find(queue, c)
  if idx then table.remove(queue, idx) end
  c.model:SetAttribute('State', happy and 'Happy' or 'Angry')
  c.label.Text = happy and 'Thank you!' or 'So slow!!'
  c.label.TextColor3 = happy and Color3.fromRGB(140, 255, 150) or Color3.fromRGB(255, 110, 110)
  c.barBack.Visible = false
  walk(c, {
    Vector3.new(QUEUE_X, WALK_Y, QUEUE_Z + 6),
    Vector3.new(QUEUE_X, WALK_Y, 28),
    Vector3.new(-2, WALK_Y, 28),
  }, function()
    c.model:Destroy()
  end)
  Debris:AddItem(c.model, 60)
  reorder()
end

local function spawnCustomer()
  local order = ORDERS[math.random(#ORDERS)]
  local model, hum, root, head = makeRig(Vector3.new(8, WALK_Y, 26))
  model.Parent = folder
  pcall(function() root:SetNetworkOwner(nil) end)
  local label, barBack, fill = makeGui(head, order)
  local c = {
    model = model, humanoid = hum, root = root, order = order,
    label = label, barBack = barBack, fill = fill,
    slot = #queue + 1, token = 0, elapsed = 0, patience = 1,
    arrived = false, leaving = false,
  }
  model:SetAttribute('Order', order)
  model:SetAttribute('Frosting', order)
  model:SetAttribute('Patience', 1)
  model:SetAttribute('State', 'Waiting')
  table.insert(queue, c)
  goToSlot(c)
end

-- Loops ---------------------------------------------------------------------------
task.spawn(function()
  local nextSpawn = 0
  while true do
    task.wait(0.5)
    if not roundActive() then
      nextSpawn = 0
    elseif paused() then
      nextSpawn += 0.5 -- hold the spawn clock while the menu is open
    elseif os.clock() >= nextSpawn and #queue < levelNumber('LevelMax', MAX_CUSTOMERS) then
      spawnCustomer()
      nextSpawn = os.clock() + levelNumber('LevelSpawn', SPAWN_INTERVAL)
    end
  end
end)

task.spawn(function()
  local last = os.clock()
  while true do
    task.wait(0.1)
    local now = os.clock()
    local dt = now - last
    last = now
    for _, c in ipairs(table.clone(queue)) do
      if not c.model.Parent then
        local idx = table.find(queue, c)
        if idx then table.remove(queue, idx) end
        reorder()
      elseif c.arrived and not c.leaving and not paused() then
        c.elapsed += dt
        local pct = math.max(0, 1 - c.elapsed / patienceTime())
        c.patience = pct
        c.model:SetAttribute('Patience', pct)
        c.fill.Size = UDim2.fromScale(pct, 1)
        if pct > 0.5 then
          c.fill.BackgroundColor3 = Color3.fromRGB(90, 210, 90)
        elseif pct > 0.25 then
          c.fill.BackgroundColor3 = Color3.fromRGB(240, 200, 60)
        else
          c.fill.BackgroundColor3 = Color3.fromRGB(230, 70, 70)
        end
        if pct <= 0 then leave(c, false) end
      end
    end
  end
end)

-- Serving -------------------------------------------------------------------------
local RED = Color3.fromRGB(255, 120, 120)
servePrompt.Triggered:Connect(function(player)
  if not Cake.guard(player, counter, 'serve') then return end
  local c = queue[1]
  if not c or c.leaving or not c.arrived or (c.root.Position - slotPos(1)).Magnitude > 6 then
    Cake.notify(player, 'No customer waiting!', RED)
    return
  end
  local held = Cake.getHeld(player)
  if not held then
    Cake.notify(player, 'Hold a frosted cake!', RED)
    return
  end
  -- Strict check: only a Baked cake with the order's frosting pays out.
  local stage = held:GetAttribute('Stage')
  if stage == 'Raw' then
    Cake.notify(player, 'That cake is Raw! Bake it first.', RED)
    return
  end
  if stage == 'Burned' then
    Cake.notify(player, 'That cake is Burned! Trash it.', RED)
    return
  end
  if stage ~= 'Baked' then
    Cake.notify(player, 'Needs a Baked cake!', RED)
    return
  end
  local want = c.model:GetAttribute('Frosting') or c.order
  if held:GetAttribute('Frosting') ~= want then
    Cake.notify(player, 'Customer wants ' .. want .. '!', RED)
    return
  end
  local pay = (PAY[want] or 25) + (map:GetAttribute('PayBonus') or 0)
  if c.patience > 0.5 then pay += PAY_TIP end
  held:Destroy()
  local stats = player:FindFirstChild('leaderstats')
  local rm = stats and stats:FindFirstChild('RM')
  if rm then rm.Value += pay end
  player:SetAttribute('Served', (player:GetAttribute('Served') or 0) + 1)
  if roundActive() then
    map:SetAttribute('LevelServed', (map:GetAttribute('LevelServed') or 0) + 1)
  end
  cashChime:Play()
  Cake.notify(player, '+RM' .. pay, Color3.fromRGB(140, 255, 150))
  leave(c, true)
end)

-- Round gate: when a level ends, clear the street.
map:GetAttributeChangedSignal('RoundActive'):Connect(function()
  if roundActive() then return end
  for _, c in ipairs(table.clone(queue)) do
    c.leaving = true
    if c.model then c.model:Destroy() end
  end
  table.clear(queue)
end)
