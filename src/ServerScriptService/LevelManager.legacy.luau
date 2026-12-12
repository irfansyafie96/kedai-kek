-- LevelManager: owns the level chain for Bakery 1 and the round gate.
-- A level starts only when a player asks for it, so no customer walks up
-- while the loading screen is still on screen.
local Players = game:GetService('Players')
local ReplicatedStorage = game:GetService('ReplicatedStorage')

local map = workspace:WaitForChild('BakeryMap')

local LEVELS = {
	['1-1'] = { goal = 5, patience = 35, spawn = 8, max = 3, next = '1-2' },
	['1-2'] = { goal = 8, patience = 32, spawn = 7, max = 3, next = '1-3' },
	['1-3'] = { goal = 12, patience = 28, spawn = 6, max = 4, next = nil },
}
local FIRST_LEVEL = '1-1'
local MAX_FAILS = 3
local RESULT_HOLD = 6

local remotes = ReplicatedStorage:FindFirstChild('BakeryRemotes')
if not remotes then
	remotes = Instance.new('Folder')
	remotes.Name = 'BakeryRemotes'
	remotes.Parent = ReplicatedStorage
end
local startRound = remotes:FindFirstChild('StartRound')
if not startRound then
	startRound = Instance.new('RemoteEvent')
	startRound.Name = 'StartRound'
	startRound.Parent = remotes
end

-- A saved place must never start with a live round.
map:SetAttribute('RoundActive', false)

local function data(id)
	return LEVELS[id] or LEVELS[FIRST_LEVEL]
end

local function set(key, value)
	map:SetAttribute(key, value)
end

local function applyLevel(id)
	local d = data(id)
	set('Level', id)
	set('LevelGoal', d.goal)
	set('LevelPatience', d.patience)
	set('LevelSpawn', d.spawn)
	set('LevelMax', d.max)
	set('LevelHasNext', d.next ~= nil)
end

local function clearCustomers()
	local folder = workspace:FindFirstChild('Customers')
	if not folder then return end
	for _, m in ipairs(folder:GetChildren()) do
		m:Destroy()
	end
end

local function clearHands()
	for _, player in ipairs(Players:GetPlayers()) do
		for _, container in ipairs({ player.Character, player:FindFirstChildOfClass('Backpack') }) do
			if container then
				for _, item in ipairs(container:GetChildren()) do
					if item:IsA('Tool') and item:GetAttribute('Stage') ~= nil then
						item:Destroy()
					end
				end
			end
		end
	end
end

local function resetOven()
	local stations = map:FindFirstChild('Stations')
	local oven = stations and stations:FindFirstChild('Oven')
	local body = oven and oven:FindFirstChild('Body')
	if body then
		body:SetAttribute('IsOccupied', false)
		body:SetAttribute('Stage', 'Empty')
		body:SetAttribute('BakeStart', 0)
	end
end

local function startLevel(id)
	if map:GetAttribute('RoundActive') == true then return end
	applyLevel(id)
	set('LevelPlayed', id)
	set('LevelServed', 0)
	set('LevelFailed', 0)
	set('LevelStars', 0)
	set('LevelResult', '')
	set('LevelResultText', '')
	clearCustomers()
	clearHands()
	resetOven()
	task.wait(0.2)
	set('RoundActive', true)
end

local function finishLevel(win)
	if map:GetAttribute('RoundActive') ~= true then return end
	set('RoundActive', false)
	local id = map:GetAttribute('LevelPlayed') or FIRST_LEVEL
	local fails = map:GetAttribute('LevelFailed') or 0
	if win then
		local stars = 1
		if fails == 0 then stars = 3 elseif fails == 1 then stars = 2 end
		set('LevelStars', stars)
		set('LevelResult', 'Win')
		set('LevelResultText', 'Level ' .. id .. ' complete!')
		local nxt = data(id).next
		if nxt then set('Level', nxt) end
	else
		set('LevelStars', 0)
		set('LevelResult', 'Lose')
		set('LevelResultText', 'Level ' .. id .. ' failed. Try again!')
	end
	task.delay(RESULT_HOLD, clearCustomers)
end

startRound.OnServerEvent:Connect(function(player)
	if not player:IsDescendantOf(Players) then return end
	if map:GetAttribute('RoundActive') == true then return end
	local id = map:GetAttribute('Level') or FIRST_LEVEL
	if not LEVELS[id] then id = FIRST_LEVEL end
	startLevel(id)
end)

task.spawn(function()
	while true do
		task.wait(0.25)
		if map:GetAttribute('RoundActive') == true then
			local goal = map:GetAttribute('LevelGoal') or 5
			local served = map:GetAttribute('LevelServed') or 0
			local fails = map:GetAttribute('LevelFailed') or 0
			if served >= goal then
				finishLevel(true)
			elseif fails >= MAX_FAILS then
				finishLevel(false)
			end
		end
	end
end)
