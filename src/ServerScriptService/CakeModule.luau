-- CakeModule: shared server-side helpers for CakeTool, validation and feedback.
local Players = game:GetService('Players')
local Debris = game:GetService('Debris')

local M = {}
M.STAGE_COLORS = {
  Raw = Color3.fromRGB(245, 230, 190),
  Baked = Color3.fromRGB(196, 140, 66),
  Burned = Color3.fromRGB(28, 28, 28),
}
M.FROSTING_COLORS = {
  Strawberry = Color3.fromRGB(255, 120, 170),
  Chocolate = Color3.fromRGB(92, 54, 32),
  Vanilla = Color3.fromRGB(248, 236, 200),
}

local lastUse = {}

-- Re-renders the cake from its Stage / Frosting attributes (server is the source of truth).
function M.applyVisual(tool)
  local handle = tool:FindFirstChild('Handle')
  if not handle then return end
  local stage = tool:GetAttribute('Stage')
  local frosting = tool:GetAttribute('Frosting')
  handle.Color = M.STAGE_COLORS[stage] or M.STAGE_COLORS.Raw
  local old = tool:FindFirstChild('Topping')
  if old then old:Destroy() end
  local fc = M.FROSTING_COLORS[frosting]
  if fc then
    local top = Instance.new('Part')
    top.Name = 'Topping'
    top.Size = Vector3.new(2.1, 0.4, 2.1)
    top.Color = fc
    top.Material = Enum.Material.SmoothPlastic
    top.CanCollide = false
    top.Massless = true
    top.CFrame = handle.CFrame * CFrame.new(0, 0.7, 0)
    local w = Instance.new('Weld')
    w.Part0 = handle
    w.Part1 = top
    w.C0 = CFrame.new(0, 0.7, 0)
    w.Parent = top
    top.Parent = tool
    tool.Name = frosting .. ' Cake'
    tool.ToolTip = stage .. ' ' .. frosting .. ' Cake'
  else
    tool.Name = (stage == 'Raw' and 'Raw Batter') or (stage == 'Baked' and 'Baked Cake') or (stage == 'Burned' and 'Burned Cake') or (tostring(stage) .. ' Cake')
    tool.ToolTip = tostring(stage) .. ' Cake'
  end
end

function M.newCake(stage, frosting)
  local tool = Instance.new('Tool')
  tool.Name = 'CakeTool'
  tool.CanBeDropped = false
  tool.RequiresHandle = true
  tool:SetAttribute('IsCake', true)
  tool:SetAttribute('Stage', stage)
  tool:SetAttribute('Frosting', frosting or 'None')
  local handle = Instance.new('Part')
  handle.Name = 'Handle'
  handle.Size = Vector3.new(2, 1, 2)
  handle.Material = Enum.Material.SmoothPlastic
  handle.TopSurface = Enum.SurfaceType.Smooth
  handle.BottomSurface = Enum.SurfaceType.Smooth
  handle.Parent = tool
  M.applyVisual(tool)
  return tool
end

local function findCake(container)
  if not container then return nil end
  for _, child in ipairs(container:GetChildren()) do
    if child:IsA('Tool') and (child:GetAttribute('IsCake') == true or child:GetAttribute('Stage') ~= nil) then
      return child
    end
  end
  return nil
end

function M.getHeld(player)
  return findCake(player.Character)
end

function M.hasCake(player)
  if M.getHeld(player) then return true end
  return findCake(player:FindFirstChildOfClass('Backpack')) ~= nil
end

function M.give(player, tool)
  local bp = player:FindFirstChildOfClass('Backpack')
  if not bp then tool:Destroy() return false end
  tool.Parent = bp
  local hum = player.Character and player.Character:FindFirstChildOfClass('Humanoid')
  if hum and hum.Health > 0 then hum:EquipTool(tool) end
  return true
end

-- Server-side validation: alive, close to the station, and not spamming.
function M.guard(player, part, key)
  local ch = player.Character
  local hum = ch and ch:FindFirstChildOfClass('Humanoid')
  local root = ch and ch:FindFirstChild('HumanoidRootPart')
  if not hum or hum.Health <= 0 or not root then return false end
  if (root.Position - part.Position).Magnitude > 16 then return false end
  local k = player.UserId .. ':' .. key
  local now = os.clock()
  if lastUse[k] and now - lastUse[k] < 0.4 then return false end
  lastUse[k] = now
  return true
end

-- Floating status text above the player's head (no client script needed).
function M.notify(player, text, color)
  local head = player.Character and player.Character:FindFirstChild('Head')
  if not head then return end
  local old = head:FindFirstChild('Notice')
  if old then old:Destroy() end
  local gui = Instance.new('BillboardGui')
  gui.Name = 'Notice'
  gui.Adornee = head
  gui.Size = UDim2.fromOffset(240, 40)
  gui.StudsOffsetWorldSpace = Vector3.new(0, 3, 0)
  gui.AlwaysOnTop = true
  local lbl = Instance.new('TextLabel')
  lbl.Size = UDim2.fromScale(1, 1)
  lbl.BackgroundTransparency = 1
  lbl.Text = text
  lbl.TextColor3 = color or Color3.new(1, 1, 1)
  lbl.TextStrokeTransparency = 0
  lbl.Font = Enum.Font.FredokaOne
  lbl.TextScaled = true
  lbl.Parent = gui
  gui.Parent = head
  Debris:AddItem(gui, 2)
end

Players.PlayerRemoving:Connect(function(p)
  local prefix = p.UserId .. ':'
  for k in pairs(lastUse) do
    if string.sub(k, 1, #prefix) == prefix then lastUse[k] = nil end
  end
end)

return M
