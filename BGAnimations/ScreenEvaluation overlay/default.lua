local t = Def.ActorFrame{}

if ShowStandardDecoration("StyleIcon") then
	t[#t+1] = loadfile(THEME:GetPathG(Var "LoadingScreen", "StyleIcon"))() .. {
		InitCommand=function(self)
			self:name("StyleIcon")
			ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
		end
	}
end
if ShowStandardDecoration("StageDisplay") then
	t[#t+1] = loadfile(THEME:GetPathG(Var "LoadingScreen", "StageDisplay"))() .. {
		InitCommand=function(self)
			self:name("StageDisplay")
			ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
		end
	}
end

local shiftHeld = { [PLAYER_1] = false, [PLAYER_2] = false }
local submitted = { [PLAYER_1] = false, [PLAYER_2] = false }
local message = { [PLAYER_1] = nil, [PLAYER_2] = nil }
local leaderboard = { [PLAYER_1] = getenv("SetScoreFA"..pname(PLAYER_1)) and 2 or 1, [PLAYER_2] = getenv("SetScoreFA"..pname(PLAYER_2)) and 2 or 1 }
--local additional = { [PLAYER_1] = nil, [PLAYER_2] = nil }
local KEY = { [PLAYER_1] = nil, [PLAYER_2] = nil }
local GSH = { [PLAYER_1] = nil, [PLAYER_2] = nil }
local direction = { [PLAYER_1] = 1, [PLAYER_2] = 1 }
local keyboardEnabled = ThemePrefs.Get("KeyboardEnabled")

local GSold = { [PLAYER_1] = nil, [PLAYER_2] = nil }
local GSnew = { [PLAYER_1] = nil, [PLAYER_2] = nil }
local EXold = { [PLAYER_1] = nil, [PLAYER_2] = nil }
local EXnew = { [PLAYER_1] = nil, [PLAYER_2] = nil }
local RPGold = { [PLAYER_1] = nil, [PLAYER_2] = nil }
local RPGnew = { [PLAYER_1] = nil, [PLAYER_2] = nil }
local ITLold = { [PLAYER_1] = nil, [PLAYER_2] = nil }
local ITLnew = { [PLAYER_1] = nil, [PLAYER_2] = nil }

if ThemePrefs.Get("EnableGrooveStats") or isStepManiaYOnline() then
	local song = GAMESTATE:GetCurrentSong()
	if song then
		for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
			local steps = GAMESTATE:GetCurrentSteps(pn)
			if steps then
				local filename = steps:GetFilename()
				local filetype = filename:match("[^.]+$"):lower()
				if filetype == "sm" or filetype == "ssc" or filetype == "edit" then
					GSH[pn] = LoadFromCache(song,steps,"GrooveStatsHash")
					if isStepManiaYOnline(pn) then
						SMYCache[GSH[pn]] = nil
						EXCache[GSH[pn]] = nil
					end
				else
					GSH[pn] = ""
				end
			end
		end
	end
end

