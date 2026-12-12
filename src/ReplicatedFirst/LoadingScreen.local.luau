-- LoadingScreen: Preloads assets behind LoadingCover, then reveals a PvZ-style Main Menu over the live 3D bakery.
local Players = game:GetService('Players')
local ReplicatedFirst = game:GetService('ReplicatedFirst')
local ReplicatedStorage = game:GetService('ReplicatedStorage')
local ContentProvider = game:GetService('ContentProvider')
local TweenService = game:GetService('TweenService')
local RunService = game:GetService('RunService')
local StarterGui = game:GetService('StarterGui')
local Lighting = game:GetService('Lighting')
local SoundService = game:GetService('SoundService')
local UserInputService = game:GetService('UserInputService')

local player = Players.LocalPlayer
local playerGui = player:WaitForChild('PlayerGui')

player:SetAttribute('InMainMenu', true)
player:SetAttribute('Setting_SFX', true)
player:SetAttribute('Setting_Brightness', 'Cozy Dark')
player:SetAttribute('Setting_Labels', 'Inside')
player:SetAttribute('Setting_Shadows', true)
player:SetAttribute('Setting_Camera', 'First Person')

local FONT = Enum.Font.FredokaOne
local DARK = Color3.fromRGB(35, 26, 22)
local CARD = Color3.fromRGB(48, 36, 30)
local PANEL = Color3.fromRGB(62, 46, 38)
local GOLD = Color3.fromRGB(255, 226, 150)
local CREAM = Color3.fromRGB(250, 240, 225)
local PINK = Color3.fromRGB(255, 168, 188)
local GREEN_BTN = Color3.fromRGB(58, 168, 86)
local AMBER_BTN = Color3.fromRGB(196, 128, 52)
local COCOA_BTN = Color3.fromRGB(108, 76, 58)
local BAR_BG = Color3.fromRGB(72, 58, 48)

local function ui(class, props)
  local inst = Instance.new(class)
  local parent = props.Parent
  props.Parent = nil
  for k, v in pairs(props) do inst[k] = v end
  inst.Parent = parent
  return inst
end

local gui = ui('ScreenGui', {
  Name = 'KedaiKekMenu',
  IgnoreGuiInset = true,
  ResetOnSpawn = false,
  DisplayOrder = 100,
  Parent = playerGui,
})

-- =========================================================================
-- LAYER 1: PvZ-style Main Menu (revealed when LoadingCover fades out)
-- =========================================================================
local menuFrame = ui('Frame', {
  Name = 'MainMenuFrame',
  Size = UDim2.fromScale(1, 1),
  BackgroundTransparency = 1,
  Visible = true,
  ZIndex = 1,
  Parent = gui,
})

-- Soft dark scrim on the right side so buttons pop over the 3D shopfront
local rightScrim = ui('Frame', {
  Name = 'RightScrim',
  Size = UDim2.fromScale(1, 1),
  BackgroundColor3 = Color3.fromRGB(18, 12, 10),
  BackgroundTransparency = 0,
  BorderSizePixel = 0,
  ZIndex = 1,
  Parent = menuFrame,
})
ui('UIGradient', {
  Transparency = NumberSequence.new({
    NumberSequenceKeypoint.new(0, 0.85),
    NumberSequenceKeypoint.new(0.5, 0.72),
    NumberSequenceKeypoint.new(1, 0.25),
  }),
  Parent = rightScrim,
})

