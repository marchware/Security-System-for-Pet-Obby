local rs = game:GetService("ReplicatedStorage")
local perStageReward = 25

local Players = game:GetService("Players")
local ServerScriptService = game:GetService("ServerScriptService")

local DataStore2 = require(rs.Module.DataStore2)
DataStore2.Combine("DATA", "coins")

local CURRENT_WORLD = rs.Info.CurrentWorld.Value

-- sanity checks
local lastStageTimes = {}
local hasSameTime = {}
local lastTimeBetween = {}

rs.RemoteEvents.giveCoins.OnServerEvent:Connect(function(player, amount)
	local coinStore = DataStore2("coins", player)
	local multiplier = 1
	if player:GetAttribute("isVIP") then
		multiplier += .5
	end
	local finalAmount = math.round(amount * multiplier)
	if player:GetAttribute("hasDoubleCoins") then
		finalAmount *= 2
	end
	rs.RemoteEvents.cashNotification:FireClient(player, finalAmount)
	coinStore:Increment(finalAmount)
	player.leaderstats.Coins.Value = coinStore:Get(0)
end)

rs.RemoteEvents.stageUpdate.OnServerEvent:Connect(function(player, value)
	local coinStore = DataStore2("coins", player)
	
	if not lastStageTimes[player.Name] then
		lastStageTimes[player.Name] = 0
	end
	if os.clock() - lastStageTimes[player.Name] <= .15 then
		if player:GetAttribute("Safe") == true then
			return
		end
		player:Kick("ruh oh (1)")
	end
	if player:GetAttribute("Safe") == true then
		player:SetAttribute("Safe", false)
	end
	if not hasSameTime[player.Name] then
		hasSameTime[player.Name] = 0
	end
	
	if not lastTimeBetween[player.Name] then
		lastTimeBetween[player.Name] = 0
	end
	
	if os.clock() - lastStageTimes[player.Name] == lastTimeBetween[player.Name] then
		hasSameTime[player.Name] += 1
	else
		hasSameTime[player.Name] = 0
	end
	
	if hasSameTime[player.Name] == 3 then
		player:Kick("ruh oh (3)")
	end
	
	lastStageTimes[player.Name] = os.clock()
	lastTimeBetween[player.Name] = os.clock() - lastStageTimes[player.Name]
	
	if (player.leaderstats.Stage.Value - value) <= -5 then
		player:Kick("ruh oh (4)")
	end
	
	player.leaderstats.Stage.Value = value
	if player.hidden.HighestStage.Value < value then
		player.hidden.HighestStage.Value = value
		if value == 1 then
			player:SetAttribute("WorldTimerStart", os.time())

		elseif value == rs.Info.TotalStages.Value + 1 then
			local startTime = player:GetAttribute("WorldTimerStart") or os.time()
			local timePassed = os.time() - startTime
			player:SetAttribute("WorldTimerStart", nil)
			local BestTimeStore = DataStore2("bestTime", player)
			local currentBest = BestTimeStore:Get(10^30)
			if timePassed < currentBest then
				BestTimeStore:Set(timePassed)
			end

			local formattedTime = string.format("%d:%02d", math.floor(timePassed / 60), timePassed % 60)
			player.PlayerGui.GameGUI.Frame.NotificationHandler.serverErrorWrite:FireClient(
				player,
				"You finished world " .. CURRENT_WORLD .. " in " .. formattedTime .. "!",
				Color3.new(0, 1, 0)
			)
			
			ServerScriptService.Data.MainStatsSave.GiveWin:Fire(player)
			rs.SpecialFX.TriggerConfetti:FireClient(player)
			rs.RemoteEvents.teleportWorld:FireClient(player)

			if player.hidden.WorldsFinished.Value < CURRENT_WORLD then
				task.wait(2)
				player.hidden.WorldsFinished.Value += 1
				player.PlayerGui.GameGUI.Frame.NotificationHandler.serverErrorWrite:FireClient(
					player,
					"You unlocked world " .. CURRENT_WORLD + 1 .. "!",
					Color3.new(0, 1, 0)
				)
			end
		end

		local multiplier = 1
		if player:GetAttribute("isVIP") then
			multiplier += .5
		end
		local finalAmount = perStageReward * multiplier
		if player:GetAttribute("hasDoubleCoins") then
			finalAmount *= 2
		end
		rs.RemoteEvents.cashNotification:FireClient(player, finalAmount)
		coinStore:Increment(finalAmount)
		player.leaderstats.Coins.Value = coinStore:Get(0)
	end
end)

script.CoinTake.Event:Connect(function(player, finalAmount)
	local coinStore = DataStore2("coins", player)
	coinStore:Increment(finalAmount)

	local leaderstats = player:FindFirstChild("leaderstats")
	if leaderstats then
		local coins = leaderstats:FindFirstChild("Coins")
		if coins then
			coins.Value = coinStore:Get(0)
		else
			warn("Coins not found in leaderstats for player:", player.Name)
		end
	else
		warn("leaderstats not found for player:", player.Name)
	end
end)


rs.BindableEvents.stageUpdateServer.Event:Connect(function(player, value)
	local coinStore = DataStore2("coins", player)
	player.leaderstats.Stage.Value = value
	if player.hidden.HighestStage.Value < value then
		player.hidden.HighestStage.Value = value
		local multiplier = 1
		if player:GetAttribute("isVIP") then
			multiplier += .25
		end
		if player:GetAttribute("isMVP") then
			multiplier += .5
		end
		local finalAmount = perStageReward * multiplier
		if player:GetAttribute("hasDoubleCoins") then
			finalAmount *= 2
		end
		rs.RemoteEvents.cashNotification:FireClient(player, finalAmount)
		coinStore:Increment(finalAmount)
		player.leaderstats.Coins.Value = coinStore:Get(0)
	end
end)