local InputHandler = function(event)
	if ThemePrefs.Get("EnableGrooveStats") or isOutFoxOnline() or isStepManiaYOnline() then
		if keyboardEnabled then
			if string.find(event.DeviceInput.button,"shift") then
				local pn = string.find(event.DeviceInput.button,"left") and PLAYER_1 or PLAYER_2
				if GAMESTATE:IsHumanPlayer(pn) and ((GS and GS.IsConnected) or isOutFoxOnline() or isStepManiaYOnline(pn)) then
					if event.type == "InputEventType_FirstPress" then
						if isOutFoxOnline() or isGrooveStats(pn) or isStepManiaYOnline(pn) then
							if not shiftHeld[pn] then MESSAGEMAN:Broadcast("OnlineOpened"..pname(pn)) end
							shiftHeld[pn] = true
						else
							if isStepMania(20160400) then SCREENMAN:PlayInvalidSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"invalid")) end
						end
					elseif event.type == "InputEventType_Release" then
						if shiftHeld[pn] then MESSAGEMAN:Broadcast("OnlineClosed"..pname(pn)) end
						shiftHeld[pn] = false
					end
				end
			end
			if string.find(event.DeviceInput.button,"ctrl") then
				local pn = string.find(event.DeviceInput.button,"left") and PLAYER_1 or PLAYER_2
				if GAMESTATE:IsHumanPlayer(pn) and ((GS and GS.IsConnected) or isOutFoxOnline() or isStepManiaYOnline(pn)) and shiftHeld[pn] then
					if event.type == "InputEventType_FirstPress" then
						if isOutFoxOnline() then elseif isStepManiaYOnline(pn) then
							leaderboard[pn] = leaderboard[pn] < 2 and leaderboard[pn] + 1 or 1
						else
							leaderboard[pn] = leaderboard[pn] < 4 and leaderboard[pn] + 1 or 1
						end
						MESSAGEMAN:Broadcast("OnlineOpened"..pname(pn))
					end
				end
			end
		else
			if event.GameButton == "Select" then
				if GAMESTATE:IsHumanPlayer(event.PlayerNumber) and ((GS and GS.IsConnected) or isOutFoxOnline() or isStepManiaYOnline(event.PlayerNumber)) then
					if event.type == "InputEventType_FirstPress" then
						if isOutFoxOnline() or isGrooveStats(event.PlayerNumber) or isStepManiaYOnline(event.PlayerNumber) then
							if not shiftHeld[event.PlayerNumber] then MESSAGEMAN:Broadcast("OnlineOpened"..pname(event.PlayerNumber)) end
							shiftHeld[event.PlayerNumber] = true
						end
					elseif event.type == "InputEventType_Release" then
						if shiftHeld[event.PlayerNumber] then MESSAGEMAN:Broadcast("OnlineClosed"..pname(event.PlayerNumber)) end
						shiftHeld[event.PlayerNumber] = false
					end
				end
			elseif event.GameButton == "MenuLeft" or event.GameButton == "MenuRight" then
				if GAMESTATE:IsHumanPlayer(event.PlayerNumber) and ((GS and GS.IsConnected) or isOutFoxOnline() or isStepManiaYOnline(event.PlayerNumber)) and shiftHeld[event.PlayerNumber] then
					if shiftHeld[event.PlayerNumber] and event.type == "InputEventType_FirstPress" then
						if isOutFoxOnline() then elseif isStepManiaYOnline(event.PlayerNumber) then
							leaderboard[event.PlayerNumber] = leaderboard[event.PlayerNumber] < 2 and leaderboard[event.PlayerNumber] + 1 or 1
						else
							direction[event.PlayerNumber] = event.GameButton == "MenuLeft" and -1 or 1
							if direction[event.PlayerNumber] > 0 then
								leaderboard[event.PlayerNumber] = leaderboard[event.PlayerNumber] < 4 and leaderboard[event.PlayerNumber] + 1 or 1
							else
								leaderboard[event.PlayerNumber] = leaderboard[event.PlayerNumber] > 1 and leaderboard[event.PlayerNumber] - 1 or 4
							end
						end
						MESSAGEMAN:Broadcast("OnlineOpened"..pname(event.PlayerNumber))
					end
				end
			end
		end
	end
end

local function CreateCommentString(player)
	local pss = STATSMAN:GetCurStageStats():GetPlayerStageStats(player)
	local comment = ""

	local rate = GAMESTATE:GetSongOptionsObject("ModsLevel_Preferred"):MusicRate()
	if rate ~= 1 then comment = addToOutput(comment,("%gx Rate"):format(rate),", ") end

	local suffixes = {"w", "e", "g", "d", "wo", "m"}
	for i=2, 6 do
		local tns = i == 6 and "TapNoteScore_Miss" or "TapNoteScore_W"..i
		local number = pss:GetTapNoteScores(tns)
		if number ~= 0 then comment = addToOutput(comment,number..suffixes[i],", ") end
	end

	local timingWindowOption = "No "
	local tWOadd = ""

	local playeroptions = GAMESTATE:GetPlayerState(player):GetPlayerOptions("ModsLevel_Preferred")
	local windows = {true,true,true,true,true}
	local windows_Short = {"Fan","Exc","Gre","Dec","WO"}
	local disabledWindows = playeroptions:GetDisabledTimingWindows()
	for w in ivalues(disabledWindows) do windows[tonumber(ToEnumShortString(w):sub(-1))] = false end
	for w,window in ipairs(windows) do
		if not window then tWOadd = addToOutput(tWOadd,windows_Short[w],"/") end
	end

	timingWindowOption = timingWindowOption..tWOadd

	if string.len(timingWindowOption) > 3 then comment = addToOutput(comment,timingWindowOption,", ") end

	local cmod = playeroptions:CMod()
	if cmod ~= nil then comment = addToOutput(comment,"C"..tostring(cmod),", ") end

	return comment