-- Top-left wooden bakery plaque
local plaque = ui('Frame', {
  Name = 'TitlePlaque',
  Position = UDim2.new(0, 28, 0, 36),
  Size = UDim2.fromScale(0.38, 0.19),
  BackgroundColor3 = CARD,
  BorderSizePixel = 0,
  ZIndex = 3,
  Parent = menuFrame,
})
ui('UICorner', { CornerRadius = UDim.new(0, 16), Parent = plaque })
ui('UISizeConstraint', { MinSize = Vector2.new(210, 84), MaxSize = Vector2.new(380, 130), Parent = plaque })
ui('UIStroke', { Color = GOLD, Thickness = 2.5, Parent = plaque })
ui('UIPadding', {
  PaddingLeft = UDim.new(0, 18),
  PaddingRight = UDim.new(0, 18),
  PaddingTop = UDim.new(0, 10),
  PaddingBottom = UDim.new(0, 10),
  Parent = plaque,
})
ui('TextLabel', {
  Name = 'Title',
  Size = UDim2.new(1, 0, 0.62, 0),
  BackgroundTransparency = 1,
  Text = 'KEDAI KEK',
  TextColor3 = GOLD,
  TextXAlignment = Enum.TextXAlignment.Left,
  Font = FONT,
  TextScaled = true,
  ZIndex = 4,
  Parent = plaque,
})
ui('TextLabel', {
  Name = 'Subtitle',
  Position = UDim2.fromScale(0, 0.64),
  Size = UDim2.new(1, 0, 0.34, 0),
  BackgroundTransparency = 1,
  Text = 'Fresh Artisan Bakery',
  TextColor3 = PINK,
  TextXAlignment = Enum.TextXAlignment.Left,
  Font = Enum.Font.GothamBold,
  TextScaled = true,
  ZIndex = 4,
  Parent = plaque,
})

-- Right-side stacked PvZ button column
local btnColumn = ui('Frame', {
  Name = 'ButtonColumn',
  AnchorPoint = Vector2.new(1, 0.5),
  Position = UDim2.new(1, -32, 0.54, 0),
  Size = UDim2.fromScale(0.32, 0.48),
  BackgroundColor3 = CARD,
  BackgroundTransparency = 0.15,
  BorderSizePixel = 0,
  ZIndex = 3,
  Parent = menuFrame,
})
ui('UICorner', { CornerRadius = UDim.new(0, 18), Parent = btnColumn })
ui('UISizeConstraint', { MinSize = Vector2.new(210, 210), MaxSize = Vector2.new(340, 320), Parent = btnColumn })
ui('UIStroke', { Color = GOLD, Thickness = 2.5, Parent = btnColumn })
ui('UIPadding', {
  PaddingLeft = UDim.new(0, 18),
  PaddingRight = UDim.new(0, 18),
  PaddingTop = UDim.new(0, 18),
  PaddingBottom = UDim.new(0, 18),
  Parent = btnColumn,
})
ui('UIListLayout', {
  FillDirection = Enum.FillDirection.Vertical,
  HorizontalAlignment = Enum.HorizontalAlignment.Center,
  VerticalAlignment = Enum.VerticalAlignment.Center,
  Padding = UDim.new(0, 14),
  Parent = btnColumn,
})

local function menuButton(name, text, bgColor, heightScale, strokeColor)
  local b = ui('TextButton', {
    Name = name,
    Size = UDim2.new(1, 0, heightScale, 0),
    BackgroundColor3 = bgColor,
    Text = text,
    TextColor3 = CREAM,
    Font = FONT,
    TextScaled = true,
    AutoButtonColor = true,
    ZIndex = 4,
    Parent = btnColumn,
  })
  ui('UICorner', { CornerRadius = UDim.new(0, 12), Parent = b })
  ui('UIStroke', { Color = strokeColor or GOLD, Thickness = 2.2, Parent = b })
  ui('UIPadding', { PaddingTop = UDim.new(0, 6), PaddingBottom = UDim.new(0, 6), Parent = b })
  return b
end

local playBtn = menuButton('PlayButton', 'PLAY', GREEN_BTN, 0.34, GOLD)
playBtn.Modal = true
local settingsBtn = menuButton('SettingsButton', 'SETTINGS', AMBER_BTN, 0.27, GOLD)
local howBtn = menuButton('HowToPlayButton', 'HOW TO PLAY', COCOA_BTN, 0.27, CREAM)

