-- LeaderboardManager: creates leaderstats / RM for every player.
local Players = game:GetService('Players')

local function setup(player)
  if player:FindFirstChild('leaderstats') then return end
  local stats = Instance.new('Folder')
  stats.Name = 'leaderstats'
  local rm = Instance.new('IntValue')
  rm.Name = 'RM'
  rm.Value = 0
  rm.Parent = stats
  stats.Parent = player
end

Players.PlayerAdded:Connect(setup)
for _, p in ipairs(Players:GetPlayers()) do setup(p) end