end

local function processData(pn,data)
	local hash = data["chartHash"]
	if hash then
		for i=1,#(GSCache[hash] or {}) do if GSCache[hash][i]["isSelf"] then GSold[pn] = GSCache[hash][i]["rank"] end end
		GSCache[hash] = data["gsLeaderboard"]
		for i=1,#(GSCache[hash] or {}) do if GSCache[hash][i]["isSelf"] then GSnew[pn] = GSCache[hash][i]["rank"] end end
		GSCaching[hash] = false
		if data["exLeaderboard"] then
			for i=1,#(EXCache[hash] or {}) do if EXCache[hash][i]["isSelf"] then EXold[pn] = EXCache[hash][i]["rank"] end end
			EXCache[hash] = data["exLeaderboard"]
			for i=1,#(EXCache[hash] or {}) do if EXCache[hash][i]["isSelf"] then EXnew[pn] = EXCache[hash][i]["rank"] end end
		end
		if data["rpg"] or data["itl"] then
			if data["rpg"] and data["rpg"]["rpgLeaderboard"] then
				for i=1,#(RPGCache[hash] or {}) do if RPGCache[hash][i]["isSelf"] then RPGold[pn] = RPGCache[hash][i]["rank"] end end
				RPGCache[hash] = data["rpg"]["rpgLeaderboard"]
				for i=1,#(RPGCache[hash] or {}) do if RPGCache[hash][i]["isSelf"] then RPGnew[pn] = RPGCache[hash][i]["rank"] end end
			end
			if data["itl"] and data["itl"]["itlLeaderboard"] then
				for i=1,#(ITLCache[hash] or {}) do if ITLCache[hash][i]["isSelf"] then ITLold[pn] = ITLCache[hash][i]["rank"] end end
				ITLCache[hash] = data["itl"]["itlLeaderboard"]
				for i=1,#(ITLCache[hash] or {}) do if ITLCache[hash][i]["isSelf"] then ITLnew[pn] = ITLCache[hash][i]["rank"] end end
			end
			if data["rpg"] and data["itl"] then
				SCREENMAN:SystemMessage("RPG & ITL NOT FULLY SUPPORTED!")
			elseif data["rpg"] then
				SCREENMAN:SystemMessage("RPG FULLY NOT SUPPORTED!")
			elseif data["itl"] then
				SCREENMAN:SystemMessage("ITL FULLY NOT SUPPORTED!")
			end
		end
		local output = ""
		if GSnew[pn] then if GSold[pn] and GSold[pn]~=GSnew[pn] then output = addToOutput(output,"GrooveStats #"..GSold[pn].." -> #"..GSnew[pn],"::") else output = addToOutput(output,"GrooveStats #"..GSnew[pn],"::") end end
		if EXnew[pn] then if EXold[pn] and EXold[pn]~=EXnew[pn] then output = addToOutput(output,"GrooveStats EX #"..EXold[pn].." -> #"..EXnew[pn],"::") else output = addToOutput(output,"GrooveStats EX #"..EXnew[pn],"::") end end
		if RPGnew[pn] then if RPGold[pn] and RPGold[pn]~=RPGnew[pn] then output = addToOutput(output,"Stamina RPG #"..RPGold[pn].." -> #"..RPGnew[pn],"::") else output = addToOutput(output,"Stamina RPG #"..RPGnew[pn],"::") end end
		if ITLnew[pn] then if ITLold[pn] and ITLold[pn]~=ITLnew[pn] then output = addToOutput(output,"International Timing League #"..ITLold[pn].." -> #"..ITLnew[pn],"::") else output = addToOutput(output,"International Timing League #"..ITLnew[pn],"::") end end
		MESSAGEMAN:Broadcast("GrooveStatsRecord"..pname(pn),{Text=output})
	end