-- Helper to build centered modals (Settings & How To Play)
local function makeModal(name, titleText)
  local overlay = ui('Frame', {
    Name = name,
    Size = UDim2.fromScale(1, 1),
    BackgroundColor3 = Color3.fromRGB(15, 10, 8),
    BackgroundTransparency = 0.45,
    Visible = false,
    ZIndex = 20,
    Parent = menuFrame,
  })
  local box = ui('Frame', {
    Name = 'Box',
    AnchorPoint = Vector2.new(0.5, 0.5),
    Position = UDim2.fromScale(0.5, 0.5),
    Size = UDim2.fromScale(0.76, 0.64),
    BackgroundColor3 = CARD,
    BorderSizePixel = 0,
    ZIndex = 21,
    Parent = overlay,
  })
  ui('UICorner', { CornerRadius = UDim.new(0, 18), Parent = box })
  ui('UISizeConstraint', { MinSize = Vector2.new(280, 260), MaxSize = Vector2.new(480, 390), Parent = box })
  ui('UIStroke', { Color = GOLD, Thickness = 2.5, Parent = box })
  ui('UIPadding', {
    PaddingLeft = UDim.new(0, 20),
    PaddingRight = UDim.new(0, 20),
    PaddingTop = UDim.new(0, 16),
    PaddingBottom = UDim.new(0, 16),
    Parent = box,
  })
  ui('TextLabel', {
    Name = 'Header',
    Size = UDim2.new(1, 0, 0.14, 0),
    BackgroundTransparency = 1,
    Text = titleText,
    TextColor3 = GOLD,
    Font = FONT,
    TextScaled = true,
    ZIndex = 22,
    Parent = box,
  })
  local body = ui('Frame', {
    Name = 'Body',
    Position = UDim2.fromScale(0, 0.17),
    Size = UDim2.new(1, 0, 0.64, 0),
    BackgroundTransparency = 1,
    ZIndex = 22,
    Parent = box,
  })
  ui('UIListLayout', {
    FillDirection = Enum.FillDirection.Vertical,
    Padding = UDim.new(0, 8),
    Parent = body,
  })
  local closeBtn = ui('TextButton', {
    Name = 'CloseButton',
    AnchorPoint = Vector2.new(0.5, 1),
    Position = UDim2.fromScale(0.5, 1),
    Size = UDim2.new(0.48, 0, 0.14, 0),
    BackgroundColor3 = GREEN_BTN,
    Text = 'Close',
    TextColor3 = CREAM,
    Font = FONT,
    TextScaled = true,
    ZIndex = 22,
    Parent = box,
  })
  ui('UICorner', { CornerRadius = UDim.new(0, 10), Parent = closeBtn })
  ui('UIStroke', { Color = GOLD, Thickness = 1.8, Parent = closeBtn })
  return overlay, body, closeBtn
end

-- Settings Modal
local settingsModal, settingsBody, settingsClose = makeModal('SettingsModal', 'SETTINGS')

local function addSettingRow(labelText)
  local row = ui('Frame', {
    Size = UDim2.new(1, 0, 0.175, 0),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
    ZIndex = 23,
    Parent = settingsBody,
  })
  ui('UICorner', { CornerRadius = UDim.new(0, 10), Parent = row })
  ui('UIPadding', { PaddingLeft = UDim.new(0, 12), PaddingRight = UDim.new(0, 8), Parent = row })
  ui('TextLabel', {
    Size = UDim2.new(0.52, 0, 1, 0),
    BackgroundTransparency = 1,
    Text = labelText,
    TextColor3 = CREAM,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = FONT,
    TextScaled = true,
    ZIndex = 24,
    Parent = row,
  })
  local btn = ui('TextButton', {
    AnchorPoint = Vector2.new(1, 0.5),
    Position = UDim2.fromScale(1, 0.5),
    Size = UDim2.new(0.44, 0, 0.74, 0),
    BackgroundColor3 = AMBER_BTN,
    Text = '...',
    TextColor3 = CREAM,
    Font = FONT,
    TextScaled = true,
    ZIndex = 24,
    Parent = row,
  })
  ui('UICorner', { CornerRadius = UDim.new(0, 8), Parent = btn })
  ui('UIStroke', { Color = GOLD, Thickness = 1.5, Parent = btn })
  return btn
end

local BRIGHT_PRESETS = {
  { name = 'Cozy Dark', exp = -0.75, warm = -0.06 },
  { name = 'Balanced', exp = -0.35, warm = -0.02 },
  { name = 'Bright', exp = 0, warm = 0 },
}
local brightIdx = 1
local brightBtn = addSettingRow('Brightness')
local function applyBrightness()
  local p = BRIGHT_PRESETS[brightIdx]
  Lighting.ExposureCompensation = p.exp
  local warm = Lighting:FindFirstChild('WarmGlow')
  if warm and warm:IsA('ColorCorrectionEffect') then
    warm.Brightness = p.warm
  end
  player:SetAttribute('Setting_Brightness', p.name)
  brightBtn.Text = p.name
end
applyBrightness()
brightBtn.Activated:Connect(function()
  brightIdx = (brightIdx % #BRIGHT_PRESETS) + 1
  applyBrightness()
end)

local sfxEnabled = true
local sfxBtn = addSettingRow('Sound FX')
local function applySfx()
  player:SetAttribute('Setting_SFX', sfxEnabled)
  sfxBtn.Text = sfxEnabled and 'ON' or 'OFF'
  sfxBtn.BackgroundColor3 = sfxEnabled and GREEN_BTN or COCOA_BTN
  for _, container in ipairs({ workspace:FindFirstChild('BakeryMap'), SoundService }) do
    if container then
      for _, d in ipairs(container:GetDescendants()) do
        if d:IsA('Sound') then
          if d:GetAttribute('_OrigVol') == nil then
            d:SetAttribute('_OrigVol', d.Volume)
          end
          d.Volume = sfxEnabled and d:GetAttribute('_OrigVol') or 0
        end
      end
    end
  end
end
applySfx()
sfxBtn.Activated:Connect(function()
  sfxEnabled = not sfxEnabled
  applySfx()
end)

local LABEL_MODES = {
  { key = 'Inside', label = 'Inside Only' },
  { key = 'Always', label = 'Always On' },
  { key = 'Hidden', label = 'Hidden' },
}
local labelIdx = 1
local labelBtn = addSettingRow('Station Labels')
local function applyLabelMode()
  local m = LABEL_MODES[labelIdx]
  player:SetAttribute('Setting_Labels', m.key)
  labelBtn.Text = m.label
end
applyLabelMode()
labelBtn.Activated:Connect(function()
  labelIdx = (labelIdx % #LABEL_MODES) + 1
  applyLabelMode()
end)

local shadowsOn = true
local shadowBtn = addSettingRow('Shadows')
local function applyShadows()
  Lighting.GlobalShadows = shadowsOn
  player:SetAttribute('Setting_Shadows', shadowsOn)
  shadowBtn.Text = shadowsOn and 'High' or 'Low'
  shadowBtn.BackgroundColor3 = shadowsOn and GREEN_BTN or COCOA_BTN
end
applyShadows()
shadowBtn.Activated:Connect(function()
  shadowsOn = not shadowsOn
  applyShadows()
end)

local cameraBtn = addSettingRow('Camera')
local function syncCameraButton()
  local isFirst = (player:GetAttribute('Setting_Camera') ~= 'Third Person')
  cameraBtn.Text = isFirst and 'First Person' or 'Third Person'
  cameraBtn.BackgroundColor3 = isFirst and GREEN_BTN or AMBER_BTN
end
syncCameraButton()
cameraBtn.Activated:Connect(function()
  local nextMode = (player:GetAttribute('Setting_Camera') == 'Third Person') and 'First Person' or 'Third Person'
  player:SetAttribute('Setting_Camera', nextMode)
end)

-- How To Play Modal
local howModal, howBody, howClose = makeModal('HowToPlayModal', 'HOW TO PLAY')
howClose.Text = 'Got It!'
local HOW_LINES = {
  '1. Grab Raw Batter at the Batter Counter.',
  '2. Bake in the Oven for 4s (burns at 10s!).',
  '3. Add Strawberry, Chocolate, or Vanilla frosting.',
  '4. Serve at the front window before patience runs out!',
  'Tip: Park wrong or extra cakes on the Holding Table.',
}
for _, line in ipairs(HOW_LINES) do
  local row = ui('Frame', {
    Size = UDim2.new(1, 0, 0.17, 0),
    BackgroundColor3 = PANEL,
    BorderSizePixel = 0,
    ZIndex = 23,
    Parent = howBody,
  })
  ui('UICorner', { CornerRadius = UDim.new(0, 8), Parent = row })
  ui('UIPadding', { PaddingLeft = UDim.new(0, 10), PaddingRight = UDim.new(0, 10), Parent = row })
  ui('TextLabel', {
    Size = UDim2.fromScale(1, 1),
    BackgroundTransparency = 1,
    Text = line,
    TextColor3 = CREAM,
    TextXAlignment = Enum.TextXAlignment.Left,
    Font = Enum.Font.GothamMedium,
    TextScaled = true,
    ZIndex = 24,
    Parent = row,
  })
end

settingsBtn.Activated:Connect(function()
  howModal.Visible = false
  settingsModal.Visible = true
end)
settingsClose.Activated:Connect(function()
  settingsModal.Visible = false
end)
howBtn.Activated:Connect(function()
  settingsModal.Visible = false
  howModal.Visible = true
end)
howClose.Activated:Connect(function()
  howModal.Visible = false
end)

-- =========================================================================
-- LAYER 2: LoadingCover (on top of MainMenuFrame while assets preload)
-- =========================================================================
local loadingCover = ui('Frame', {
  Name = 'LoadingCover',
  Size = UDim2.fromScale(1, 1),
  BackgroundColor3 = Color3.fromRGB(30, 19, 14),
  BorderSizePixel = 0,
  ZIndex = 50,
  Parent = gui,
})
ui('UIGradient', {
  Rotation = 90,
  Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(52, 32, 22)),
    ColorSequenceKeypoint.new(0.55, Color3.fromRGB(30, 19, 14)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(64, 38, 22)),
  }),
  Parent = loadingCover,
})