end

local function AutoSubmitRequestProcessor_SM(res)
	if (res ~= nil) and res["status"] == "success" then
		local data = res["data"]
		for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
			local playerStr = "player"..pn:sub(-1)
			if data and data[playerStr] then
				if GSH[pn] == data[playerStr]["chartHash"] then
					processData(pn,data[playerStr])
				end
			end
		end
		for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
			if GS[pn].ApiKey ~= "" then
				submitted[pn] = true
				local add = keyboardEnabled and "Hold "..(pn == PLAYER_1 and "Left" or "Right").." Shift for Leaderboard\nPress "..(pn == PLAYER_1 and "Left" or "Right").." CTRL to switch Leaderboards" or "Hold &SELECT; for Leaderboard\nPress &MENULEFT;/&MENURIGHT; to switch Leaderboards"
				MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "Submit Successful!\n"..add})
			end
		end
	else
		for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
			if GS[pn].ApiKey ~= "" then
				local add = keyboardEnabled and "Hold "..(pn == PLAYER_1 and "Left" or "Right").." Shift for QR Code" or "Hold &SELECT; for QR Code"
				MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "Submit Failed!\n"..add})
			end
		end
	end
end

local function AutoSubmitRequestProcessor(res)
	if res.error or res.statusCode ~= 200 then
		local error = res.error and ToEnumShortString(res.error) or nil
		for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
			if GS[pn].ApiKey ~= "" then
				if error == "Timeout" then
					MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "Time Out!\nHold "..(pn == PLAYER_1 and "Left" or "Right").." Shift for QR Code"})
				elseif error or (res.statusCode ~= nil and res.statusCode ~= 200) then
					local add = keyboardEnabled and "Hold "..(pn == PLAYER_1 and "Left" or "Right").." Shift for QR Code" or "Hold &SELECT; for QR Code"
					MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "Submit Failed!\n"..add})
				end
			end
		end
		return
	end

	local data = JsonDecode(res.body)
	for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
		local playerStr = "player"..pn:sub(-1)

		if data and data[playerStr] then
			if GSH[pn] == data[playerStr]["chartHash"] then
				processData(pn,data[playerStr])
			end
		end
		if GS[pn].ApiKey ~= "" then
			submitted[pn] = true
			local add = keyboardEnabled and "Hold "..(pn == PLAYER_1 and "Left" or "Right").." Shift for Leaderboard\nPress "..(pn == PLAYER_1 and "Left" or "Right").." CTRL to switch Leaderboards" or "Hold &SELECT; for Leaderboard\nPress &MENULEFT;/&MENURIGHT; to switch Leaderboards"
			MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "Submit Successful!\n"..add})
		end
	end
end