local loadCard = ui('Frame', {
  Name = 'Card',
  AnchorPoint = Vector2.new(0.5, 0.5),
  Position = UDim2.fromScale(0.5, 0.5),
  Size = UDim2.fromScale(0.9, 0.9),
  BackgroundColor3 = CARD,
  BorderSizePixel = 0,
  ZIndex = 51,
  Parent = loadingCover,
})
ui('UICorner', { CornerRadius = UDim.new(0, 20), Parent = loadCard })
ui('UISizeConstraint', { MinSize = Vector2.new(300, 380), MaxSize = Vector2.new(520, 430), Parent = loadCard })
ui('UIStroke', { Color = GOLD, Thickness = 2.5, Parent = loadCard })
ui('UIPadding', {
  PaddingLeft = UDim.new(0, 22),
  PaddingRight = UDim.new(0, 22),
  PaddingTop = UDim.new(0, 18),
  PaddingBottom = UDim.new(0, 18),
  Parent = loadCard,
})

-- Cake icon, built from frames so it needs no image asset.
local icon = ui('Frame', {
  Name = 'CakeIcon',
  AnchorPoint = Vector2.new(0.5, 0),
  Position = UDim2.fromScale(0.5, 0),
  Size = UDim2.fromOffset(96, 78),
  BackgroundTransparency = 1,
  ZIndex = 52,
  Parent = loadCard,
})
local function iconPart(name, pos, size, color, radius)
  local f = ui('Frame', {
    Name = name,
    Position = pos,
    Size = size,
    BackgroundColor3 = color,
    BorderSizePixel = 0,
    ZIndex = 53,
    Parent = icon,
  })
  ui('UICorner', { CornerRadius = UDim.new(0, radius or 6), Parent = f })
  return f
end
iconPart('Plate', UDim2.fromOffset(0, 68), UDim2.fromOffset(96, 10), Color3.fromRGB(232, 216, 196), 5)
iconPart('Base', UDim2.fromOffset(12, 40), UDim2.fromOffset(72, 30), Color3.fromRGB(158, 110, 74), 8)
iconPart('Frosting', UDim2.fromOffset(12, 30), UDim2.fromOffset(72, 16), PINK, 8)
iconPart('Top', UDim2.fromOffset(22, 16), UDim2.fromOffset(52, 20), Color3.fromRGB(186, 134, 92), 8)
iconPart('Cherry', UDim2.fromOffset(40, 6), UDim2.fromOffset(16, 16), Color3.fromRGB(214, 62, 74), 8)

ui('TextLabel', {
  Name = 'Title',
  Size = UDim2.new(1, 0, 0.13, 0),
  Position = UDim2.fromScale(0, 0.22),
  BackgroundTransparency = 1,
  Text = 'KEDAI KEK',
  TextColor3 = GOLD,
  Font = FONT,
  TextScaled = true,
  ZIndex = 52,
  Parent = loadCard,
})
ui('TextLabel', {
  Name = 'Subtitle',
  Size = UDim2.new(1, 0, 0.08, 0),
  Position = UDim2.fromScale(0, 0.35),
  BackgroundTransparency = 1,
  Text = 'Fresh Artisan Bakery',
  TextColor3 = PINK,
  Font = Enum.Font.GothamBold,
  TextScaled = true,
  ZIndex = 52,
  Parent = loadCard,
})

local levelPill = ui('Frame', {
  Name = 'LevelPill',
  Size = UDim2.new(1, 0, 0.11, 0),
  Position = UDim2.fromScale(0, 0.45),
  BackgroundColor3 = PANEL,
  BorderSizePixel = 0,
  ZIndex = 52,
  Parent = loadCard,
})
ui('UICorner', { CornerRadius = UDim.new(0, 10), Parent = levelPill })
ui('UIStroke', { Color = GOLD, Thickness = 1.5, Parent = levelPill })
local levelLbl = ui('TextLabel', {
  Name = 'LevelText',
  Size = UDim2.fromScale(1, 1),
  BackgroundTransparency = 1,
  Text = 'LEVEL 1-1  ·  SERVE 5 CAKES',
  TextColor3 = CREAM,
  Font = FONT,
  TextScaled = true,
  ZIndex = 53,
  Parent = levelPill,
})

local statusLbl = ui('TextLabel', {
  Name = 'Status',
  Size = UDim2.new(0.72, 0, 0.09, 0),
  Position = UDim2.fromScale(0, 0.60),
  BackgroundTransparency = 1,
  Text = 'Warming up the oven...',
  TextColor3 = CREAM,
  TextXAlignment = Enum.TextXAlignment.Left,
  Font = FONT,
  TextScaled = true,
  ZIndex = 52,
  Parent = loadCard,
})
local pctLbl = ui('TextLabel', {
  Name = 'Percent',
  Size = UDim2.new(0.26, 0, 0.09, 0),
  Position = UDim2.fromScale(0.74, 0.60),
  BackgroundTransparency = 1,
  Text = '0%',
  TextColor3 = GOLD,
  TextXAlignment = Enum.TextXAlignment.Right,
  Font = FONT,
  TextScaled = true,
  ZIndex = 52,
  Parent = loadCard,
})
local barBg = ui('Frame', {
  Name = 'BarBg',
  Size = UDim2.new(1, 0, 0.07, 0),
  Position = UDim2.fromScale(0, 0.71),
  BackgroundColor3 = BAR_BG,
  BorderSizePixel = 0,
  ClipsDescendants = true,
  ZIndex = 52,
  Parent = loadCard,
})
ui('UICorner', { CornerRadius = UDim.new(1, 0), Parent = barBg })
local barFill = ui('Frame', {
  Name = 'BarFill',
  Size = UDim2.fromScale(0.02, 1),
  BackgroundColor3 = GOLD,
  BorderSizePixel = 0,
  ZIndex = 53,
  Parent = barBg,
})
ui('UICorner', { CornerRadius = UDim.new(1, 0), Parent = barFill })
ui('UIGradient', {
  Color = ColorSequence.new({
    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 214, 140)),
    ColorSequenceKeypoint.new(1, Color3.fromRGB(232, 168, 88)),
  }),
  Parent = barFill,
})
local tipLbl = ui('TextLabel', {
  Name = 'Tip',
  Size = UDim2.new(1, 0, 0.09, 0),
  Position = UDim2.fromScale(0, 0.81),
  BackgroundTransparency = 1,
  Text = 'Tip: Take cakes out after 4s before they burn at 10s!',
  TextColor3 = Color3.fromRGB(220, 206, 188),
  Font = Enum.Font.GothamMedium,
  TextScaled = true,
  ZIndex = 52,
  Parent = loadCard,
})
local skipBtn = ui('TextButton', {
  Name = 'SkipButton',
  AnchorPoint = Vector2.new(0.5, 0),
  Position = UDim2.fromScale(0.5, 0.905),
  Size = UDim2.new(0.4, 0, 0.09, 0),
  BackgroundColor3 = Color3.fromRGB(78, 60, 48),
  Text = 'Skip',
  TextColor3 = CREAM,
  Font = FONT,
  TextScaled = true,
  Visible = false,
  ZIndex = 53,
  Parent = loadCard,
})
ui('UICorner', { CornerRadius = UDim.new(0, 10), Parent = skipBtn })
ui('UIStroke', { Color = GOLD, Thickness = 1.5, Parent = skipBtn })

ReplicatedFirst:RemoveDefaultLoadingScreen()

-- =========================================================================
-- Menu Camera, Controls & State Coordination
-- =========================================================================
local camConn = nil