local AutoSubmit = isITGmania() and RequestResponseActor()..{
	OnCommand=function(self)
		if not GS.IsConnected then return end
		if not IsServiceAllowed(GS.AutoSubmit) then
			for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
				MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "Auto-Submitting Disabled!"})
			end
			return
		end
		local sendRequest = false
		local headers = {}
		local query = { maxLeaderboardResults=10 }
		local body = {}

		local rate = tonumber(string.format("%.0f", GAMESTATE:GetSongOptionsObject("ModsLevel_Preferred"):MusicRate() * 100))
		for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
			local checks, valid = ValidForGrooveStats(pn,true)
			local stats = STATSMAN:GetCurStageStats():GetPlayerStageStats(pn)

			if valid and not stats:GetFailed() and GS[pn].IsPadPlayer then
				local percentDP = stats:GetPercentDancePoints()
				local score = tonumber(("%.0f"):format(percentDP * 10000))
				local profileName = ""

				if PROFILEMAN:IsPersistentProfile(pn) and PROFILEMAN:GetProfile(pn) then profileName = PROFILEMAN:GetProfile(pn):GetDisplayName() end
				if GS[pn].ApiKey ~= "" and GSH[pn] and GSH[pn] ~= "" then
					local faplus = getenv("SetScoreFA"..pname(pn))
					local po = GAMESTATE:GetPlayerState(pn):GetPlayerOptions("ModsLevel_Preferred")

					query["chartHashP"..pn:sub(-1)] = GSH[pn]
					headers["x-api-key-player-"..pn:sub(-1)] = GS[pn].ApiKey
					body["player"..pn:sub(-1)] = {
						rate=rate,
						score=score,
						judgmentCounts=GetJudgmentCounts(pn),
						rescoreCounts={
							["fantasticPlus"] = 0,
							["fantastic"] = 0,
							["excellent"] = 0,
							["great"] = 0,
							["decent"] = 0,
							["wayOff"] = 0
						},
						usedCmod=(GAMESTATE:GetPlayerState(pn):GetPlayerOptions("ModsLevel_Preferred"):CMod() ~= nil),
						comment=CreateCommentString(pn),
					}
					sendRequest = true
					MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "Submitting..."})
				end
			else
				if not valid then
					local add = ""
					for i,error in pairs(checks) do
						if not error then
							add = addToOutput(add,THEME:GetString("ScreenEvaluation","QRInvalidScore"..i),"\n")
						end
					end
					MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "GrooveStats Not Valid!\n"..add})
				elseif stats:GetFailed() then
					MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "GrooveStats Not Valid!\nSong Failed!"})
				elseif not GS[pn].IsPadPlayer then
					MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "GrooveStats Not Valid!\nNo Pad!"})
				end
			end
		end

		if sendRequest then
			self:playcommand("MakeGrooveStatsRequest", {
				endpoint="?action=scoreSubmit&"..NETWORK:EncodeQueryParameters(query),
				method="POST",
				headers=headers,
				body=JsonEncode(body),
				timeout=30,
				callback=AutoSubmitRequestProcessor
			})
		end
	end
} or RequestResponseActor_SM("AutoSubmit", 10)..{
	OnCommand=function(self)
		if not GS.IsConnected then return end
		if not GS.Launcher then
			for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
				MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "Auto-Submitting Disabled!\nHold "..(pn == PLAYER_1 and "Left" or "Right").." Shift for QR Code"})
			end
			return
		elseif not IsServiceAllowed(GS.AutoSubmit) then
			for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
				MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "Auto-Submitting Disabled!\nHold "..(pn == PLAYER_1 and "Left" or "Right").." Shift for QR Code"})
			end
			return
		end
		local sendRequest = false
		local data = {
			action="groovestats/score-submit",
			maxLeaderboardResults=10,
		}

		local rate = tonumber(string.format("%.0f", GAMESTATE:GetSongOptionsObject("ModsLevel_Preferred"):MusicRate() * 100))
		for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
			local checks, valid = ValidForGrooveStats(pn,true)
			local stats = STATSMAN:GetCurStageStats():GetPlayerStageStats(pn)

			if valid and not stats:GetFailed() and GS[pn].IsPadPlayer then
				local po = GAMESTATE:GetPlayerState(pn):GetPlayerOptions("ModsLevel_Preferred")
				local usedCmod = (GAMESTATE:GetPlayerState(pn):GetPlayerOptions("ModsLevel_Preferred"):CMod() ~= nil)
				local judgmentCounts = GetJudgmentCounts(pn)
				local percentDP = stats:GetPercentDancePoints()
				local score = tonumber(("%.0f"):format(percentDP * 10000))
				local profileName = ""
				if PROFILEMAN:IsPersistentProfile(pn) and PROFILEMAN:GetProfile(pn) then profileName = PROFILEMAN:GetProfile(pn):GetDisplayName() end

				if GS[pn].ApiKey ~= "" and GSH[pn] and GSH[pn] ~= "" then
					data["player"..pn:sub(-1)] = {
						chartHash=GSH[pn],
						apiKey=GS[pn].ApiKey,
						rate=rate,
						score=score,
						comment=CreateCommentString(pn),
						profileName=profileName,
						usedCmod=usedCmod,
						judgmentCounts=judgmentCounts
					}
					sendRequest = true
					MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "Submitting..."})
				end
			else
				if not valid then
					local add = ""
					for i,error in pairs(checks) do
						if not error then
							add = addToOutput(add,THEME:GetString("ScreenEvaluation","QRInvalidScore"..i),"\n")
						end
					end
					MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "GrooveStats Not Valid!\n"..add})
				elseif stats:GetFailed() then
					MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "GrooveStats Not Valid!\nSong Failed!"})
				elseif not GS[pn].IsPadPlayer then
					MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "GrooveStats Not Valid!\nNo Pad!"})
				end
			end
		end

		if sendRequest then
			MESSAGEMAN:Broadcast("AutoSubmit", {
				data=data,
				callback=AutoSubmitRequestProcessor_SM
			})
		end
	end
}