local function setMovementEnabled(enabled)
  task.spawn(function()
    pcall(function()
      StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, enabled)
    end)
    pcall(function()
      local ps = player:WaitForChild('PlayerScripts', 5)
      local pm = ps and ps:WaitForChild('PlayerModule', 5)
      if pm then
        local controls = require(pm):GetControls()
        if enabled then controls:Enable() else controls:Disable() end
      end
    end)
  end)
end

local function startMenuCamera()
  if camConn then camConn:Disconnect() end
  local t0 = os.clock()
  camConn = RunService.RenderStepped:Connect(function()
    local cam = workspace.CurrentCamera
    if not cam then return end
    cam.CameraType = Enum.CameraType.Scriptable
    local t = os.clock() - t0
    local eye = Vector3.new(-2 + math.sin(t * 0.35) * 1.4, 10.5 + math.sin(t * 0.5) * 0.35, 4 + math.cos(t * 0.3) * 1.2)
    cam.CFrame = CFrame.lookAt(eye, Vector3.new(18.5, 6.8, 3))
  end)
end

local function stopMenuCamera()
  if camConn then
    camConn:Disconnect()
    camConn = nil
  end
  local cam = workspace.CurrentCamera
  if cam then
    cam.CameraType = Enum.CameraType.Custom
  end
end

local function applyCameraMode()
  if player:GetAttribute('InMainMenu') == true then
    player.CameraMode = Enum.CameraMode.Classic
    UserInputService.MouseBehavior = Enum.MouseBehavior.Default
    UserInputService.MouseIconEnabled = true
  else
    if player:GetAttribute('Setting_Camera') ~= 'Third Person' then
      player.CameraMode = Enum.CameraMode.LockFirstPerson
    else
      player.CameraMode = Enum.CameraMode.Classic
      UserInputService.MouseBehavior = Enum.MouseBehavior.Default
      UserInputService.MouseIconEnabled = true
    end
  end
end

player:GetAttributeChangedSignal('Setting_Camera'):Connect(function()
  syncCameraButton()
  applyCameraMode()
end)

-- Tell the server to pause the round while the menu is open.
local function reportPause(value)
  local remotes = ReplicatedStorage:FindFirstChild('BakeryRemotes')
    or ReplicatedStorage:WaitForChild('BakeryRemotes', 10)
  local ev = remotes and (remotes:FindFirstChild('SetPaused')
    or remotes:WaitForChild('SetPaused', 5))
  if ev then ev:FireServer(value) end
end

local function openMenu()
  menuFrame.Visible = true
  settingsModal.Visible = false
  howModal.Visible = false
  setMovementEnabled(false)
  applyCameraMode()
  startMenuCamera()
  task.spawn(reportPause, true)
end

local function closeMenu()
  stopMenuCamera()
  settingsModal.Visible = false
  howModal.Visible = false
  menuFrame.Visible = false
  setMovementEnabled(true)
  applyCameraMode()
end

player:GetAttributeChangedSignal('InMainMenu'):Connect(function()
  local paused = player:GetAttribute('InMainMenu') == true
  if paused then
    openMenu()
  else
    closeMenu()
  end
  task.spawn(reportPause, paused)
end)

local function requestStart()
  local remotes = ReplicatedStorage:FindFirstChild('BakeryRemotes')
    or ReplicatedStorage:WaitForChild('BakeryRemotes', 10)
  local start = remotes and (remotes:FindFirstChild('StartRound')
    or remotes:WaitForChild('StartRound', 5))
  if start then start:FireServer() end
end

playBtn.Activated:Connect(function()
  requestStart()
  player:SetAttribute('InMainMenu', false)
end)

-- Activate menu camera & lock immediately behind LoadingCover
openMenu()

-- =========================================================================
-- Asset Preload Pipeline (fades out LoadingCover only, revealing MainMenu)
-- =========================================================================
local startTime = os.clock()
local skipped = false
skipBtn.Activated:Connect(function()
  skipped = true
end)

local TIPS = {
  'Tip: Take cakes out after 4s before they burn at 10s!',
  'Tip: Serve while patience is above 50% for a +10 RM tip!',
  'Tip: Park wrong or extra cakes on the Holding Table!',
  'Tip: Vanilla cakes pay +30 RM base at the front window!',
}

local function setProgress(pct, msg)
  local clamped = math.clamp(pct, 0, 1)
  if msg then statusLbl.Text = msg end
  pctLbl.Text = math.floor(clamped * 100 + 0.5) .. '%'
  TweenService:Create(
    barFill,
    TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
    { Size = UDim2.fromScale(math.max(0.02, clamped), 1) }
  ):Play()
end

task.spawn(function()
  local tipIdx = 1
  while loadingCover.Visible and not skipped do
    if os.clock() - startTime >= 3.5 then
      skipBtn.Visible = true
    end
    task.wait(2.2)
    if not loadingCover.Visible or skipped then break end
    tipIdx = (tipIdx % #TIPS) + 1
    tipLbl.Text = TIPS[tipIdx]
  end
end)

setProgress(0.10, 'Opening the bakery...')
if not game:IsLoaded() then
  game.Loaded:Wait()
end
setProgress(0.25, 'Setting up the kitchen...')

local bakeryMap = workspace:FindFirstChild('BakeryMap') or workspace:WaitForChild('BakeryMap', 8)

local function refreshLevelCard()
  local lvl = (bakeryMap and bakeryMap:GetAttribute('Level')) or '1-1'
  local goal = (bakeryMap and bakeryMap:GetAttribute('LevelGoal')) or 5
  levelLbl.Text = 'LEVEL ' .. lvl .. '  ·  SERVE ' .. goal .. ' CAKES'
  local sub = plaque:FindFirstChild('Subtitle')
  if sub then sub.Text = 'Level ' .. lvl .. ' · Serve ' .. goal .. ' cakes' end
end
refreshLevelCard()
-- Keep the menu card in step when the server moves to the next level.
if bakeryMap then
  bakeryMap:GetAttributeChangedSignal('Level'):Connect(refreshLevelCard)
  bakeryMap:GetAttributeChangedSignal('LevelGoal'):Connect(refreshLevelCard)
end
setProgress(0.38, 'Checking ingredients...')
if not player.Character and not skipped then
  local deadline = os.clock() + 5
  while not player.Character and not skipped and os.clock() < deadline do
    task.wait(0.1)
  end
end
setProgress(0.50, 'Preheating the oven...')

local assets = {}
for _, inst in ipairs(Lighting:GetChildren()) do
  if inst:IsA('Sky') or inst:IsA('Atmosphere') then
    table.insert(assets, inst)
  end
end
if bakeryMap then
  table.insert(assets, bakeryMap)
  for _, d in ipairs(bakeryMap:GetDescendants()) do
    if d:IsA('Sound') or d:IsA('Decal') or d:IsA('Texture')
      or d:IsA('MeshPart') or d:IsA('SpecialMesh') or d:IsA('ParticleEmitter') then
      table.insert(assets, d)
    end
  end
end

local preloadDeadline = os.clock() + 6
local total = #assets
if total > 0 and not skipped then
  local batchSize = 15
  for idx = 1, total, batchSize do
    if skipped or os.clock() >= preloadDeadline then break end
    local chunk = {}
    for j = idx, math.min(idx + batchSize - 1, total) do
      table.insert(chunk, assets[j])
    end
    pcall(function()
      ContentProvider:PreloadAsync(chunk)
    end)
    local frac = math.min(idx + batchSize - 1, total) / total
    setProgress(0.50 + frac * 0.45, 'Decorating display cases...')
  end
end

while not skipped and (os.clock() - startTime) < 1.5 do
  task.wait(0.05)
end
setProgress(1.0, 'Ready!')
if not skipped then task.wait(0.25) end

-- Re-apply SFX volume now that BakeryMap is fully present
applySfx()

local fadeInfo = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
TweenService:Create(loadingCover, fadeInfo, { BackgroundTransparency = 1 }):Play()
for _, desc in ipairs(loadingCover:GetDescendants()) do
  if desc:IsA('Frame') then
    TweenService:Create(desc, fadeInfo, { BackgroundTransparency = 1 }):Play()
  elseif desc:IsA('TextLabel') or desc:IsA('TextButton') then
    TweenService:Create(desc, fadeInfo, { TextTransparency = 1, BackgroundTransparency = 1 }):Play()
  elseif desc:IsA('UIStroke') then
    TweenService:Create(desc, fadeInfo, { Transparency = 1 }):Play()
  end
end
task.wait(0.46)
loadingCover.Visible = false