local ONLINE = Def.ActorFrame{}

if ThemePrefs.Get("EnableGrooveStats") or isOutFoxOnline() or isStepManiaYOnline() then
	ONLINE = Def.ActorFrame{
		OnCommand=function() SCREENMAN:GetTopScreen():AddInputCallback(InputHandler) end,
		OffCommand=function() SCREENMAN:GetTopScreen():RemoveInputCallback(InputHandler) end
	}
	for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
		local multi = pn==PLAYER_1 and 1 or -1
		local add = pn==PLAYER_1 and 0 or SCREEN_CENTER_X
		ONLINE[#ONLINE+1] = Def.ActorFrame{
			Name="Online"..pname(pn),
			Def.ActorFrame{
				Name="Main"..pname(pn),
				InitCommand=function(self) self:x(SCREEN_CENTER_X-(210*WideScreenDiff()*multi)):y(SCREEN_CENTER_Y-66*WideScreenDiff()):zoom(2/3*WideScreenDiff()):addx(-SCREEN_CENTER_X*multi) end,
				["OnlineOpened"..pname(pn).."MessageCommand"]=function(self) self:stoptweening():stopeffect():decelerate(0.1):x(add+210*WideScreenDiff()) end,
				["OnlineClosed"..pname(pn).."MessageCommand"]=function(self) self:stoptweening():stopeffect():accelerate(0.1):x(add+210*WideScreenDiff()-SCREEN_CENTER_X*multi) end,
				Def.ActorFrame{
					Name="Unsubmitted",
					Condition=GAMESTATE:IsHumanPlayer(pn) and (isGrooveStats(pn) or isOutFoxOnline() or isStepManiaYOnline(pn)),
					Def.Sprite { Texture="main" },
					Def.ActorFrame{
						Name="QR",
						["OnlineOpened"..pname(pn).."MessageCommand"]=function(self) self:visible(not submitted[pn]) end,
						LoadActor( THEME:GetPathB("ScreenEvaluation", "overlay/QRCode") , {LoadActor(THEME:GetPathB("ScreenEvaluation", "overlay/GrooveStatsURL"), pn), 168, pn} )..{ InitCommand=function(self) self:xy(-84,-84) end },
						LoadActor("x")..{
							Name="X",
							InitCommand=function(self)
								local _, allChecksValid = ValidForGrooveStats(pn,true)
								self:visible(not allChecksValid)
							end
						}
					}
				},
				Def.BitmapText {
					File="Common Normal",
					Name="OnlineLeaderboard",
					InitCommand=function(self) self:zoom(0.75):vertspacing(-1):maxwidth(325):maxheight(325) end,
					["Submit"..pname(pn).."MessageCommand"]=function(self,param) self:visible(false) end,
					["OnlineOpened"..pname(pn).."MessageCommand"]=function(self) if submitted[pn] then self:playcommand("On") end self:visible(submitted[pn]) end,
					OnCommand=function(self)
						local output = ""
						local coloring = {}
						if ThemePrefs.Get("EnableGrooveStats") or isOutFoxOnline() or isStepManiaYOnline(pn) then
							local scores

							if isStepManiaYOnline(pn) then
								--
							elseif isOutFoxOnline() then
								local key
								if KEY[pn] then
									key = KEY[pn]
								else
									local StepsOrTrail = GAMESTATE:IsCourseMode() and GAMESTATE:GetCurrentTrail(pn) or GAMESTATE:GetCurrentSteps(pn)
									if not GAMESTATE:IsCourseMode() then key = StepsOrTrail:GetChartKey() end
								end
								if leaderboard[pn] == 1 then scores = OFCache[key] else scores = EXCache[key] end
							else
								local key = GSH[pn]
								if leaderboard[pn] == 1 then
									scores = GSCache[key] or {}
								elseif leaderboard[pn] == 2 then
									scores = EXCache[key] or {}
								elseif leaderboard[pn] == 3 then
									scores = RPGCache[key] or {}
								elseif leaderboard[pn] == 4 then
									scores = ITLCache[key] or {}
								end
							end

							if scores then
								output = ""
								for i=1,#scores do
									local begin = string.len(''..output) or 0
									local add = scores[i]["rate"] and " | x"..string.format("%1.1f",scores[i]["rate"]) or ""
									output = addToOutput(output,"#"..scores[i]["rank"].." | "..string.format("%03.2f%%",scores[i]["score"]/100).." | "..GetMachineTag(scores[i])..add.." | "..scores[i]["date"],"\n")
									if scores[i]["isFail"] or scores[i]["isRival"] or scores[i]["isSelf"] then
										coloring[#coloring+1] = {FIRST = begin, LAST = string.len(''..output)-begin, COLOR = scores[i]["isFail"] and color("#FF0000") or scores[i]["isRival"] and color("#AA00AA") or scores[i]["isSelf"] and color("#00FF00") or color("#FFFFFF")}
									end
								end
								if output == "" then output = "NO SCORES" end
							else
								if isOutFoxOnline() then elseif isStepManiaYOnline(pn) then
									leaderboard[pn] = leaderboard[pn] < 2 and leaderboard[pn] + 1 or 1
								else
									leaderboard[pn] = leaderboard[pn] < 4 and leaderboard[pn] + 1 or 1
									self:queuecommand("On")
									self:GetParent():GetChild("Leaderboard"):GetChild("Text"):queuecommand("On")
								end
							end
						end
						if false then
							local splits = split("\n",output)
							for i=#splits,9 do
								output = addToOutput(output,"#"..(i+1).." | ??.??% | ???? | x?.? | ????-??-?? ??:??:??","\n")
							end
						end
						self:settext(output):xy(-325*0.375,-325*0.375):valign(0):halign(0):ClearAttributes()
						for i,pair in pairs(coloring) do
							self:AddAttribute(pair.FIRST, {
								Length = math.max(pair.LAST, 0),
								Diffuse = pair.COLOR,
							})
						end
					end
				},
				Def.ActorFrame{
					Name="Leaderboard",
					InitCommand=function(self) self:addy(170) end,
					["Submit"..pname(pn).."MessageCommand"]=function(self,param)
						if not shiftHeld[pn] then
							self:stoptweening():decelerate(0.1):x((SCREEN_CENTER_X*2-210*WideScreenDiff())):sleep(3):accelerate(0.1):x(0)
							self:GetChild("Text"):settext(param.Message and param.Message or "")
						end
					end,
					["OnlineOpened"..pname(pn).."MessageCommand"]=function(self) self:stoptweening():stopeffect():decelerate(0.1):x(0) end,
					Def.Sprite { Texture="explanation" },
					Def.BitmapText {
						File="Common Normal",
						Name="Text",
						InitCommand=function(self) self:zoom(0.5):vertspacing(-1):maxwidth(500):maxheight(100) end,
						["OnlineOpened"..pname(pn).."MessageCommand"]=function(self) self:playcommand("On") end,
						OnCommand=function(self)
							local output = ""
							if ThemePrefs.Get("EnableGrooveStats") or isOutFoxOnline() or isStepManiaYOnline(pn) then
								if submitted[pn] then
									if isStepManiaYOnline(pn) then
										--
									elseif isOutFoxOnline() then
										if KEY[pn] then
											local key = KEY[pn]
											local text = leaderboard[pn] == 1 and "OutFox Online (ITG)" or "OutFox Online (FA+)"
											if message[pn] == "" then message[pn] = "Score Submitted" end
											if message[pn] then text = text.."\n"..message[pn] end
											self:settext(text)
										end
									else
										local key = GSH[pn]
										if leaderboard[pn] == 1 and GSCache[key] then
											self:settext("GrooveStats")
										elseif leaderboard[pn] == 2 and EXCache[key] then
											self:settext("GrooveStats EX")
										elseif leaderboard[pn] == 3 and RPGCache[key] then
											self:settext("Stamina RPG")
										elseif leaderboard[pn] == 4 and ITLCache[key] then
											self:settext("International Timing League")
										elseif not GSCache[key] and not EXCache[key] and not RPGCache[key] and not ITLCache[key] then
											self:settext("Unsupported!")
										else
											if direction[pn] > 0 then
												leaderboard[pn] = leaderboard[pn] == 4 and 1 or leaderboard[pn] + 1
											else
												leaderboard[pn] = leaderboard[pn] == 1 and 4 or leaderboard[pn] - 1
											end
											MESSAGEMAN:Broadcast("OnlineOpened"..pname(pn))
										end
									end
								else
									output = ""
									if isStepManiaYOnline(pn) or isOutFoxOnline() then
										self:settext(message[pn] or ""):visible(true)
										--if output == "" then self:GetParent():GetParent():GetChild("Unsubmitted"):GetChild("QR"):visible(false) end
									else
										local valid, allChecksValid = ValidForGrooveStats(pn,true)
										if not allChecksValid then
											for i,error in pairs(valid) do
												if not error then
													output = addToOutput(output,THEME:GetString("ScreenEvaluation","QRInvalidScore"..i),"\n")
												end
											end
										end
										if output ~= "" then self:settext("QR Disabled!\n"..output):visible(true) end
										if output == "" then self:GetParent():GetParent():GetChild("Unsubmitted"):GetChild("QR"):visible(false) end
									end
								end
							end
						end
					}
				},
				MessageOFNetworkResponseMessageCommand=function(self,params)
					if params.PlayerNumber == pn then
						if params.Name == "ScoreSave" then
							submitted[pn] = params and params.Status == "success" or false
							message[pn] = params.Message

							local SongOrCourse = GAMESTATE:IsCourseMode() and GAMESTATE:GetCurrentCourse() or GAMESTATE:GetCurrentSong()
							local StepsOrTrail = GAMESTATE:IsCourseMode() and GAMESTATE:GetCurrentTrail(pn) or GAMESTATE:GetCurrentSteps(pn)
							if not GAMESTATE:IsCourseMode() then
								local key = StepsOrTrail:GetChartKey()
								KEY[pn] = key
								if submitted[pn] then
									if OFCaching[key] or OFCache[key] then OFCache[key] = nil end
									if EXCaching[key] or EXCache[key] then EXCache[key] = nil end
								end
								if not OFCache[key] or (getenv("SetScoreFA"..pname(pn)) and not EXCache[key]) then
									NETMAN:FuncHighScoresForChart{
										ChartKey = key,
										Timing = getenv("SetScoreFA"..pname(pn)) and "FAplus" or "ITG",
										Rate = GAMESTATE:GetSongOptionsObject("ModsLevel_Preferred"):MusicRate(),
										PlayerNumber = pn,
										OnResponse = function(data)
											local newDATA = {}
											for i,score in ipairs(data.response.scores) do
												if i > 10 then break end
												newDATA[i] = {}
												newDATA[i]["rank"] = i
												newDATA[i]["score"] = score.score*10000
												newDATA[i]["name"] = score.username
												newDATA[i]["rate"] = score.rate
												newDATA[i]["date"] = score.date:gsub("T"," ")
											end
											if getenv("SetScoreFA"..pname(pn)) then
												EXCache[key]=newDATA
												EXCaching[key] = false
											else
												OFCache[key]=newDATA
												OFCaching[key] = false
											end
											local add = keyboardEnabled and "Hold "..(pn == PLAYER_1 and "Left" or "Right").." Shift for Leaderboard" or "Hold &SELECT; for Leaderboard"
											MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "Submit Successful!\n"..add})
											submitted[pn] = true
										end,
										OnFail = function(data)
											MESSAGEMAN:Broadcast("Submit"..pname(pn),{Message = "Submit Failed!"})
										end
									}
								else
									submitted[pn] = true
								end
							end
						end
					end
				end
			}
		}
	end
end

if ThemePrefs.Get("EnableGrooveStats") or isOutFoxOnline() or isStepManiaYOnline() then
	return Def.ActorFrame{
		loadfile(THEME:GetPathB("","_coins"))(),
		t,

		ONLINE,
		AutoSubmit
	}
else
	return Def.ActorFrame{
		loadfile(THEME:GetPathB("","_coins"))(),
		t
	}
end