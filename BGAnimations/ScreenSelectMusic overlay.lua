local t = Def.ActorFrame{}
local tOnline = Def.ActorFrame{}
setenv("Restart",0)

for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
	if VersionDateCheck(20160000) then SCREENMAN:set_input_redirected(pn,false) end
end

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
if IsNetSMOnline() and ShowStandardDecoration("UserList") then
	tOnline[#tOnline+1] = loadfile(THEME:GetPathG(Var "LoadingScreen", "UserList"))() .. {
		InitCommand=function(self)
			self:name("UserList")
			ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
		end
	}
end
if IsNetSMOnline() and ThemePrefs.Get("ShowGraph") then
	tOnline[#tOnline+1] = loadfile(THEME:GetPathB("ScreenGameplay","underlay/stepstats/graph"))(GAMESTATE:GetMasterPlayerNumber())..{
		InitCommand=function(self) self:zoom(1/2*WideScreenDiff()):x(SCREEN_CENTER_X+55*WideScreenDiff()):y(SCREEN_CENTER_Y-54*WideScreenDiff()) end,
		CurrentSongChangedMessageCommand=function(self) if not courseMode then if GAMESTATE:GetCurrentSong() then self:diffusealpha(1) else self:diffusealpha(0) end end end,
		CurrentCourseChangedMessageCommand=function(self) if courseMode then if GAMESTATE:GetCurrentCourse() then self:diffusealpha(1) else self:diffusealpha(0) end end end,
		OnCommand=function(self) self:addx(SCREEN_WIDTH):decelerate(0.75):addx(-SCREEN_WIDTH) end,
		OffCommand=function(self) self:accelerate(0.75):addx(SCREEN_WIDTH) end
}
end

local Online = IsNetSMOnline() and Def.ActorFrame{
	loadfile(THEME:GetPathG(Var "LoadingScreen", "ArtistDisplay"..pname(GAMESTATE:GetMasterPlayerNumber())))() .. {
		InitCommand=function(self)
			self:name("ArtistDisplay"..pname(GAMESTATE:GetMasterPlayerNumber()))
			ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
		end
	},
	loadfile(THEME:GetPathG(Var "LoadingScreen", "BPMDisplay"..pname(GAMESTATE:GetMasterPlayerNumber())))() .. {
		InitCommand=function(self)
			self:name("BPMDisplay"..pname(GAMESTATE:GetMasterPlayerNumber()))
			ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
		end
	},
	loadfile(THEME:GetPathG(Var "LoadingScreen", "SongTime"..pname(GAMESTATE:GetMasterPlayerNumber())))() .. {
		Condition=ThemePrefs.Get("ShowSongTime"),
		InitCommand=function(self)
			self:name("SongTime"..pname(GAMESTATE:GetMasterPlayerNumber()))
			ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
		end
	},
	tOnline
} or Def.ActorFrame{}
local courseMode = GAMESTATE:IsCourseMode()
local _text = {}
local index = 1
local _switch = THEME:GetMetric("HelpDisplay","TipSwitchTime")
local _start = GetTimeSinceStart()

local HelpDisplay = isEtterna("0.65") and Def.BitmapText {
	File=THEME:GetPathF("HelpDisplay","text"),
	InitCommand=function(self)
		local s = THEME:GetString("ScreenSelectMusic", "HelpSelectText"..(ThemePrefs.Get("SLFavorites") and "WithSL" or "")..(ThemePrefs.Get("EnableGrooveStats") and "AndGS" or ""))
		_text = split("::",s)
		self:diffuseshift():effectcolor1(color("#FFFFFF")):effectcolor2(color("#9A9999")):effectperiod(1.5):maxwidth(269):shadowlength(2):queuecommand("Update")
		self:CenterX():zoomx(0.3*WideScreenDiff()):zoomy(0.6*WideScreenDiff()):diffusealpha(0)
	end,
	UpdateCommand=function(self)
		if #_text == 1 then
			self:settext(_text[1])
		else
			local _current = GetTimeSinceStart()
			if _current-_start >= _switch then
				_start = _current
				if #_text == index then index = 1 else index = index + 1 end
			end

			self:settext(_text[index]):sleep(1/60):queuecommand("Update")
		end
	end,
	SelectMenuOpenedMessageCommand=function(self) self:bounceend(0.2):diffusealpha(1):zoomx(0.6*WideScreenDiff()) end,
	SelectMenuClosedMessageCommand=function(self) self:linear(0.2):diffusealpha(0):zoomx(0.3*WideScreenDiff()) end
	} or Def.HelpDisplay {
	File=THEME:GetPathF("HelpDisplay", "text"),
	InitCommand=function(self)
		local s = THEME:GetString("ScreenSelectMusic", "HelpSelectText"..(isOutFox(20230000) and "OutFox" or "")..(ThemePrefs.Get("SLFavorites") and "WithSL" or "")..(ThemePrefs.Get("EnableGrooveStats") and "AndGS" or ""))
		self:SetSecsBetweenSwitches(THEME:GetMetric("HelpDisplay","TipSwitchTime"))
		self:SetTipsColonSeparated(s)
		self:maxwidth(269):shadowlength(2)
		self:CenterX():zoomx(0.3*WideScreenDiff()):zoomy(0.6*WideScreenDiff()):diffusealpha(0)
	end,
	OnCommand=function(self) self:diffuseshift():effectcolor1(color("#FFFFFF")):effectcolor2(color("#9A9999")):effectperiod(1.5) end,
	OffCommand=function(self) self:linear(0.3):diffusealpha(0) end,
	SelectMenuOpenedMessageCommand=function(self) self:stoptweening():bounceend(0.2):diffusealpha(1):zoomx(0.6*WideScreenDiff()) end,
	SelectMenuClosedMessageCommand=function(self) self:stoptweening():linear(0.2):diffusealpha(0):zoomx(0.3*WideScreenDiff()) end
}

local single = ChoiceSingle()[GetUserPrefN("StylePosition")]
local double = ChoiceDouble()[GetUserPrefN("StylePosition")]
local category = isDouble() and StepsTypeDouble()[GetUserPrefN("StylePosition")] or StepsTypeSingle()[GetUserPrefN("StylePosition")]

local keyboardEnabled = ThemePrefs.Get("KeyboardEnabled")
local ctrlHeld = { PLAYER_1 = false, PLAYER_2 = false }
local shiftHeld = { PLAYER_1 = false, PLAYER_2 = false }
local specialHeld = { PLAYER_1 = false, PLAYER_2 = false }
local searching = false
local selection = {}
local selected = 0
local search = ""
local leaderboard = { [PLAYER_1] = 1, [PLAYER_2] = 1 }
local change = { PLAYER_1 = false, PLAYER_2 = false }
local highscores = { PLAYER_1 = 0, PLAYER_2 = 0 }
local GSH = { [PLAYER_1] = nil, [PLAYER_2] = nil }
local c

local difficultyList = {
	"Difficulty_Beginner","Difficulty_Easy","Difficulty_Medium","Difficulty_Hard","Difficulty_Challenge","Difficulty_Edit",
	"Difficulty_D1","Difficulty_D2","Difficulty_D3","Difficulty_D4","Difficulty_D5",
	"Difficulty_D6","Difficulty_D7","Difficulty_D8","Difficulty_D9","Difficulty_D10",
	"Difficulty_D11","Difficulty_D12","Difficulty_D13","Difficulty_D14","Difficulty_D15"
}

local timeHold = nil
local leftHold = { [PLAYER_1] = false, [PLAYER_2] = false }
local rightHold = { [PLAYER_1] = false, [PLAYER_2] = false }

local InputHandler = function(event)
	if searching then
		if event.type == "InputEventType_FirstPress" or event.type == "InputEventType_Repeat" then
			if event.GameButton == "MenuLeft" or event.GameButton == "MenuUp" then
				SOUND:PlayOnce( THEME:GetPathS("ScreenOptions","next") )
				selected = selected - 1
				MESSAGEMAN:Broadcast("Change")
			elseif event.GameButton == "MenuRight" or event.GameButton == "MenuDown" then
				SOUND:PlayOnce( THEME:GetPathS("ScreenOptions","next") )
				selected = selected + 1
				MESSAGEMAN:Broadcast("Change")
			elseif event.GameButton == "Back" then
				MESSAGEMAN:Broadcast("BackgroundOff")
				selected = 0
				searching = false
				specialHeld[event.PlayerNumber] = false
				MESSAGEMAN:Broadcast("Return")
				SOUND:StopMusic()
			elseif event.GameButton == "Start" then
				local current = (selected % #selection)+1
				GAMESTATE:SetCurrentSong(selection[current])
				GAMESTATE:SetPreferredSong(selection[current])
				SOUND:StopMusic()
				if isStepMania(20160400) then SCREENMAN:PlayStartSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"start")) end
				local screen = SCREENMAN:GetTopScreen()

				if GAMESTATE:GetSortOrder() == "SortOrder_Preferred" then screen:GetMusicWheel():ChangeSort("SortOrder_Group") end

				screen:SetNextScreenName(SelectMusicOrCourse())
				screen:StartTransitioningScreen("SM_GoToNextScreen")
				MESSAGEMAN:Broadcast("BackgroundOff")
				selected = 0
				searching = false
				specialHeld[event.PlayerNumber] = false
			end
		end
		return
	end
	if keyboardEnabled then
		if string.find(event.DeviceInput.button,"ctrl") then
			local pn = string.find(event.DeviceInput.button,"left") and PLAYER_1 or PLAYER_2
			if GAMESTATE:IsHumanPlayer(pn) and not shiftHeld[pn] then
				if event.type == "InputEventType_FirstPress" then
					if not ctrlHeld[pn] and GAMESTATE:GetCurrentSong() then
						MESSAGEMAN:Broadcast("ControlMenuOpened"..pname(pn))
						ctrlHeld[pn] = true
					end
				elseif event.type == "InputEventType_Release" then
					if ctrlHeld[pn] then MESSAGEMAN:Broadcast("ControlMenuClosed"..pname(pn)) end
					ctrlHeld[pn] = false
				end
			elseif GAMESTATE:IsHumanPlayer(pn) and shiftHeld[pn] and change[pn] then
				if event.type == "InputEventType_FirstPress" then
					if isOutFoxOnline() then
						if isStepMania(20160400) then SCREENMAN:PlayInvalidSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"invalid")) end
					elseif isStepManiaYOnline(pn) then
						leaderboard[pn] = leaderboard[pn] < 2 and leaderboard[pn] + 1 or 1
						c["Leaderboard"..pname(pn)]:GetChild("Header"):playcommand("Update")
						c["Leaderboard"..pname(pn)]:GetChild("Text"):playcommand("Update")
						SOUND:PlayOnce( THEME:GetPathS( 'OptionsList', "pop" ) )
					else
						leaderboard[pn] = leaderboard[pn] < 4 and leaderboard[pn] + 1 or 1
						c["Leaderboard"..pname(pn)]:GetChild("Header"):playcommand("Update")
						c["Leaderboard"..pname(pn)]:GetChild("Text"):playcommand("Update")
						SOUND:PlayOnce( THEME:GetPathS( 'OptionsList', "pop" ) )
					end
				end
			else
				if isStepMania(20160400) then SCREENMAN:PlayInvalidSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"invalid")) end
			end
		elseif string.find(event.DeviceInput.button,"shift") then
			local pn = string.find(event.DeviceInput.button,"left") and PLAYER_1 or PLAYER_2
			if GAMESTATE:IsHumanPlayer(pn) and (isGrooveStats(pn) or isOutFoxOnline() or isStepManiaYOnline(pn)) then
				if not ctrlHeld[pn] then
					if event.type == "InputEventType_FirstPress" then
						if GAMESTATE:GetCurrentSong() then
							if not shiftHeld[pn] then
								MESSAGEMAN:Broadcast("ShiftMenuOpened"..pname(pn))
								shiftHeld[pn] = true
							end
						end
					elseif event.type == "InputEventType_Release" then
						if shiftHeld[pn] then MESSAGEMAN:Broadcast("ShiftMenuClosed"..pname(pn)) end
						shiftHeld[pn] = false
					end
				elseif ctrlHeld[pn] then
					if event.type == "InputEventType_FirstPress" then
						if isStepMania(20160400) then SCREENMAN:PlayInvalidSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"invalid")) end
					end
				end
			end
			if event.type == "InputEventType_FirstPress" then
				if not specialHeld[pn] then specialHeld[pn] = true end
			elseif event.type == "InputEventType_Release" then
				if specialHeld[pn] then specialHeld[pn] = false end
			end
		else
			if event.type == "InputEventType_FirstPress" then
				if event.DeviceInput.button == "DeviceButton_s" or event.DeviceInput.button == "DeviceButton_f" then
					local check = false
					for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
						check = check or specialHeld[pn]
						specialHeld[pn] = false
					end
					if not check then return end 
					if isStepMania(20160400) then SCREENMAN:PlayStartSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"start")) end
					SCREENMAN:AddNewScreenToTop("ScreenTextEntry")
					selection = {}
					local question = {
						Question = "What should be searched?",
						MaxInputLength = 255,
						OnOK = function(answer)
							search = answer
							for song in ivalues(SONGMAN:GetAllSongs()) do
								if song:HasStepsType(category) then
									local title = song:GetDisplayFullTitle()
									local artist = song:GetDisplayArtist()
									if string.find(string.lower(title),answer) or string.find(string.lower(artist),answer) then
										table.insert(selection,song)
									end
								end
							end
							if #selection == 0 then
								output = "No Songs Found"
								SCREENMAN:SystemMessage("No Songs Found!")
								MESSAGEMAN:Broadcast("Return")
								if isStepMania(20160400) then SCREENMAN:PlayCancelSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"Cancel")) end
							else
								table.sort(selection, function(a, b)
									return a:GetDisplayFullTitle():lower() < b:GetDisplayFullTitle():lower()
								end)
								searching = true
								MESSAGEMAN:Broadcast("BackgroundOn")
							end
						end,
						Validate = function(answer,errorOut)
							if answer == "" then return false, "Must Contain Text!" else return true, "" end
						end,
						OnCancel = function()
							MESSAGEMAN:Broadcast("Return")
							if isStepMania(20160400) then SCREENMAN:PlayCancelSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"Cancel")) end
							SOUND:StopMusic()
						end
					}
					SCREENMAN:GetTopScreen():Load(question)
					SOUND:PlayMusicPart(THEME:GetPathS("ScreenStepCache","music"),0,-1,0,0,true,false)
				elseif event.DeviceInput.button == "DeviceButton_1" then
					local check = false
					for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
						check = check or specialHeld[pn]
						specialHeld[pn] = false
					end
					if not check then return end 
					if GAMESTATE:GetNumPlayersEnabled()==2 then return end
					if GAMESTATE:GetCurrentStyle():GetName() == double then
						GAMESTATE:SetCurrentStyle(single)
						for pn in ivalues(GAMESTATE:GetHumanPlayers()) do LoadFlare(pn) end
						SCREENMAN:GetTopScreen():SetNextScreenName(SelectMusicOrCourse())
						SCREENMAN:GetTopScreen():StartTransitioningScreen("SM_GoToNextScreen")
						if isStepMania(20160400) then SCREENMAN:PlayStartSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"start")) end
					end
				elseif event.DeviceInput.button == "DeviceButton_2" then
					local check = false
					for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
						check = check or specialHeld[pn]
						specialHeld[pn] = false
					end
					if not check then return end 
					if GAMESTATE:GetNumPlayersEnabled()==2 then return end
					if GAMESTATE:GetCurrentStyle():GetName() == single then
						GAMESTATE:SetCurrentStyle(double)
						for pn in ivalues(GAMESTATE:GetHumanPlayers()) do LoadFlare(pn) end
						SCREENMAN:GetTopScreen():SetNextScreenName(SelectMusicOrCourse())
						SCREENMAN:GetTopScreen():StartTransitioningScreen("SM_GoToNextScreen")
						if isStepMania(20160400) then SCREENMAN:PlayStartSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"start")) end
					end
				end
			end
		end
	else
		if event.PlayerNumber then
			if event.GameButton == "Select" and GAMESTATE:IsHumanPlayer(event.PlayerNumber) then
				if ThemePrefs.Get("EnableGrooveStats") then
					if event.type == "InputEventType_FirstPress" then
						MESSAGEMAN:Broadcast("SelectMenuOpened",{Player=event.PlayerNumber})
					elseif event.type == "InputEventType_Release" then
						MESSAGEMAN:Broadcast("SelectMenuClosed",{Player=event.PlayerNumber})
					end
				end
				if ThemePrefs.Get("EnableGrooveStats") and isGrooveStats(event.PlayerNumber) or (isOutFoxOnline() or isStepManiaYOnline(event.PlayerNumber)) then
					if not ctrlHeld[event.PlayerNumber] then
						if event.type == "InputEventType_FirstPress" then
							if GAMESTATE:GetCurrentSong() then
								if not shiftHeld[event.PlayerNumber] then
									MESSAGEMAN:Broadcast("ShiftMenuOpened"..pname(event.PlayerNumber))
									shiftHeld[event.PlayerNumber] = true
								end
							end
						elseif event.type == "InputEventType_Release" then
							if shiftHeld[event.PlayerNumber] then MESSAGEMAN:Broadcast("ShiftMenuClosed"..pname(event.PlayerNumber)) end
							shiftHeld[event.PlayerNumber] = false
						end
					elseif ctrlHeld[event.PlayerNumber] then
						if event.type == "InputEventType_FirstPress" then
							if isStepMania(20160400) then SCREENMAN:PlayInvalidSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"invalid")) end
						end
					end
				elseif GAMESTATE:IsHumanPlayer(event.PlayerNumber) and not shiftHeld[event.PlayerNumber] then
					if event.type == "InputEventType_FirstPress" then
						if GAMESTATE:GetCurrentSong() and not ctrlHeld[event.PlayerNumber] then
							ctrlHeld[event.PlayerNumber] = true
							MESSAGEMAN:Broadcast("ControlMenuOpened"..pname(event.PlayerNumber))
						end
					elseif event.type == "InputEventType_Release" then
						ctrlHeld[event.PlayerNumber] = false
						MESSAGEMAN:Broadcast("SelectMenuClosed",{Player=event.PlayerNumber})
						MESSAGEMAN:Broadcast("ControlMenuClosed"..pname(event.PlayerNumber))
					end
				end
			elseif shiftHeld[event.PlayerNumber] and event.GameButton == "Start" and GAMESTATE:IsHumanPlayer(event.PlayerNumber) then
				if event.type == "InputEventType_FirstPress" then
					if ((ThemePrefs.Get("EnableGrooveStats") and isGrooveStats(event.PlayerNumber)) or isOutFoxOnline()) then
						local check
						local GrooveStatsHash = GSH[event.PlayerNumber]
						if GrooveStatsHash then
							if leaderboard[event.PlayerNumber] == 1 then
								check = GSCache[GrooveStatsHash]
							elseif leaderboard[event.PlayerNumber] == 2 then
								check = EXCache[GrooveStatsHash]
							elseif leaderboard[event.PlayerNumber] == 3 then
								check = RPGCache[GrooveStatsHash]
							elseif leaderboard[event.PlayerNumber] == 4 then
								check = ITLCache[GrooveStatsHash]
							end
						end
						if check and #check > 0 then
							leaderboard[event.PlayerNumber] = leaderboard[event.PlayerNumber] < 4 and leaderboard[event.PlayerNumber] + 1 or 1
							c["Leaderboard"..pname(event.PlayerNumber)]:GetChild("Header"):playcommand("Update")
							c["Leaderboard"..pname(event.PlayerNumber)]:GetChild("Text"):playcommand("Update")
							SOUND:PlayOnce( THEME:GetPathS( 'OptionsList', "pop" ) )
						else
							if isStepMania(20160400) then SCREENMAN:PlayInvalidSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"invalid")) end
						end
					end
				end
			elseif (event.GameButton == "MenuLeft" or event.GameButton == "MenuRight") and GAMESTATE:IsHumanPlayer(event.PlayerNumber) then
				if shiftHeld[event.PlayerNumber] and isITGmania() and not isStepManiaY() then
					if event.type == "InputEventType_FirstPress" then
						if not isCaching() then
							local SongOrCourse = GAMESTATE:IsCourseMode() and GAMESTATE:GetCurrentCourse() or GAMESTATE:GetCurrentSong()
							local StepsOrTrail = GAMESTATE:IsCourseMode() and GAMESTATE:GetCurrentTrail(event.PlayerNumber) or GAMESTATE:GetCurrentSteps(event.PlayerNumber)

							if not SongOrCourse or not StepsOrTrail then
								SOUND:PlayOnce(THEME:GetPathS('MemoryCardManager',"error"))
								return
							end

							local currentDifficulty = StepsOrTrail:GetDifficulty()
							local selected = FindInTable(currentDifficulty, difficultyList)

							if not selected then
								SOUND:PlayOnce(THEME:GetPathS('MemoryCardManager',"error"))
								return
							end

							local chosen = nil
							local targetDirection = (event.GameButton == "MenuLeft") and -1 or 1

							if GAMESTATE:IsCourseMode() then
								for trail in ivalues(SongOrCourse:GetAllTrails()) do
									local newIdx = FindInTable(trail:GetDifficulty(), difficultyList)
									if newIdx then
										local diff = newIdx - selected
										if (targetDirection == -1 and diff < 0) or (targetDirection == 1 and diff > 0) then
											if not chosen or math.abs(diff) < math.abs(FindInTable(chosen:GetDifficulty(), difficultyList) - selected) then
												chosen = trail
											end
										end
									end
								end
							else
								-- Non-course mode
								local stepsType = GAMESTATE:GetCurrentStyle(event.PlayerNumber):GetStepsType()
								local availableSteps = SongOrCourse:GetStepsByStepsType(stepsType)

								for steps in ivalues(availableSteps) do
									local newIdx = FindInTable(steps:GetDifficulty(), difficultyList)
									if newIdx then
										local diff = newIdx - selected
										if (targetDirection == -1 and diff < 0) or (targetDirection == 1 and diff > 0) then
											if not chosen or math.abs(diff) < math.abs(FindInTable(chosen:GetDifficulty(), difficultyList) - selected) then
												chosen = steps
											end
										end
									end
								end
							end

							if chosen then
								if GAMESTATE:IsCourseMode() then
									GAMESTATE:SetCurrentTrail(event.PlayerNumber, chosen)
									GAMESTATE:SetPreferredDifficulty(event.PlayerNumber,chosen:GetDifficulty())
								else
									GAMESTATE:SetCurrentSteps(event.PlayerNumber, chosen)
									GAMESTATE:SetPreferredDifficulty(event.PlayerNumber,chosen:GetDifficulty())
								end
								if targetDirection < 0 then
									SOUND:PlayOnce(THEME:GetPathS('',"_easier"))
								else
									SOUND:PlayOnce(THEME:GetPathS('',"_harder"))
								end
							end
						else
							SOUND:PlayOnce(THEME:GetPathS('MusicWheel',"locked"))
						end
					elseif event.type == "InputEventType_Repeat" then
						if leftHold[event.PlayerNumber] and rightHold[event.PlayerNumber] then
							local current = GetTimeSinceStart()
							if not timeHold then timeHold = current end
							if current >= (timeHold+5) then
								SCREENMAN:SystemMessage("Exit session!")
								SCREENMAN:GetTopScreen():Cancel()
							else
								SCREENMAN:SystemMessage("Hold for "..math.ceil(math.abs(current-(timeHold+5))).." seconds to exit!")
							end
						elseif event.GameButton == "MenuLeft" then
							if not leftHold[event.PlayerNumber] then leftHold[event.PlayerNumber] = true end
						elseif event.GameButton == "MenuRight" then
							if not rightHold[event.PlayerNumber] then rightHold[event.PlayerNumber] = true end
						end
					elseif event.type == "InputEventType_Release" then
						if leftHold[event.PlayerNumber] and rightHold[event.PlayerNumber] then
							if timeHold then timeHold = nil end
							SCREENMAN:SystemMessage("Exit aborted!")
						end
						if event.GameButton == "MenuLeft" then
							if leftHold[event.PlayerNumber] then leftHold[event.PlayerNumber] = false end
						elseif event.GameButton == "MenuRight" then
							if rightHold[event.PlayerNumber] then rightHold[event.PlayerNumber] = false end
						end
					end
				end
			end
		end
	end
end

local function LeaderboardRequestProcessor_SM(res, _)
	if res["status"] == "success" then
		local data = res["data"]
		for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
			local playerStr = "player"..pn:sub(-1)
			if data[playerStr] then
				local hash = data[playerStr]["chartHash"]
				if data[playerStr]["gsLeaderboard"] then
					GSCache[hash] = data[playerStr]["gsLeaderboard"]
					GSCaching[hash] = false
					if hash == GSH[pn] then MESSAGEMAN:Broadcast("Update"..pname(pn)) end
				end
				if data[playerStr]["exLeaderboard"] then EXCache[hash] = data[playerStr]["exLeaderboard"] end
				if data[playerStr]["rpg"] and data[playerStr]["rpg"]["rpgLeaderboard"] then RPGCache[hash] = data[playerStr]["rpg"]["rpgLeaderboard"] end
				if data[playerStr]["itl"] and data[playerStr]["itl"]["itlLeaderboard"] then ITLCache[hash] = data[playerStr]["itl"]["itlLeaderboard"] end
			end
		end
	elseif res["status"] == "fail" then
		SCREENMAN:SystemMessage("Leaderboard Failed to Load!")
	elseif res["status"] == "disabled" then
		SCREENMAN:SystemMessage("Leaderboard Disabled!")
	else
		SCREENMAN:SystemMessage("Leaderboard Error!")
	end
end

local function LeaderboardRequestProcessor(res, _)
	if res.error or res.statusCode ~= 200 then
		local error = res.error and ToEnumShortString(res.error) or nil
		local errorText = "Error!"
		if error == "Timeout" then
			errorText = "Timed Out!"
		elseif error or (res.statusCode ~= nil and res.statusCode ~= 200) then
			errorText = "Failed to Load!"
		end
		SCREENMAN:SystemMessage("Leaderboard "..errorText)
	else
		local data = JsonDecode(res.body)

		for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
			local playerStr = "player"..pn:sub(-1)
			if data[playerStr] then
				local hash = data[playerStr]["chartHash"]
				if data[playerStr]["gsLeaderboard"] then
					GSCache[hash] = data[playerStr]["gsLeaderboard"]
					GSCaching[hash] = false
					if hash == GSH[pn] then MESSAGEMAN:Broadcast("Update"..pname(pn)) end
				end
				if data[playerStr]["exLeaderboard"] then EXCache[hash] = data[playerStr]["exLeaderboard"] end
				if data[playerStr]["rpg"] and data[playerStr]["rpg"]["rpgLeaderboard"] then RPGCache[hash] = data[playerStr]["rpg"]["rpgLeaderboard"] end
				if data[playerStr]["itl"] and data[playerStr]["itl"]["itlLeaderboard"] then ITLCache[hash] = data[playerStr]["itl"]["itlLeaderboard"] end
			end
		end
	end
end

local Leaderboard = isOutFoxOnline() and Def.ActorFrame{
	SendOFLeaderboardRequestMessageCommand=function(self,param)
		local pn = param.pn
		local key = GAMESTATE:GetCurrentSteps(pn):GetChartKey()
		if not OFCaching[key] or not OFCache[key] then
			OFCaching[key] = true
			if not OFCache[key] then
				if isOutFoxV042() and not isOutFoxV043() then
					NETMAN:HighScoresForChart(key,"ITG",GAMESTATE:GetSongOptionsObject("ModsLevel_Preferred"):MusicRate(),pn)
				else
					NETMAN:FuncHighScoresForChart{
						ChartKey = key,
						Timing = "ITG",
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
							OFCache[key]=newDATA
							OFCaching[key] = false
							for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
								if key == GSH[pn] then MESSAGEMAN:Broadcast("Update"..pname(pn),{pos=1}) end
							end
						end,
						OnFail = function(data)
							SCREENMAN:SystemMessage("FuncHighScoresForChart Failed!")
						end
					}
				end
			end
		end
	end,
	ResponseHighScoresForChartMessageCommand=function(self,params)
		if isOutFoxV042() and not isOutFoxV043() then
			local pn
			for player in ivalues(GAMESTATE:GetEnabledPlayers()) do
				if PROFILEMAN:GetProfile(player):GetGUID() == params.Response.metadata.profile_uuid then
					pn = player
				end
			end
			local key = GAMESTATE:GetCurrentSteps(pn):GetChartKey()

			local newDATA = {}
			for i,score in ipairs(params.Response.scores) do
				if i > 10 then break end
				newDATA[i] = {}
				newDATA[i]["rank"] = i
				newDATA[i]["score"] = score.score*10000
				newDATA[i]["name"] = score.username
				newDATA[i]["rate"] = score.rate
				newDATA[i]["date"] = score.date:gsub("T"," ")
			end
			local chartKey = params.Response.metadata.chart_key
			if not chartKey then chartKey = key end
			if chartKey then
				OFCache[chartKey]=newDATA
				OFCaching[chartKey] = false
				for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
					if chartKey == GSH[pn] then
						MESSAGEMAN:Broadcast("Update"..pname(pn),{pos=1})
					else
					end
				end
			else
				OFCaching[key] = false
			end
		end
	end,
	SendOFEXLeaderboardRequestMessageCommand=function(self,param)
		local pn = param.pn
		local key = GAMESTATE:GetCurrentSteps(pn):GetChartKey()
		if not EXCaching[key] or not EXCache[key] then
			EXCaching[key] = true
			if not EXCache[key] then
				if isOutFoxV042() and not isOutFoxV043() then
					NETMAN:HighScoresForChart(key,"FAPlus",GAMESTATE:GetSongOptionsObject("ModsLevel_Preferred"):MusicRate(),pn)
				else
					NETMAN:FuncHighScoresForChart{
						ChartKey = key,
						Timing = "FAPlus",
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
							EXCache[key]=newDATA
							EXCaching[key] = false
							for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
								if key == GSH[pn] then MESSAGEMAN:Broadcast("Update"..pname(pn),{pos=2}) end
							end
						end,
						OnFail = function(data)
							SCREENMAN:SystemMessage("FuncHighScoresForChart Failed!")
						end
					}
				end
			end
		end
	end
} or isITGmania() and RequestResponseActor()..{
	SendLeaderboardRequestMessageCommand=function(self)
		if not IsServiceAllowed(GS.Leaderboard) then return end

		local sendRequest = false
		local headers = {}
		local query = { maxLeaderboardResults=10 }

		local GrooveStatsHash
		local previousGrooveStatsHash
		local toCache = {}
		for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
			local song = GAMESTATE:GetCurrentSong()
			if song then
				local steps = GAMESTATE:GetCurrentSteps(pn)
				if steps then
					local filename = steps:GetFilename()
					local filetype = filename:match("[^.]+$"):lower()
					if filetype == "sm" or filetype == "ssc" or filetype == "edit" then
						GrooveStatsHash = LoadFromCache(song,steps,"GrooveStatsHash")
						if GS[pn] and GS[pn].ApiKey ~= "" and GrooveStatsHash ~= "" and previousGrooveStatsHash ~= GrooveStatsHash and not GSCache[GrooveStatsHash] and not GSCaching[GrooveStatsHash] then
							query["chartHashP"..pn:sub(-1)] = GrooveStatsHash
							headers["x-api-key-player-"..pn:sub(-1)] = GS[pn].ApiKey
							sendRequest = true
							GSCaching[GrooveStatsHash] = true
							toCache[#toCache+1] = GrooveStatsHash
						elseif GSCache[GrooveStatsHash] then
							MESSAGEMAN:Broadcast("Update"..pname(pn))
						end
						previousGrooveStatsHash = GrooveStatsHash
					end
				end
			end
		end

		if sendRequest then
			self:playcommand("MakeGrooveStatsRequest", {
				endpoint="?action=playerLeaderboards&"..NETWORK:EncodeQueryParameters(query),
				method="GET",
				headers=headers,
				timeout=10,
				callback=LeaderboardRequestProcessor,
				tocache=toCache
			})
		end
	end
} or RequestResponseActor_SM("Leaderboard", 10)..{
	SendLeaderboardRequestMessageCommand=function(self)
		if not GS.Launcher or not IsServiceAllowed(GS.Leaderboard) then return end

		local sendRequest = false
		local data = { action="groovestats/player-leaderboards", maxLeaderboardResults=10 }

		local GrooveStatsHash
		local previousGrooveStatsHash
		local toCache = {}
		for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
			local song = GAMESTATE:GetCurrentSong()
			if song then
				local steps = GAMESTATE:GetCurrentSteps(pn)
				if steps then
					local filename = steps:GetFilename()
					local filetype = filename:match("[^.]+$"):lower()
					if filetype == "sm" or filetype == "ssc" or filetype == "edit" then
						GrooveStatsHash = LoadFromCache(song,steps,"GrooveStatsHash")
						if GS[pn].ApiKey ~= "" and GrooveStatsHash ~= "" and previousGrooveStatsHash ~= GrooveStatsHash and not GSCache[GrooveStatsHash] and not GSCaching[GrooveStatsHash] then
							data["player"..pn:sub(-1)] = { chartHash=GrooveStatsHash, apiKey=GS[pn].ApiKey }
							sendRequest = true
							GSCaching[GrooveStatsHash] = true
							toCache[#toCache+1] = GrooveStatsHash
						elseif GSCache[GrooveStatsHash] then
							MESSAGEMAN:Broadcast("Update"..pname(pn))
						end
						previousGrooveStatsHash = GrooveStatsHash
					end
				end
			end
		end

		if sendRequest then MESSAGEMAN:Broadcast("Leaderboard", { data=data, callback=LeaderboardRequestProcessor_SM, tocache=toCache }) end
	end
}

local states = {
	["StageAward_FullComboW3"]		= color("#67FF19"),
	["StageAward_SingleDigitW3"]	= color("#67FF19"),
	["StageAward_OneW3"]			= color("#67FF19"),
	["StageAward_FullComboW2"]		= color("#FFA959"),
	["StageAward_SingleDigitW2"]	= color("#FFA959"),
	["StageAward_OneW2"]			= color("#FFA959"),
	["StageAward_FullComboW1"]		= color("#7BE8FF")
}

return Def.ActorFrame{
	CurrentSongChangedMessageCommand=function(self) self:stoptweening():sleep(0.4):queuecommand("HighlightReactivate") end,
	CurrentCourseChangedMessageCommand=function(self) self:stoptweening():sleep(0.4):queuecommand("HighlightReactivate") end,
	HighlightReactivateCommand=function() MESSAGEMAN:Broadcast("HighlightReactivated") end,
	OnCommand=function(self)
		if getenv("SessionStart") == 0 then setenv("SessionStart",GetTimeSinceStart()) end
		if isOutFox(20200500) then
			GAMESTATE:UpdateDiscordProfile(GAMESTATE:GetPlayerDisplayName(GAMESTATE:GetMasterPlayerNumber()))
			local text = ""
			if course then
				text = "Selecting Course"
			else
				if IsNetSMOnline() or isOutFoxOnline() then
					text = "Selecting Song (Online Mode)"
				elseif GAMESTATE:IsEventMode() then
					text = "Selecting Song (Event Mode)"
				else
					local StageIndex = GAMESTATE:GetCurrentStageIndex()
					text = "Selecting Song (Stage ".. StageIndex+1 .. ")"
				end
			end
			GAMESTATE:UpdateDiscordScreenInfo(text,"",1)
		else
			if updateDiscordStatusForMenus then updateDiscordStatusForMenus() end
		end
		SCREENMAN:GetTopScreen():AddInputCallback(InputHandler)
		c = self:GetChildren()
	end,
	OffCommand = function(self)
		if isOni() then
			for pn in ivalues(GAMESTATE:GetEnabledPlayers()) do
				local playeroptions = GAMESTATE:GetPlayerState(pn):GetPlayerOptions("ModsLevel_Preferred")
				if playeroptions:MMod() then GAMESTATE:ApplyGameCommand('mod,'..playeroptions:MMod().."m",pn) break end
				if isOutFox(20210200) then if playeroptions:AMod() then GAMESTATE:ApplyGameCommand('mod,'..playeroptions:AMod().."a",pn) break end end
				if isOutFox(20220300) then if playeroptions:CAMod() then GAMESTATE:ApplyGameCommand('mod,'..playeroptions:CAMod().."ca",pn) break end end
				if isOutFox(20220900) then if playeroptions:AVMod() then GAMESTATE:ApplyGameCommand('mod,'..playeroptions:AVMod().."av",pn) break end end
				if playeroptions:XMod() then GAMESTATE:ApplyGameCommand('mod,'..playeroptions:XMod().."x",pn) end
				if playeroptions:CMod() then GAMESTATE:ApplyGameCommand('mod,'..playeroptions:CMod().."c",pn) end
			end
		end
		SCREENMAN:GetTopScreen():RemoveInputCallback(InputHandler)
	end,

	Def.ActorFrame{
		Condition=not isEtterna("0.55"),
		Name="HighscoreListP1",
		InitCommand=function(self) self:x(SCREEN_LEFT):y(SCREEN_BOTTOM-100*WideScreenDiff()):addx(-SCREEN_WIDTH):player(PLAYER_1):draworder(-2) end,
		OnCommand=function(self) self:decelerate(0.75):addx(SCREEN_WIDTH) end,
		OffCommand=function(self) self:accelerate(0.75):addx(-SCREEN_WIDTH) end,
		ShowCommand=function(self) self:stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-(127+15*math.max(0,math.min(highscores[PLAYER_1]-1,10)))*WideScreenDiff()) end,
		HideCommand=function(self) self:stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-100*WideScreenDiff()) end,
		ControlMenuOpenedP1MessageCommand=function(self) self:playcommand((courseMode and GAMESTATE:GetCurrentCourse() or GAMESTATE:GetCurrentSong()) and "Show" or "Hide") end,
		ControlMenuClosedP1MessageCommand=function(self) self:playcommand("Hide") end,
		CurrentSongChangedMessageCommand=function(self) if not courseMode and ctrlHeld[PLAYER_1] then if not GAMESTATE:GetCurrentSong() then self:playcommand("Hide") else self:playcommand("Show") end end end,
		CurrentCourseChangedMessageCommand=function(self) if courseMode and ctrlHeld[PLAYER_1] then if not GAMESTATE:GetCurrentCourse() then self:playcommand("Hide") else self:playcommand("Show") end end end,
		Def.Sprite {
			Texture = THEME:GetPathB("ScreenEditMenu","underlay/main"),
			InitCommand=function(self) self:horizalign(right):vertalign(top):xy(300*WideScreenDiff(),-18*WideScreenDiff()):zoom(WideScreenDiff()) end
		},
		Def.BitmapText {
			File = "_v 26px bold white",
			InitCommand=function(self) self:maxwidth(500):horizalign(left):vertalign(top):x(20*WideScreenDiff()):y(-4*WideScreenDiff()):shadowlength(0.5):zoom(0.5*WideScreenDiff()) end,
			CurrentStepsP1ChangedMessageCommand=function(self) if not courseMode then self:playcommand("Update") end end,
			CurrentStepsChangedMessageCommand=function(self) if not courseMode then self:playcommand("Update") end end,
			CurrentTrailP1ChangedMessageCommand=function(self) if courseMode then self:playcommand("Update") end end,
			UpdateCommand=function(self)
				local song = GAMESTATE:GetCurrentSong()
				local output = ""
				local coloring = {}
				local add = keyboardEnabled and 0 or 1.1
				if song then
					local steps = GAMESTATE:GetCurrentSteps(PLAYER_1)
					if steps then
						--local machine = PROFILEMAN:GetMachineProfile():GetHighScoreList(song,steps):GetHighScores()
						local profile = PROFILEMAN:GetProfile(PLAYER_1):GetHighScoreList(song,steps):GetHighScores()
						highscores[PLAYER_1] = #profile + add
						if #profile == 0 then
							highscores[PLAYER_1] = highscores[PLAYER_1] + add / 1.1
							output = "NO HIGHSCORES"
						else
							local adjust = 0
							for place,highscore in pairs(profile) do
								local begin = string.len(output:gsub("☆","X"):gsub(not isITGmania(20240600) and "\n" or "",""))
								output = addToOutput(output,"#"..place..": "..string.format("%03.2f%%",highscore:GetPercentDP()*100).." | "..GetGradeNameFromGradeTier(highscore:GetGrade()).." | "..highscore:GetDate(),"\n")
								local stageAward = highscore:GetStageAward()
								if stageAward then coloring[#coloring+1] = {FIRST = begin+adjust, LAST = string.len(output:gsub("☆","X"):gsub(not isITGmania(20240600) and "\n" or "",""))-begin, COLOR = states[stageAward]} else adjust = place-(isITGmania(20240600) and 1 or 0) end
							end
						end
						if ctrlHeld[PLAYER_1] then self:GetParent():stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-(127+15*math.max(0,math.min(highscores[PLAYER_1]-1,9)))*WideScreenDiff()) end
					end
				elseif courseMode then
					local course = GAMESTATE:GetCurrentCourse()
					if course then
						local trail = GAMESTATE:GetCurrentTrail(PLAYER_1)
						if trail then
							--local machine = PROFILEMAN:GetMachineProfile():GetHighScoreList(course,trail):GetHighScores()
							local profile = PROFILEMAN:GetProfile(PLAYER_1):GetHighScoreList(course,trail):GetHighScores()
							highscores[PLAYER_1] = #profile + add
							if #profile == 0 then
								output = "NO HIGHSCORES"
							else
								local adjust = 0
								for place,highscore in pairs(profile) do
									local begin = string.len(output)
									output = addToOutput(output,"#"..place..": "..string.format("%03.2f%%",highscore:GetPercentDP()*100).." | "..GetGradeNameFromGradeTier(highscore:GetGrade()).." | "..highscore:GetDate(),"\n")
									local stageAward = highscore:GetStageAward()
									if stageAward then coloring[#coloring+1] = {FIRST = begin, LAST = string.len(output)-begin, COLOR = states[stageAward]} else adjust = place-(isITGmania(20240600) and 1 or 0) end
								end
							end
							if ctrlHeld[PLAYER_1] then self:GetParent():stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-(127+15*math.max(0,math.min(highscores[PLAYER_1]-1,9)))*WideScreenDiff()) end
						end
					end
				else
					self:playcommand("ControlMenuClosedP1Message")
				end

				self:settext(output):ClearAttributes()
				for i,pair in pairs(coloring) do
					self:AddAttribute(pair.FIRST, {
						Length = pair.LAST,
						Diffuse = pair.COLOR
					})
				end
			end
		}
	},

	Def.ActorFrame{
		Condition=not isEtterna("0.55"),
		Name="HighscoreListP2",
		InitCommand=function(self) self:x(SCREEN_RIGHT):y(SCREEN_BOTTOM-100*WideScreenDiff()):addx(SCREEN_WIDTH):player(PLAYER_2):draworder(-2) end,
		OnCommand=function(self) self:decelerate(0.75):addx(-SCREEN_WIDTH) end,
		OffCommand=function(self) self:accelerate(0.75):addx(SCREEN_WIDTH) end,
		ShowCommand=function(self) self:stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-(127+15*math.max(0,math.min(highscores[PLAYER_2]-1,10)))*WideScreenDiff()) end,
		HideCommand=function(self) self:stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-100*WideScreenDiff()) end,
		ControlMenuOpenedP2MessageCommand=function(self) self:playcommand((courseMode and GAMESTATE:GetCurrentCourse() or GAMESTATE:GetCurrentSong()) and "Show" or "Hide") end,
		ControlMenuClosedP2MessageCommand=function(self) self:playcommand("Hide") end,
		CurrentSongChangedMessageCommand=function(self) if not courseMode and ctrlHeld[PLAYER_2] then if not GAMESTATE:GetCurrentSong() then self:playcommand("Hide") else self:playcommand("Show") end end end,
		CurrentCourseChangedMessageCommand=function(self) if courseMode and ctrlHeld[PLAYER_2] then if not GAMESTATE:GetCurrentCourse() then self:playcommand("Hide") else self:playcommand("Show") end end end,
		Def.Sprite {
			Texture = THEME:GetPathB("ScreenEditMenu","underlay/main"),
			InitCommand=function(self) self:horizalign(right):vertalign(top):xy(300*WideScreenDiff(),-18*WideScreenDiff()):zoom(WideScreenDiff()) end
		},
		Def.BitmapText {
			File = "_v 26px bold white",
			InitCommand=function(self) self:maxwidth(500):horizalign(right):vertalign(top):x(-20*WideScreenDiff()):y(-4*WideScreenDiff()):shadowlength(0.5):zoom(0.5*WideScreenDiff()) end,
			CurrentStepsP2ChangedMessageCommand=function(self) if not courseMode then self:playcommand("Update") end end,
			CurrentStepsChangedMessageCommand=function(self) if not courseMode then self:playcommand("Update") end end,
			CurrentTrailP2ChangedMessageCommand=function(self) if courseMode then self:playcommand("Update") end end,
			UpdateCommand=function(self)
				local song = GAMESTATE:GetCurrentSong()
				local output = ""
				local coloring = {}
				local add = keyboardEnabled and 0 or 1.1
				if song then
					local steps = GAMESTATE:GetCurrentSteps(PLAYER_2)
					if steps then
						--local machine = PROFILEMAN:GetMachineProfile():GetHighScoreList(song,steps):GetHighScores()
						local profile = PROFILEMAN:GetProfile(PLAYER_2):GetHighScoreList(song,steps):GetHighScores()
						highscores[PLAYER_2] = #profile + add
						if #profile == 0 then
							highscores[PLAYER_2] = highscores[PLAYER_2] + add / 1.1
							output = "NO HIGHSCORES"
						else
							local adjust = 0
							for place,highscore in pairs(profile) do
								local begin = string.len(output)
								output = addToOutput(output,"#"..place..": "..string.format("%03.2f%%",highscore:GetPercentDP()*100).." | "..GetGradeNameFromGradeTier(highscore:GetGrade()).." | "..highscore:GetDate(),"\n")
								local stageAward = highscore:GetStageAward()
								if stageAward then coloring[#coloring+1] = {FIRST = begin, LAST = string.len(output)-begin, COLOR = states[stageAward]} else adjust = place-(isITGmania(20240600) and 1 or 0) end
							end
						end
						if ctrlHeld[PLAYER_2] then self:GetParent():stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-(127+15*math.max(0,math.min(highscores[PLAYER_2]-1,9)))*WideScreenDiff()) end
					end
				elseif courseMode then
					local course = GAMESTATE:GetCurrentCourse()
					if course then
						local trail = GAMESTATE:GetCurrentTrail(PLAYER_2)
						if trail then
							--local machine = PROFILEMAN:GetMachineProfile():GetHighScoreList(course,trail):GetHighScores()
							local profile = PROFILEMAN:GetProfile(PLAYER_2):GetHighScoreList(course,trail):GetHighScores()
							highscores[PLAYER_2] = #profile + add
							if #profile == 0 then
								output = "NO HIGHSCORES"
							else
								local adjust = 0
								for place,highscore in pairs(profile) do
									local begin = string.len(output)
									output = addToOutput(output,"#"..place..": "..string.format("%03.2f%%",highscore:GetPercentDP()*100).." | "..GetGradeNameFromGradeTier(highscore:GetGrade()).." | "..highscore:GetDate(),"\n")
									local stageAward = highscore:GetStageAward()
									if stageAward then coloring[#coloring+1] = {FIRST = begin, LAST = string.len(output)-begin, COLOR = states[stageAward]} else adjust = place-(isITGmania(20240600) and 1 or 0) end
								end
							end
							if ctrlHeld[PLAYER_2] then self:GetParent():stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-(127+15*math.max(0,math.min(highscores[PLAYER_2]-1,9)))*WideScreenDiff()) end
						end
					end
				else
					self:playcommand("ControlMenuClosedP2Message")
				end

				self:settext(output):ClearAttributes()
				for i,pair in pairs(coloring) do
					self:AddAttribute(pair.FIRST, {
						Length = pair.LAST,
						Diffuse = pair.COLOR
					})
				end
			end
		}
	},

	Def.ActorFrame{
		Condition=not isEtterna("0.55"),
		Name="LeaderboardP1",
		InitCommand=function(self) self:x(SCREEN_LEFT):y(SCREEN_BOTTOM-100*WideScreenDiff()):addx(-SCREEN_WIDTH):player(PLAYER_1):draworder(-3) end,
		OnCommand=function(self) self:decelerate(0.75):addx(SCREEN_WIDTH) end,
		OffCommand=function(self) self:accelerate(0.75):addx(-SCREEN_WIDTH) end,
		ShowCommand=function(self)
			local _,lines = string.gsub(self:GetChild("Text"):GetText(),"\n","")
			if not keyboardEnabled then lines = lines + 1 end
			self:stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-(127+15*lines)*WideScreenDiff()):playcommand("Update")
		end,
		HideCommand=function(self) self:stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-100*WideScreenDiff()) end,
		ShiftMenuOpenedP1MessageCommand=function(self) shiftHeld[PLAYER_1] = true self:playcommand((courseMode and GAMESTATE:GetCurrentCourse() or GAMESTATE:GetCurrentSong()) and "Show" or "Hide") end,
		ShiftMenuClosedP1MessageCommand=function(self) shiftHeld[PLAYER_1] = false self:playcommand("Hide") end,
		CurrentSongChangedMessageCommand=function(self) if not courseMode and shiftHeld[PLAYER_1] then if not GAMESTATE:GetCurrentSong() then self:playcommand("Hide") else self:playcommand("Show") end end end,
		CurrentCourseChangedMessageCommand=function(self) if courseMode and shiftHeld[PLAYER_1] then if not GAMESTATE:GetCurrentCourse() then self:playcommand("Hide") else self:playcommand("Show") end end end,
		Def.Sprite {
			Texture = THEME:GetPathB("ScreenEditMenu","underlay/main"),
			InitCommand=function(self) self:horizalign(right):vertalign(top):xy(300*WideScreenDiff(),-18*WideScreenDiff()):zoom(WideScreenDiff()):diffuse(Color("Red")) end
		},
		Def.BitmapText {
			Name = "Header",
			File = "_v 26px bold shadow",
			InitCommand=function(self) self:maxwidth(500):horizalign(left):vertalign(bottom):x(20*WideScreenDiff()):y(-12*WideScreenDiff()):shadowlength(0.5):zoom(0.5*WideScreenDiff()):diffusealpha(0) end,
			ShowCommand=function(self) self:stoptweening():decelerate(0.3):diffusealpha(1) end,
			HideCommand=function(self) self:stoptweening():accelerate(0.3):diffusealpha(0) end,
			UpdateCommand=function(self)
				local output = ""
				if isStepManiaYOnline(PLAYER_1) then
					if leaderboard[PLAYER_1] == 1 then output = "StepManiaY:" elseif leaderboard[PLAYER_1] == 2 then output = "StepManiaY EX:" end
				elseif isOutFoxOnline() then
					if getenv("SetScoreFA"..pname(PLAYER_1)) then output = "OutFox EX:" else output = "OutFox:" end
				elseif ThemePrefs.Get("EnableGrooveStats") then
					if leaderboard[PLAYER_1] == 1 then output = "GrooveStats:" elseif leaderboard[PLAYER_1] == 2 then output = "GrooveStats EX:" elseif leaderboard[PLAYER_1] == 3 then output = "Stamina RPG:" elseif leaderboard[PLAYER_1] == 4 then output = "International Timing League:" end
				end
				self:settext(output)
			end,
			UpdateP1MessageCommand=function(self,param)
				leaderboard[PLAYER_1] = param and param.pos or 1
				self:queuecommand("Update")
			end
		},
		Def.BitmapText {
			Name = "Text",
			File = "_v 26px bold white",
			InitCommand=function(self) self:maxwidth(500):horizalign(left):vertalign(top):x(20*WideScreenDiff()):y(-4*WideScreenDiff()):shadowlength(0.5):zoom(0.5*WideScreenDiff()) end,
			OnCommand=function() if isStepManiaYOnline(PLAYER_1) then MESSAGEMAN:Broadcast("StepManiaYBoardChanged",{Player=PLAYER_1}) end end,
			CurrentStepsP1ChangedMessageCommand=function(self) if not courseMode then self:playcommand("Update") end end,
			CurrentStepsChangedMessageCommand=function(self) if not courseMode then self:playcommand("Update") end end,
			CurrentTrailP1ChangedMessageCommand=function(self) if courseMode then self:playcommand("Update") end end,
			StepManiaYBoardChangedMessageCommand=function(self,params)
				if params.Player == PLAYER_1 then
					local board = STEPMANIAY:GetBoard(PLAYER_1)
					if board.State ~= "ready" then else
						if board.Pane then
							SMYCache[board.ChartHash] = board.Pane.itg
							EXCache[board.ChartHash] = board.Pane.ex
						end
					end
					self:playcommand("Update")
				end
			end,
			UpdateCommand=function(self)
				if courseMode then
					if isStepManiaYOnline(PLAYER_1) then
						output = "NO STEPMANIAY ONLINE IN COURSE MODE"
					elseif isOutFoxOnline() then
						output = "NO OUTFOX ONLINE IN COURSE MODE"
					elseif ThemePrefs.Get("EnableGrooveStats") then
						output = "NO GROOVESTATS IN COURSE MODE"
					end
				else
					local output = "LOADING..."
					local coloring = {}
					if shiftHeld[PLAYER_1] then
						local song = GAMESTATE:GetCurrentSong()
						if song then
							local steps = GAMESTATE:GetCurrentSteps(PLAYER_1)
							if steps then
								local GrooveStatsHash,cache
								if isStepManiaYOnline(PLAYER_1) then
									local filename = steps:GetFilename()
									local filetype = filename:match("[^.]+$"):lower()
									if filetype == "sm" or filetype == "ssc" or filetype == "edit" then
										GrooveStatsHash = LoadFromCache(song,steps,"GrooveStatsHash")
										GSH[PLAYER_1] = GrooveStatsHash
										if leaderboard[PLAYER_1] == 1 then
											cache = SMYCache[GrooveStatsHash]
										elseif leaderboard[PLAYER_1] == 2 then
											cache = EXCache[GrooveStatsHash]
										end
									else
										cache = {
											{
												["rank"] = 0,
												["score"] = 0,
												["name"] = "UNSUPPORTED",
												["rank"] = 0,
												["date"] = "1970-01-01 12:00:00",
											}
										}
									end
									if not cache then
										STEPMANIAY:RequestBoard(PLAYER_1)
									end
								elseif isOutFoxOnline() then
									local chartKey = steps:GetChartKey()
									GSH[PLAYER_1] = chartKey
									if getenv("SetScoreFA"..pname(PLAYER_1)) then cache = EXCache[chartKey] else cache = OFCache[chartKey] end
								elseif ThemePrefs.Get("EnableGrooveStats") then
									local filename = steps:GetFilename()
									local filetype = filename:match("[^.]+$"):lower()
									if filetype == "sm" or filetype == "ssc" or filetype == "edit" then
										GrooveStatsHash = LoadFromCache(song,steps,"GrooveStatsHash")
										GSH[PLAYER_1] = GrooveStatsHash
										if leaderboard[PLAYER_1] == 1 then
											cache = GSCache[GrooveStatsHash]
										elseif leaderboard[PLAYER_1] == 2 then
											cache = EXCache[GrooveStatsHash]
										elseif leaderboard[PLAYER_1] == 3 then
											cache = RPGCache[GrooveStatsHash]
										elseif leaderboard[PLAYER_1] == 4 then
											cache = ITLCache[GrooveStatsHash]
										end
									else
										cache = {
											{
												["rank"] = 0,
												["score"] = 0,
												["name"] = "UNSUPPORTED",
												["rank"] = 0,
												["date"] = "1970-01-01 12:00:00",
											}
										}
									end
								end
								if cache then
									checkSLUpdate()
									output = ""
									if isStepManiaYOnline(PLAYER_1) then
										for i=1,#cache do
											local begin = string.len(output)
											local add = ""
											if cache[i]["rate"] then add = " | x"..string.format("%1.2f",cache[i]["rate"]/100) end
											output = addToOutput(output,"#"..cache[i]["rank"].." | "..string.format("%03.2f%%",cache[i]["score"]/100).." | "..GetMachineTag(cache[i])..add.." | "..cache[i]["achieved_at"]:sub(1,19):gsub("T"," "),"\n")
											if cache[i]["is_fail"] or cache[i]["is_rival"] or cache[i]["is_self"] then
												coloring[#coloring+1] = {FIRST = begin, LAST = string.len(output)-begin, COLOR = cache[i]["is_fail"] and color("#FF0000") or cache[i]["is_rival"] and color("#AA00AA") or cache[i]["is_self"] and color("#00FF00") or color("#FFFFFF")}
											end
										end
									else
										for i=1,#cache do
											local begin = string.len(output)
											local add = ""
											if cache[i]["rate"] then add = " | x"..string.format("%1.2f",cache[i]["rate"]) end
											output = addToOutput(output,"#"..cache[i]["rank"].." | "..string.format("%03.2f%%",cache[i]["score"]/100).." | "..GetMachineTag(cache[i])..add.." | "..cache[i]["date"],"\n")
											if cache[i]["isFail"] or cache[i]["isRival"] or cache[i]["isSelf"] then
												coloring[#coloring+1] = {FIRST = begin, LAST = string.len(output)-begin, COLOR = cache[i]["isFail"] and color("#FF0000") or cache[i]["isRival"] and color("#AA00AA") or cache[i]["isSelf"] and color("#00FF00") or color("#FFFFFF")}
											end
										end
									end
									if output == "" then output = "NO SCORES" end
								elseif ThemePrefs.Get("EnableGrooveStats") or isOutFoxOnline() or isStepManiaYOnline(PLAYER_1) then
									if GS and GS.IsConnected and not GSCaching[GrooveStatsHash] then
										MESSAGEMAN:Broadcast("SendLeaderboardRequest")
									elseif isOutFoxOnline() and (not OFCaching[steps:GetChartKey()] or not EXCaching[steps:GetChartKey()]) then
										if getenv("SetScoreFA"..pname(PLAYER_1)) then MESSAGEMAN:Broadcast("SendOFEXLeaderboardRequest",{pn=PLAYER_1}) else MESSAGEMAN:Broadcast("SendOFLeaderboardRequest",{pn=PLAYER_1}) end
									else
										if isOutFoxOnline() or isStepManiaYOnline(PLAYER_1) then
										elseif ThemePrefs.Get("EnableGrooveStats") then
											leaderboard[PLAYER_1] = leaderboard[PLAYER_1] < 4 and leaderboard[PLAYER_1] + 1 or 1
											self:playcommand("Update")
										end
									end
								end
							end
						end
						local _,lines = string.gsub(output,"\n","")
						if not keyboardEnabled then lines = lines + 1 end
						self:GetParent():stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-(127+15.5*lines)*WideScreenDiff())
					end
					change[PLAYER_1] = output ~= "LOADING..."
					self:settext(output):ClearAttributes()
					for i,pair in pairs(coloring) do
						self:AddAttribute(pair.FIRST, {
							Length = pair.LAST,
							Diffuse = pair.COLOR
						})
					end
				end
			end,
			UpdateP1MessageCommand=function(self,param)
				leaderboard[PLAYER_1] = param and param.pos or 1
				self:queuecommand("Update")
			end
		}
	},

	Def.ActorFrame{
		Condition=not isEtterna("0.55"),
		Name="LeaderboardP2",
		InitCommand=function(self) self:x(SCREEN_RIGHT):y(SCREEN_BOTTOM-100*WideScreenDiff()):addx(SCREEN_WIDTH):player(PLAYER_2):draworder(-3) end,
		OnCommand=function(self) self:decelerate(0.75):addx(-SCREEN_WIDTH) end,
		OffCommand=function(self) self:accelerate(0.75):addx(SCREEN_WIDTH) end,
		ShowCommand=function(self)
			local _,lines = string.gsub(self:GetChild("Text"):GetText(),"\n","")
			if not keyboardEnabled then lines = lines + 1 end
			self:stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-(127+15*lines)*WideScreenDiff()):playcommand("Update")
		end,
		HideCommand=function(self) self:stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-100*WideScreenDiff()) end,
		ShiftMenuOpenedP2MessageCommand=function(self) shiftHeld[PLAYER_2] = true self:playcommand((courseMode and GAMESTATE:GetCurrentCourse() or GAMESTATE:GetCurrentSong()) and "Show" or "Hide") end,
		ShiftMenuClosedP2MessageCommand=function(self) shiftHeld[PLAYER_2] = false self:playcommand("Hide") end,
		CurrentSongChangedMessageCommand=function(self) if not courseMode and shiftHeld[PLAYER_2] then if not GAMESTATE:GetCurrentSong() then self:playcommand("Hide") else self:playcommand("Show") end end end,
		CurrentCourseChangedMessageCommand=function(self) if courseMode and shiftHeld[PLAYER_2] then if not GAMESTATE:GetCurrentCourse() then self:playcommand("Hide") else self:playcommand("Show") end end end,
		Def.Sprite {
			Texture = THEME:GetPathB("ScreenEditMenu","underlay/main"),
			InitCommand=function(self) self:horizalign(right):vertalign(top):xy(300*WideScreenDiff(),-18*WideScreenDiff()):zoom(WideScreenDiff()):diffuse(Color("Red")) end
		},
		Def.BitmapText {
			Name = "Header",
			File = "_v 26px bold shadow",
			Text = "GS:",
			InitCommand=function(self) self:maxwidth(500):horizalign(left):vertalign(bottom):x(20*WideScreenDiff()):y(-12*WideScreenDiff()):shadowlength(0.5):zoom(0.5*WideScreenDiff()):diffusealpha(0) end,
			ShowCommand=function(self) self:stoptweening():decelerate(0.3):diffusealpha(1) end,
			HideCommand=function(self) self:stoptweening():accelerate(0.3):diffusealpha(0) end,
			UpdateCommand=function(self)
				local output = ""
				if isStepManiaYOnline(PLAYER_2) then
					if leaderboard[PLAYER_2] == 1 then output = "StepManiaY:" elseif leaderboard[PLAYER_2] == 2 then output = "StepManiaY EX:" end
				elseif isOutFoxOnline() then
					if getenv("SetScoreFA"..pname(PLAYER_2)) then output = "OutFox EX:" else output = "OutFox:" end
				elseif ThemePrefs.Get("EnableGrooveStats") then
					if leaderboard[PLAYER_2] == 1 then output = "GrooveStats:" elseif leaderboard[PLAYER_2] == 2 then output = "GrooveStats EX:" elseif leaderboard[PLAYER_2] == 3 then output = "Stamina RPG:" elseif leaderboard[PLAYER_2] == 4 then output = "International Timing League:" end
				end
				self:settext(output)
			end,
			UpdateP2MessageCommand=function(self,param)
				leaderboard[PLAYER_2] = param and param.pos or 1
				self:queuecommand("Update")
			end
		},
		Def.BitmapText {
			Name = "Text",
			File = "_v 26px bold white",
			InitCommand=function(self) self:maxwidth(500):horizalign(right):vertalign(top):x(-20*WideScreenDiff()):y(-4*WideScreenDiff()):shadowlength(0.5):zoom(0.5*WideScreenDiff()) end,
			OnCommand=function() if isStepManiaYOnline(PLAYER_2) then MESSAGEMAN:Broadcast("StepManiaYBoardChanged",{Player=PLAYER_2}) end end,
			CurrentStepsP2ChangedMessageCommand=function(self) if not courseMode then self:playcommand("Update") end end,
			CurrentStepsChangedMessageCommand=function(self) if not courseMode then self:playcommand("Update") end end,
			CurrentTrailP2ChangedMessageCommand=function(self) if courseMode then self:playcommand("Update") end end,
			StepManiaYBoardChangedMessageCommand=function(self,params)
				if params.Player == PLAYER_2 then
					local board = STEPMANIAY:GetBoard(PLAYER_2)
					if board.State ~= "ready" then else
						if board.Pane then
							SMYCache[board.ChartHash] = board.Pane.itg
							EXCache[board.ChartHash] = board.Pane.ex
						end
					end
					self:playcommand("Update")
				end
			end,
			UpdateCommand=function(self)
				if courseMode then
					if isStepManiaYOnline(PLAYER_2) then
						output = "NO STEPMANIAY ONLINE IN COURSE MODE"
					elseif isOutFoxOnline() then
						output = "NO OUTFOX ONLINE IN COURSE MODE"
					elseif ThemePrefs.Get("EnableGrooveStats") then
						output = "NO GROOVESTATS IN COURSE MODE"
					end
				else
					local output = "LOADING..."
					local coloring = {}
					if shiftHeld[PLAYER_2] then
						local song = GAMESTATE:GetCurrentSong()
						if song then
							local steps = GAMESTATE:GetCurrentSteps(PLAYER_2)
							if steps then
								local GrooveStatsHash,cache
								if isStepManiaYOnline(PLAYER_2) then
									local board = STEPMANIAY:GetBoard(PLAYER_2)
									local filename = steps:GetFilename()
									local filetype = filename:match("[^.]+$"):lower()
									if filetype == "sm" or filetype == "ssc" or filetype == "edit" then
										GrooveStatsHash = LoadFromCache(song,steps,"GrooveStatsHash")
										GSH[PLAYER_2] = GrooveStatsHash
										if leaderboard[PLAYER_2] == 1 then
											cache = SMYCache[GrooveStatsHash]
										elseif leaderboard[PLAYER_2] == 2 then
											cache = EXCache[GrooveStatsHash]
										end
									else
										cache = {
											{
												["rank"] = 0,
												["score"] = 0,
												["name"] = "UNSUPPORTED",
												["rank"] = 0,
												["date"] = "1970-01-01 12:00:00",
											}
										}
									end
									if not cache then
										STEPMANIAY:RequestBoard(PLAYER_2)
									end
								elseif isOutFoxOnline() then
									local chartKey = steps:GetChartKey()
									GSH[PLAYER_2] = chartKey
									if getenv("SetScoreFA"..pname(PLAYER_2)) then cache = EXCache[chartKey] else cache = OFCache[chartKey] end
								elseif ThemePrefs.Get("EnableGrooveStats") then
									local filename = steps:GetFilename()
									local filetype = filename:match("[^.]+$"):lower()
									if filetype == "sm" or filetype == "ssc" or filetype == "edit" then
										GrooveStatsHash = LoadFromCache(song,steps,"GrooveStatsHash")
										GSH[PLAYER_2] = GrooveStatsHash
										if leaderboard[PLAYER_2] == 1 then
											cache = GSCache[GrooveStatsHash]
										elseif leaderboard[PLAYER_2] == 2 then
											cache = EXCache[GrooveStatsHash]
										elseif leaderboard[PLAYER_2] == 3 then
											cache = RPGCache[GrooveStatsHash]
										elseif leaderboard[PLAYER_2] == 4 then
											cache = ITLCache[GrooveStatsHash]
										end
									else
										cache = {
											{
												["rank"] = 0,
												["score"] = 0,
												["name"] = "UNSUPPORTED",
												["rank"] = 0,
												["date"] = "1970-01-01 12:00:00",
											}
										}
									end
								end
								if cache then
									checkSLUpdate()
									output = ""
									if isStepManiaYOnline(PLAYER_2) then
										for i=1,#cache do
											local begin = string.len(output)
											local add = ""
											if cache[i]["rate"] then add = " | x"..string.format("%1.2f",cache[i]["rate"]/100) end
											output = addToOutput(output,"#"..cache[i]["rank"].." | "..string.format("%03.2f%%",cache[i]["score"]/100).." | "..GetMachineTag(cache[i])..add.." | "..cache[i]["achieved_at"]:sub(1,19):gsub("T"," "),"\n")
											if cache[i]["is_fail"] or cache[i]["is_rival"] or cache[i]["is_self"] then
												coloring[#coloring+1] = {FIRST = begin, LAST = string.len(output)-begin, COLOR = cache[i]["is_fail"] and color("#FF0000") or cache[i]["is_rival"] and color("#AA00AA") or cache[i]["is_self"] and color("#00FF00") or color("#FFFFFF")}
											end
										end
									else
										for i=1,#cache do
											local begin = string.len(output)
											local add = ""
											if cache[i]["rate"] then add = " | x"..string.format("%1.2f",cache[i]["rate"]) end
											output = addToOutput(output,"#"..cache[i]["rank"].." | "..string.format("%03.2f%%",cache[i]["score"]/100).." | "..GetMachineTag(cache[i])..add.." | "..cache[i]["date"],"\n")
											if cache[i]["isFail"] or cache[i]["isRival"] or cache[i]["isSelf"] then
												coloring[#coloring+1] = {FIRST = begin, LAST = string.len(output)-begin, COLOR = cache[i]["isFail"] and color("#FF0000") or cache[i]["isRival"] and color("#AA00AA") or cache[i]["isSelf"] and color("#00FF00") or color("#FFFFFF")}
											end
										end
									end
									if output == "" then output = "NO SCORES" end
								elseif ThemePrefs.Get("EnableGrooveStats") or isOutFoxOnline() or isStepManiaYOnline(PLAYER_2) then
									if GS and GS.IsConnected and not GSCaching[GrooveStatsHash] then
										MESSAGEMAN:Broadcast("SendLeaderboardRequest")
									elseif isOutFoxOnline() and (not OFCaching[steps:GetChartKey()] or not EXCaching[steps:GetChartKey()]) then
										if getenv("SetScoreFA"..pname(PLAYER_2)) then MESSAGEMAN:Broadcast("SendOFEXLeaderboardRequest",{pn=PLAYER_2}) else MESSAGEMAN:Broadcast("SendOFLeaderboardRequest",{pn=PLAYER_2}) end
									else
										if isOutFoxOnline() or isStepManiaYOnline(PLAYER_2) then
										elseif ThemePrefs.Get("EnableGrooveStats") then
											leaderboard[PLAYER_2] = leaderboard[PLAYER_2] < 4 and leaderboard[PLAYER_2] + 1 or 1
											self:playcommand("Update")
										end
									end
								end
							end
						end
						local _,lines = string.gsub(output,"\n","")
						if not keyboardEnabled then lines = lines + 1 end
						self:GetParent():stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-(127+15.5*lines)*WideScreenDiff())
					end
					change[PLAYER_2] = output ~= "LOADING..."
					self:settext(output):ClearAttributes()
					for i,pair in pairs(coloring) do
						self:AddAttribute(pair.FIRST, {
							Length = pair.LAST,
							Diffuse = pair.COLOR
						})
					end
				end
			end,
			UpdateP2MessageCommand=function(self,param)
				leaderboard[PLAYER_2] = param and param.pos or 1
				self:queuecommand("Update")
			end
		}
	},

	Def.ActorFrame{
		Name="StepArtistP1",
		InitCommand=function(self) self:x(SCREEN_LEFT):y(SCREEN_BOTTOM-109*WideScreenDiff()):addx(-SCREEN_WIDTH):player(PLAYER_1):draworder(-2) end,
		OnCommand=function(self) self:decelerate(0.75):addx(SCREEN_WIDTH) end,
		OffCommand=function(self) self:accelerate(0.75):addx(-SCREEN_WIDTH) end,
		ShowCommand=function(self) self:stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-127*WideScreenDiff()) end,
		HideCommand=function(self) self:stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-109*WideScreenDiff()) end,
		SelectMenuOpenedMessageCommand=function(self,param)
			if param.Player == PLAYER_1 then
				self:playcommand((courseMode and GAMESTATE:GetCurrentCourse() or GAMESTATE:GetCurrentSong()) and "Show" or "Hide")
			end
		end,
		SelectMenuClosedMessageCommand=function(self,params) if params.Player == PLAYER_1 then self:playcommand("Hide") end end,
		Def.Sprite {
			Texture = THEME:GetPathG("_pane","elements/_artist "..(isFinal() and "final" or "normal")),
			InitCommand=function(self) self:horizalign(left):zoom(0.5*WideScreenDiff()) end
		},
		Def.BitmapText {
			File = "_v 26px bold white",
			InitCommand=function(self) self:maxwidth(350):horizalign(left):x(20*WideScreenDiff()):y(2*WideScreenDiff()):shadowlength(0.5):zoom(0.5*WideScreenDiff()) end,
			CurrentSongChangedMessageCommand=function(self) if not courseMode then if not GAMESTATE:GetCurrentSong() then self:playcommand("SelectMenuClosedMessage") end end end,
			CurrentCourseChangedMessageCommand=function(self) if courseMode then if not GAMESTATE:GetCurrentCourse() then self:playcommand("SelectMenuClosedMessage") end end end,
			CurrentStepsP1ChangedMessageCommand=function(self) if not courseMode then self:playcommand("Update") end end,
			CurrentStepsChangedMessageCommand=function(self) if not courseMode then self:playcommand("Update") end end,
			CurrentTrailP1ChangedMessageCommand=function(self) if courseMode then self:playcommand("Update") end end,
			UpdateCommand=function(self)
				local song = GAMESTATE:GetCurrentSong()
				local output = ""
				if song then
					local steps = GAMESTATE:GetCurrentSteps(PLAYER_1)
					if steps ~= nil then output = steps:GetAuthorCredit() end
				elseif courseMode then
					local trail = GAMESTATE:GetCurrentTrail(PLAYER_1)
					if trail then
						local entries = trail:GetTrailEntries()
						for i=1,#entries do
							if not string.find(output,entries[i]:GetSteps():GetAuthorCredit()) then
								output = addToOutput(output,entries[i]:GetSteps():GetAuthorCredit(),", ")
								if string.len(output) >= 50 then output = "Various" break end
							end
						end
					end
				else
					self:playcommand("SelectMenuClosedMessage")
				end

				if output ~= "" then output = "Stepartist: " .. output else output = "Stepartist: Unknown" end

				if string.find(output, "C. Foy") or string.find(output, "Foy") then
					self:diffuseshift():effectclock("beat"):effectcolor1(color("1,0.9,0.9,1")):effectcolor2(color("1,0.75,0.75,1"))
				else
					self:stopeffect()
				end

				self:settext(output)
			end
		}
	},
	Def.ActorFrame{
		Condition=not isEtterna("0.60"),
		Name="StepArtistP2",
		InitCommand=function(self) self:x(SCREEN_RIGHT):y(SCREEN_BOTTOM-109*WideScreenDiff()):addx(SCREEN_WIDTH):player(PLAYER_2):draworder(-2) end,
		OnCommand=function(self) self:decelerate(0.75):addx(-SCREEN_WIDTH) end,
		OffCommand=function(self) self:accelerate(0.75):addx(SCREEN_WIDTH) end,
		ShowCommand=function(self) self:stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-127*WideScreenDiff()) end,
		HideCommand=function(self) self:stoptweening():decelerate(0.3):y(SCREEN_BOTTOM-109*WideScreenDiff()) end,
		SelectMenuOpenedMessageCommand=function(self,param)
			if param.Player == PLAYER_2 then
				self:playcommand((courseMode and GAMESTATE:GetCurrentCourse() or GAMESTATE:GetCurrentSong()) and "Show" or "Hide")
			end
		end,
		SelectMenuClosedMessageCommand=function(self,params) if params.Player == PLAYER_2 then self:playcommand("Hide") end end,
		Def.Sprite {
			Texture = THEME:GetPathG("_pane","elements/_artist "..(isFinal() and "final" or "normal")),
			InitCommand=function(self) self:horizalign(left):zoomx(-0.5*WideScreenDiff()):zoomy(0.5*WideScreenDiff()) end
		},
		Def.BitmapText {
			File = "_v 26px bold white",
			InitCommand=function(self) self:maxwidth(350):horizalign(right):x(-20*WideScreenDiff()):y(2*WideScreenDiff()):shadowlength(0.5):zoom(0.5*WideScreenDiff()) end,
			CurrentSongChangedMessageCommand=function(self) if not courseMode then if not GAMESTATE:GetCurrentSong() then self:playcommand("SelectMenuClosedMessage") end end end,
			CurrentCourseChangedMessageCommand=function(self) if courseMode then if not GAMESTATE:GetCurrentCourse() then self:playcommand("SelectMenuClosedMessage") end end end,
			CurrentStepsP2ChangedMessageCommand=function(self) if not courseMode then self:playcommand("Update") end end,
			CurrentTrailP2ChangedMessageCommand=function(self) if courseMode then self:playcommand("Update") end end,
			UpdateCommand=function(self)
				local song = GAMESTATE:GetCurrentSong()
				local output = ""
				if song then
					local steps = GAMESTATE:GetCurrentSteps(PLAYER_2)
					if steps ~= nil then output = steps:GetAuthorCredit() end
				elseif courseMode then
					local trail = GAMESTATE:GetCurrentTrail(PLAYER_2)
					if trail then
						local entries = trail:GetTrailEntries()
						for i=1,#entries do
							if not string.find(output,entries[i]:GetSteps():GetAuthorCredit()) then
								output = addToOutput(output,entries[i]:GetSteps():GetAuthorCredit(),", ")
								if string.len(output) >= 50 then output = "Various" break end
							end
						end
					end
				else
					self:playcommand("SelectMenuClosedMessage")
				end

				if output ~= "" then output = "Stepartist: " .. output else output = "Stepartist: Unknown" end

				if string.find(output, "C. Foy") or string.find(output, "Foy") then
					self:diffuseshift():effectclock("beat"):effectcolor1(color("1,0.9,0.9,1")):effectcolor2(color("1,0.75,0.75,1"))
				else
					self:stopeffect()
				end

				self:settext(output)
			end
		}
	},
	Def.ActorFrame{
		Name="Pane",
		InitCommand=function(self) self:draworder(-1) end,
		Def.Sprite {
			Texture = THEME:GetPathG("_pane","elements/_ldifficulty "..(isFinal() and "final" or "normal")),
			InitCommand=function(self) self:x(SCREEN_CENTER_X+12*WideScreenDiff()):y(SCREEN_BOTTOM-8*WideScreenDiff()):zoom(WideScreenDiff()):horizalign(right):vertalign(bottom):player(PLAYER_1) end,
			OnCommand=function(self) self:addx(-SCREEN_WIDTH):sleep(0.5):decelerate(0.75):addx(SCREEN_WIDTH) end,
			OffCommand=function(self) self:accelerate(0.75):addx(-SCREEN_WIDTH) end
		},
		Def.Sprite {
			Texture = THEME:GetPathG("_pane","elements/_ldifficulty "..(isFinal() and "final" or "normal")),
			InitCommand=function(self) self:x(SCREEN_CENTER_X-12*WideScreenDiff()):y(SCREEN_BOTTOM-8*WideScreenDiff()):zoomx(-1*WideScreenDiff()):zoomy(WideScreenDiff()):horizalign(right):vertalign(bottom):player(PLAYER_2) end,
			OnCommand=function(self) self:addx(SCREEN_WIDTH):sleep(0.5):decelerate(0.75):addx(-SCREEN_WIDTH) end,
			OffCommand=function(self) self:accelerate(0.75):addx(SCREEN_WIDTH) end
		},
		Def.Sprite {
			Texture = THEME:GetPathG("_pane","elements/_lbase "..(isFinal() and "final" or "normal")),
			InitCommand=function(self) self:x(SCREEN_CENTER_X+26*WideScreenDiff()):y(SCREEN_BOTTOM):zoom(WideScreenDiff()):horizalign(right):vertalign(bottom) end,
			CurrentStepsP2ChangedMessageCommand=function(self) if IsNetSMOnline() then self:queuecommand("Recolor") end end,
			CurrentSongChangedMessageCommand=function(self) if IsNetSMOnline() then self:queuecommand("Recolor") end end,
			RecolorCommand=function(self)
				if GAMESTATE:GetMasterPlayerNumber() == PLAYER_2 then 
					local step = GAMESTATE:GetCurrentSteps(PLAYER_2)
					if step then self:diffuse(CustomDifficultyToColor(ToEnumShortString(step:GetDifficulty()))) else self:diffuse(color("White")) end
				end
			end,
			OnCommand=function(self) self:addx(-SCREEN_WIDTH):decelerate(0.75):addx(SCREEN_WIDTH) end,
			OffCommand=function(self) self:sleep(0.5):accelerate(0.75):addx(-SCREEN_WIDTH) end
		},
		Def.Sprite {
			Texture = THEME:GetPathG("_pane","elements/_basewidth "..(isFinal() and "final" or "normal")),
			InitCommand=function(self) self:x(SCREEN_CENTER_X-174*WideScreenDiff()):y(SCREEN_BOTTOM):zoom(WideScreenDiff()):horizalign(right):vertalign(bottom):zoomtowidth(SCREEN_WIDTH/2) end,
			CurrentStepsP2ChangedMessageCommand=function(self) if IsNetSMOnline() then self:queuecommand("Recolor") end end,
			CurrentSongChangedMessageCommand=function(self) if IsNetSMOnline() then self:queuecommand("Recolor") end end,
			RecolorCommand=function(self)
				if GAMESTATE:GetMasterPlayerNumber() == PLAYER_2 then 
					local step = GAMESTATE:GetCurrentSteps(PLAYER_2)
					if step then self:diffuse(CustomDifficultyToColor(ToEnumShortString(step:GetDifficulty()))) else self:diffuse(color("White")) end
				end
			end,
			OnCommand=function(self) self:addx(-SCREEN_WIDTH):decelerate(0.75):addx(SCREEN_WIDTH) end,
			OffCommand=function(self) self:sleep(0.5):accelerate(0.75):addx(-SCREEN_WIDTH) end
		},
		Def.Sprite {
			Texture = THEME:GetPathG("_pane","elements/_lbase "..(isFinal() and "final" or "normal")),
			InitCommand=function(self) self:x(SCREEN_CENTER_X+174*WideScreenDiff()):y(SCREEN_BOTTOM):zoomx(-1*WideScreenDiff()):zoomy(WideScreenDiff()):horizalign(left):vertalign(bottom) end,
			CurrentStepsP1ChangedMessageCommand=function(self) if IsNetSMOnline() then self:queuecommand("Recolor") end end,
			CurrentStepsChangedMessageCommand=function(self) if IsNetSMOnline() then self:queuecommand("Recolor") end end,
			CurrentSongChangedMessageCommand=function(self) if IsNetSMOnline() then self:queuecommand("Recolor") end end,
			RecolorCommand=function(self)
				if GAMESTATE:GetMasterPlayerNumber() == PLAYER_1 then
					local song = GAMESTATE:GetCurrentSong()
					if song then
						local step = GAMESTATE:GetCurrentSteps(PLAYER_1)
						if step then self:diffuse(CustomDifficultyToColor(ToEnumShortString(step:GetDifficulty()))) else self:diffuse(color("White")) end
					else
						self:diffuse(color("White"))
					end
				end
			end,
			OnCommand=function(self) self:addx(SCREEN_WIDTH):decelerate(0.75):addx(-SCREEN_WIDTH) end,
			OffCommand=function(self) self:sleep(0.5):accelerate(0.75):addx(SCREEN_WIDTH) end
		},
		Def.Sprite {
			Texture = THEME:GetPathG("_pane","elements/_basewidth "..(isFinal() and "final" or "normal")),
			InitCommand=function(self) self:x(SCREEN_CENTER_X+174*WideScreenDiff()):y(SCREEN_BOTTOM):zoom(WideScreenDiff()):horizalign(left):vertalign(bottom):zoomtowidth(SCREEN_WIDTH/2) end,
			CurrentStepsP1ChangedMessageCommand=function(self) if IsNetSMOnline() then self:queuecommand("Recolor") end end,
			CurrentStepsChangedMessageCommand=function(self) if IsNetSMOnline() then self:queuecommand("Recolor") end end,
			CurrentSongChangedMessageCommand=function(self) if IsNetSMOnline() then self:queuecommand("Recolor") end end,
			RecolorCommand=function(self)
				if GAMESTATE:GetMasterPlayerNumber() == PLAYER_1 then
					local song = GAMESTATE:GetCurrentSong()
					if song then
						local step = GAMESTATE:GetCurrentSteps(PLAYER_1)
						if step then self:diffuse(CustomDifficultyToColor(ToEnumShortString(step:GetDifficulty()))) else self:diffuse(color("White")) end
					else
						self:diffuse(color("White"))
					end
				end
			end,
			OnCommand=function(self) self:addx(SCREEN_WIDTH):decelerate(0.75):addx(-SCREEN_WIDTH) end,
			OffCommand=function(self) self:sleep(0.5):accelerate(0.75):addx(SCREEN_WIDTH) end
		},
		Online
	},
	Def.ActorFrame{
		CurrentSongChangedMessageCommand=function(self)
			local song = GAMESTATE:GetCurrentSong()
			if song then
				local spmp = VersionDateCheck(20150300) and song:GetPreviewMusicPath() or GetPreviewMusicPath(song)
				local effectclock = spmp ~= "" and "beat" or "timerglobal"
				self:RunCommandsRecursively( function(self) self:effectclock(effectclock) end )
			else
				self:RunCommandsRecursively( function(self) self:effectclock("beat") end )
			end
		end,
		Def.ActorFrame{
			Condition=GAMESTATE:IsPlayerEnabled(PLAYER_1) and not isDouble(),
			Name="LightP1",
			Def.Sprite {
				Texture = THEME:GetPathG("_pane elements/_lneon",isFinal() and "final" or "normal"),
				InitCommand=function(self) self:x(SCREEN_CENTER_X-90*WideScreenDiff()):y(SCREEN_BOTTOM-76*WideScreenDiff()):zoom(WideScreenDiff()):horizalign(right):vertalign(bottom):diffuseshift():effectcolor1(color("#bed0ff")):effectcolor2(color("#767676")):effectoffset(0):effectclock("beat") end,
				OnCommand=function(self) self:addx(-SCREEN_WIDTH):decelerate(0.75):addx(SCREEN_WIDTH) end,
				OffCommand=function(self) self:sleep(0.5):accelerate(0.75):addx(-SCREEN_WIDTH) end
			},
			Def.Sprite {
				Texture = THEME:GetPathG("_pane elements/_neonwidth",isFinal() and "final" or "normal"),
				InitCommand=function(self) self:x(SCREEN_CENTER_X-146*WideScreenDiff()):y(SCREEN_BOTTOM-76*WideScreenDiff()):zoom(WideScreenDiff()):horizalign(right):vertalign(bottom):zoomtowidth(SCREEN_WIDTH/2):diffuseshift():effectcolor1(color("#bed0ff")):effectcolor2(color("#767676")):effectoffset(0):effectclock("beat") end,
				OnCommand=function(self) self:addx(-SCREEN_WIDTH):decelerate(0.75):addx(SCREEN_WIDTH) end,
				OffCommand=function(self) self:sleep(0.5):accelerate(0.75):addx(-SCREEN_WIDTH) end
			}
		},
		Def.ActorFrame{
			Condition=not isEtterna("0.60") and GAMESTATE:IsPlayerEnabled(PLAYER_2) and not isDouble(),
			Name="LightP2",
			Def.Sprite {
				Texture = THEME:GetPathG("_pane elements/_lneon",isFinal() and "final" or "normal"),
				InitCommand=function(self) self:x(SCREEN_CENTER_X+146*WideScreenDiff()):y(SCREEN_BOTTOM-76*WideScreenDiff()):zoomx(-1*WideScreenDiff()):zoomy(WideScreenDiff()):horizalign(left):vertalign(bottom):diffuseshift():effectcolor1(color("#bed0ff")):effectcolor2(color("#767676")):effectoffset(0):effectclock("beat") end,
				OnCommand=function(self) self:addx(SCREEN_WIDTH):decelerate(0.75):addx(-SCREEN_WIDTH) end,
				OffCommand=function(self) self:sleep(0.5):accelerate(0.75):addx(SCREEN_WIDTH) end
			},
			Def.Sprite {
				Texture = THEME:GetPathG("_pane elements/_neonwidth",isFinal() and "final" or "normal"),
				InitCommand=function(self) self:x(SCREEN_CENTER_X+146*WideScreenDiff()):y(SCREEN_BOTTOM-76*WideScreenDiff()):zoom(WideScreenDiff()):horizalign(left):vertalign(bottom):zoomtowidth(SCREEN_WIDTH/2):diffuseshift():effectcolor1(color("#bed0ff")):effectcolor2(color("#767676")):effectoffset(0):effectclock("beat") end,
				OnCommand=function(self) self:addx(SCREEN_WIDTH):decelerate(0.75):addx(-SCREEN_WIDTH) end,
				OffCommand=function(self) self:sleep(0.5):accelerate(0.75):addx(SCREEN_WIDTH) end
			}
		},
		Def.ActorFrame{
			Condition=isDouble(),
			Name="LightDouble",
			Def.ActorFrame{
				Name="LeftSide",
				Def.Sprite {
					Texture = THEME:GetPathG("_pane elements/_lneon",isFinal() and "final" or "normal"),
					InitCommand=function(self) self:x(SCREEN_CENTER_X-90*WideScreenDiff()):y(SCREEN_BOTTOM-76*WideScreenDiff()):zoom(WideScreenDiff()):horizalign(right):vertalign(bottom):diffuseshift():effectcolor1(color("#bed0ff")):effectcolor2(color("#767676")):effectoffset(0):effectclock("beat") end,
					OnCommand=function(self) self:addx(-SCREEN_WIDTH):decelerate(0.75):addx(SCREEN_WIDTH) end,
					OffCommand=function(self) self:sleep(0.5):accelerate(0.75):addx(-SCREEN_WIDTH) end
				},
				Def.Sprite {
					Texture = THEME:GetPathG("_pane elements/_neonwidth",isFinal() and "final" or "normal"),
					InitCommand=function(self) self:x(SCREEN_CENTER_X-146*WideScreenDiff()):y(SCREEN_BOTTOM-76*WideScreenDiff()):zoom(WideScreenDiff()):horizalign(right):vertalign(bottom):zoomtowidth(SCREEN_WIDTH/2):diffuseshift():effectcolor1(color("#bed0ff")):effectcolor2(color("#767676")):effectoffset(0):effectclock("beat") end,
					OnCommand=function(self) self:addx(-SCREEN_WIDTH):decelerate(0.75):addx(SCREEN_WIDTH) end,
					OffCommand=function(self) self:sleep(0.5):accelerate(0.75):addx(-SCREEN_WIDTH) end
				}
			},
			Def.ActorFrame{
				Name="RightSide",
				Def.Sprite {
					Texture = THEME:GetPathG("_pane elements/_lneon",isFinal() and "final" or "normal"),
					InitCommand=function(self) self:x(SCREEN_CENTER_X+146*WideScreenDiff()):y(SCREEN_BOTTOM-76*WideScreenDiff()):zoomx(-1*WideScreenDiff()):zoomy(WideScreenDiff()):horizalign(left):vertalign(bottom):diffuseshift():effectcolor1(color("#bed0ff")):effectcolor2(color("#767676")):effectoffset(0):effectclock("beat") end,
					OnCommand=function(self) self:addx(SCREEN_WIDTH):decelerate(0.75):addx(-SCREEN_WIDTH) end,
					OffCommand=function(self) self:sleep(0.5):accelerate(0.75):addx(SCREEN_WIDTH) end
				},
				Def.Sprite {
					Texture = THEME:GetPathG("_pane elements/_neonwidth",isFinal() and "final" or "normal"),
					InitCommand=function(self) self:x(SCREEN_CENTER_X+146*WideScreenDiff()):y(SCREEN_BOTTOM-76*WideScreenDiff()):zoom(WideScreenDiff()):horizalign(left):vertalign(bottom):zoomtowidth(SCREEN_WIDTH/2):diffuseshift():effectcolor1(color("#bed0ff")):effectcolor2(color("#767676")):effectoffset(0):effectclock("beat") end,
					OnCommand=function(self) self:addx(SCREEN_WIDTH):decelerate(0.75):addx(-SCREEN_WIDTH) end,
					OffCommand=function(self) self:sleep(0.5):accelerate(0.75):addx(SCREEN_WIDTH) end
				}
			}
		}
	},
	Def.ActorFrame{
		Name="PaneDisplayArea",
		InitCommand=function(self) self:y(SCREEN_BOTTOM-184*WideScreenDiff()):zoom(WideScreenDiff()) end,
		Def.ActorFrame{
			Name="PaneDisplayP1",
			Condition=GAMESTATE:IsHumanPlayer(PLAYER_1),
			InitCommand=function(self) self:x(SCREEN_LEFT+SCREEN_WIDTH/5.415/WideScreenDiff()):player(PLAYER_1) end,
			loadfile(THEME:GetPathG("_pane","icons"))(PLAYER_1),
			loadfile(THEME:GetPathG("_pane","fill"))(PLAYER_1),
			loadfile(THEME:GetPathG("_pane","steps"))(PLAYER_1),
			loadfile(THEME:GetPathG("_pane","numbers"))(PLAYER_1)..{ InitCommand=function(self) self:y(129) end },
			loadfile(THEME:GetPathG("_pane","avatar"))(PLAYER_1),
			loadfile(THEME:GetPathG("_player","scores"))(PLAYER_1),
			loadfile(THEME:GetPathG("_player","counter"))(PLAYER_1)..{ Condition=ThemePrefs.Get("ShowSongsChartsCounter") },
			loadfile(THEME:GetPathG("_player","steps"))(PLAYER_1),
			loadfile(THEME:GetPathG("_player","groovestats"))(PLAYER_1)..{ Condition=ThemePrefs.Get("EnableGrooveStats") }
		},
		Def.ActorFrame{
			Name="PaneDisplayP2",
			Condition=not isEtterna("0.60") and GAMESTATE:IsHumanPlayer(PLAYER_2),
			InitCommand=function(self) self:x(SCREEN_RIGHT/WideScreenDiff()-SCREEN_WIDTH/5.415/WideScreenDiff()):player(PLAYER_2) end,
			loadfile(THEME:GetPathG("_pane","icons"))(PLAYER_2),
			loadfile(THEME:GetPathG("_pane","fill"))(PLAYER_2),
			loadfile(THEME:GetPathG("_pane","steps"))(PLAYER_2),
			loadfile(THEME:GetPathG("_pane","numbers"))(PLAYER_2)..{ InitCommand=function(self) self:y(129) end },
			loadfile(THEME:GetPathG("_pane","avatar"))(PLAYER_2),
			loadfile(THEME:GetPathG("_player","scores"))(PLAYER_2),
			loadfile(THEME:GetPathG("_player","counter"))(PLAYER_2)..{ Condition=ThemePrefs.Get("ShowSongsChartsCounter") },
			loadfile(THEME:GetPathG("_player","steps"))(PLAYER_2),
			loadfile(THEME:GetPathG("_player","groovestats"))(PLAYER_2)..{ Condition=ThemePrefs.Get("EnableGrooveStats") }
		}
	},
	loadfile(THEME:GetPathB("ScreenWithMenuElements","underlay/_sides"))()..{ InitCommand=function(self) self:ztest(true) end },
	loadfile(THEME:GetPathB("ScreenWithMenuElements","underlay/_base"))(),
	loadfile(THEME:GetPathB("ScreenWithMenuElements","underlay/_expandtop"))(),
	t,

	Def.ActorFrame{
		InitCommand=function(self) self:y(isFinal() and SCREEN_BOTTOM-54*WideScreenDiff() or SCREEN_BOTTOM-51*WideScreenDiff()) end,
		HelpDisplay,
	},
	Def.ActorFrame{
		Name="SelButtonMenu",
		InitCommand=function(self) self:y(isFinal() and SCREEN_BOTTOM-54*WideScreenDiff() or SCREEN_BOTTOM-51*WideScreenDiff()):visible(DifficultyChangingAvailable()) end,
		Def.ActorFrame{
			InitCommand=function(self) self:x(SCREEN_CENTER_X-100*WideScreenDiff()) end,
			Def.BitmapText {
				File = "_v 26px bold black",
				Text="&MENULEFT;",
				OnCommand=function(self) self:addy(36*WideScreenDiff()):x(-5*WideScreenDiff()):horizalign(right):zoomx(0.5*WideScreenDiff()):zoomy(0.7*WideScreenDiff()):diffusealpha(0):shadowlength(0) end,
				OffCommand=function(self) self:linear(0.3):diffusealpha(0) end,
				SelectMenuOpenedMessageCommand=function(self) self:stoptweening():bounceend(0.2):diffusealpha(1):zoomx(0.7*WideScreenDiff()) end,
				SelectMenuClosedMessageCommand=function(self) self:stoptweening():linear(0.2):diffusealpha(0):zoomx(0.5*WideScreenDiff()) end
			},
			Def.BitmapText {
				File = "_v 26px bold black",
				Text="Easier",
				OnCommand=function(self) self:addy(36*WideScreenDiff()):x(0):horizalign(left):zoomx(0.5*WideScreenDiff()):zoomy(0.7*WideScreenDiff()):diffusealpha(0):diffuseramp():effectperiod(1):effectoffset(0.20):effectclock('beat'):effectcolor1(color("#FFFFFF")):effectcolor2(color("#20D020")):shadowlength(0) end,
				OffCommand=function(self) self:linear(0.3):diffusealpha(0) end,
				SelectMenuOpenedMessageCommand=function(self) self:stoptweening():bounceend(0.2):diffusealpha(1):zoomx(0.7*WideScreenDiff()) end,
				SelectMenuClosedMessageCommand=function(self) self:stoptweening():linear(0.2):diffusealpha(0):zoomx(0.5*WideScreenDiff()) end
			}
		},
		Def.ActorFrame{
			InitCommand=function(self) self:x(SCREEN_CENTER_X+100*WideScreenDiff()) end,
			Def.BitmapText {
				File = "_v 26px bold black",
				Text="Harder",
				OnCommand=function(self) self:addy(36*WideScreenDiff()):x(0):horizalign(right):zoomx(0.5*WideScreenDiff()):zoomy(0.7*WideScreenDiff()):diffusealpha(0):diffuseramp():effectperiod(1):effectoffset(0.20):effectclock('beat'):effectcolor1(color("#FFFFFF")):effectcolor2(color("#E06060")):shadowlength(0) end,
				OffCommand=function(self) self:linear(0.3):diffusealpha(0) end,
				SelectMenuOpenedMessageCommand=function(self) self:stoptweening():bounceend(0.2):diffusealpha(1):zoomx(0.7*WideScreenDiff()) end,
				SelectMenuClosedMessageCommand=function(self) self:stoptweening():linear(0.2):diffusealpha(0):zoomx(0.5*WideScreenDiff()) end
			},
			Def.BitmapText {
				File = "_v 26px bold black",
				Text="&MENURIGHT;",
				OnCommand=function(self) self:addy(36*WideScreenDiff()):x(15*WideScreenDiff()):zoomx(0.5*WideScreenDiff()):zoomy(0.7*WideScreenDiff()):diffusealpha(0):shadowlength(0) end,
				OffCommand=function(self) self:linear(0.3):diffusealpha(0) end,
				SelectMenuOpenedMessageCommand=function(self) self:stoptweening():bounceend(0.2):diffusealpha(1):zoomx(0.7*WideScreenDiff()) end,
				SelectMenuClosedMessageCommand=function(self) self:stoptweening():linear(0.2):diffusealpha(0):zoomx(0.5*WideScreenDiff()) end
			}
		}
	},
	Def.Sprite {
		Texture = THEME:GetPathG("ScreenSelectMusic","OptionsMessage"),
		InitCommand=function(self) self:Center():pause():diffusealpha(0) end,
		ShowPressStartForOptionsCommand=function(self) self:zoom(1.15*WideScreenDiff()):diffusealpha(0):decelerate(0.07):zoom(WideScreenDiff()):diffusealpha(1) end,
		ShowEnteringOptionsCommand=function(self) self:stoptweening():zoomy(0):setstate(1):accelerate(0.07):zoomy(WideScreenDiff()) end,
		HidePressStartForOptionsCommandCommand=function(self) self:stoptweening():linear(0.3):cropleft(1.3) end
	},
	Def.ActorFrame{
		Name="OptionsListBaseP1",
		InitCommand=function(self) self:x(SCREEN_CENTER_X-220*WideScreenDiff()):y(SCREEN_CENTER_Y+22*WideScreenDiff()):zoomy(WideScreenDiff()):zoomx(isFinal() and 1.1*WideScreenDiff() or 1*WideScreenDiff()) end,
		Def.Sprite {
			Texture = THEME:GetPathG("options pane",isFinal() and "final" or "normal"),
			InitCommand=function(self) self:diffusealpha(0):zoomx(0.6) end,
			OptionsListOpenedMessageCommand=function(self,params)
				if params.Player == PLAYER_1 then self:stoptweening():linear(0.2):diffusealpha(1):zoomx(1) end
			end,
			OptionsListClosedMessageCommand=function(self,params)
				if params.Player == PLAYER_1 then self:stoptweening():linear(0.2):diffusealpha(0):zoomx(0.6) end
			end
		},
		Def.Sprite {
			Texture = THEME:GetPathG("options pane",isFinal() and "final" or "normal"),
			InitCommand=function(self) self:blend(Blend.Add):diffusealpha(0) end,
			OptionsListOpenedMessageCommand=function(self,params)
				if params.Player == PLAYER_1 then self:stoptweening():diffusealpha(0) end
			end,
			OptionsListClosedMessageCommand=function(self,params)
				if params.Player == PLAYER_1 then self:stoptweening():diffusealpha(0) end
			end,
			OptionsListResetMessageCommand=function(self,params)
				if params.Player == PLAYER_1 then self:stoptweening():diffusealpha(1):linear(0.2):diffusealpha(0) end
			end
		}
	},
	Def.ActorFrame{
		Name="OptionsListBaseP2",
		Condition=not isEtterna("0.60"),
		InitCommand=function(self) self:x(SCREEN_CENTER_X+220*WideScreenDiff()):y(SCREEN_CENTER_Y+22*WideScreenDiff()):zoomy(WideScreenDiff()):zoomx(isFinal() and 1.1*WideScreenDiff() or 1*WideScreenDiff()) end,
		Def.Sprite {
			Texture = THEME:GetPathG("options pane",isFinal() and "final" or "normal"),
			InitCommand=function(self) self:zoomx(-1):diffusealpha(0):zoomx(0.6) end,
			OptionsListOpenedMessageCommand=function(self,params)
				if params.Player == PLAYER_2 then self:stoptweening():linear(0.2):diffusealpha(1):zoomx(1) end
			end,
			OptionsListClosedMessageCommand=function(self,params)
				if params.Player == PLAYER_2 then self:stoptweening():linear(0.2):diffusealpha(0):zoomx(0.6) end
			end
		},
		Def.Sprite {
			Texture = THEME:GetPathG("options pane",isFinal() and "final" or "normal"),
			InitCommand=function(self) self:zoomx(-1):blend(Blend.Add):diffusealpha(0) end,
			OptionsListOpenedMessageCommand=function(self,params)
				if params.Player == PLAYER_2 then self:stoptweening():diffusealpha(0) end
			end,
			OptionsListClosedMessageCommand=function(self,params)
				if params.Player == PLAYER_2 then self:stoptweening():diffusealpha(0) end
			end,
			OptionsListResetMessageCommand=function(self,params)
				if params.Player == PLAYER_2 then self:stoptweening():diffusealpha(1):linear(0.2):diffusealpha(0) end
			end
		}
	},
	loadfile(THEME:GetPathB("","_coins"))(),
	Def.ActorFrame{
		Def.ActorFrame{
			Condition=ThemePrefs.Get("ShowPlayerSteps"),
			Def.ActorFrame{
				Condition=GAMESTATE:IsHumanPlayer(PLAYER_1),
				Name="StepsPlayerP1",
				InitCommand=function(self)
					local adjust = WideScaleFixed(95*WideScreenDiff(),130*WideScreenDiff())
					self:x(SCREEN_CENTER_X-adjust):y(SCREEN_BOTTOM-11*WideScreenDiff())
				end,
				OnCommand=function(self) self:addy(100):decelerate(0.6):addy(-100) end,
				OffCommand=function(self) self:accelerate(0.5):addy(100) end,
				Def.BitmapText {
					File = "_v 26px bold black",
					OnCommand=function(self)
						local steps = getenv("StepsPlayedP1")+StepsPlayerP1Adjust
						self:settext(steps.." Steps"):zoom(0.5*WideScreenDiff()):diffuse(PlayerColor(PLAYER_1)):shadowlength(0):halign(1):valign(1):vertspacing(-8)
					end
				}
			},
			Def.ActorFrame{
				Condition=not isEtterna("0.60") and GAMESTATE:IsHumanPlayer(PLAYER_2),
				Name="StepsPlayerP2",
				InitCommand=function(self)
					local adjust = WideScaleFixed(95*WideScreenDiff(),130*WideScreenDiff())
					self:x(SCREEN_CENTER_X+adjust):y(SCREEN_BOTTOM-11*WideScreenDiff())
				end,
				OnCommand=function(self) self:addy(100):decelerate(0.6):addy(-100) end,
				OffCommand=function(self) self:accelerate(0.5):addy(100) end,
				Def.BitmapText {
					File = "_v 26px bold black",
					OnCommand=function(self)
						local steps = getenv("StepsPlayedP2")+StepsPlayerP2Adjust
						self:settext(steps.." Steps"):zoom(0.5*WideScreenDiff()):diffuse(PlayerColor(PLAYER_2)):shadowlength(0):halign(0):valign(1):vertspacing(-8)
					end
				}
			}
		},
		Def.ActorFrame{
			Condition=ThemePrefs.Get("ShowSessionTime"),
			Def.ActorFrame{
				Name="Session",
				InitCommand=function(self) self:CenterX():y(isFinal() and SCREEN_BOTTOM-70*WideScreenDiff() or SCREEN_BOTTOM-67*WideScreenDiff()) end,
				OnCommand=function(self) self:addy(100):decelerate(0.6):addy(-100) end,
				OffCommand=function(self) self:accelerate(0.5):addy(100) end,
				Def.BitmapText {
					File = "_v 26px bold black",
					InitCommand=function(self) self:zoom(0.5*WideScreenDiff()):playcommand("Set") end,
					SetCommand=function(self)
						local time = GetTimeSinceStart() - getenv("SessionStart") + SessionTimeAdjust
						self:settext( string.format('Session Time: %02i:%02i', math.floor(time/60), math.floor(time%60))):sleep(1/6):queuecommand("Set")
					end
				}
			},
			Def.ActorFrame{
				Condition=GAMESTATE:IsHumanPlayer(PLAYER_1),
				Name="TimePlayerP1",
				InitCommand=function(self)
					local adjust = WideScaleFixed(95*WideScreenDiff(),130*WideScreenDiff())
					self:x(SCREEN_CENTER_X-adjust):y(SCREEN_BOTTOM-22*WideScreenDiff())
				end,
				OnCommand=function(self) self:addy(100):decelerate(0.6):addy(-100) end,
				OffCommand=function(self) self:accelerate(0.5):addy(100) end,
				Def.BitmapText {
					File = "_v 26px bold black",
					OnCommand=function(self)
						local time = getenv("TimePlayedP1")+TimePlayerP1Adjust
						if time >= 60*60 then
							self:settext(string.format('%2im %02im %02is',math.floor(time/60/60),math.floor(time/60%60),math.floor(time%60*100)/100))
						else
							self:settext(string.format('%2im %02is',math.floor(time/60),math.floor(time%60*100)/100))
						end
						self:zoom(0.5*WideScreenDiff()):diffuse(PlayerColor(PLAYER_1)):shadowlength(0):halign(1):valign(1):vertspacing(-8)
					end
				}
			},
			Def.ActorFrame{
				Condition=not isEtterna("0.60") and GAMESTATE:IsHumanPlayer(PLAYER_2),
				Name="TimePlayerP2",
				InitCommand=function(self)
					local adjust = WideScaleFixed(95*WideScreenDiff(),130*WideScreenDiff())
					self:x(SCREEN_CENTER_X+adjust):y(SCREEN_BOTTOM-22*WideScreenDiff())
				end,
				OnCommand=function(self) self:addy(100):decelerate(0.6):addy(-100) end,
				OffCommand=function(self) self:accelerate(0.5):addy(100) end,
				Def.BitmapText {
					File = "_v 26px bold black",
					OnCommand=function(self)
						local time = getenv("TimePlayedP2")+TimePlayerP2Adjust
						if time >= 60*60 then
							self:settext( string.format('%2im %02im %02is',math.floor(time/60/60),math.floor(time/60%60),math.floor(time%60*100)/100))
						else
							self:settext( string.format('%2im %02is',math.floor(time/60),math.floor(time%60*100)/100))
						end
						self:zoom(0.5*WideScreenDiff()):diffuse(PlayerColor(PLAYER_2)):shadowlength(0):halign(0):valign(1):vertspacing(-8)
					end
				}
			}
		}
	},
	Leaderboard,
	Def.ActorFrame{
		Name="Slots",
		InitCommand=function(self) self:diffusealpha(0) end,
		ReturnMessageCommand=function(self) self:queuecommand("Check") end,
		CheckCommand=function(self)
			if SCREENMAN:GetTopScreen():GetName() ~= SelectMusicOrCourse() then
				self:sleep(1/6):queuecommand("Check")
			else
				local screen = SCREENMAN:GetTopScreen()
				screen:GetMusicWheel():Move(1)
				screen:GetMusicWheel():Move(-1)
				screen:GetMusicWheel():Move(0)
			end
		end,
		BackgroundOnMessageCommand=function(self)
			for pn in ivalues(GAMESTATE:GetHumanPlayers()) do SCREENMAN:set_input_redirected(pn,true) end
			MESSAGEMAN:Broadcast("Change")
			self:diffusealpha(1)
		end,
		BackgroundOffMessageCommand=function(self)
			for pn in ivalues(GAMESTATE:GetHumanPlayers()) do SCREENMAN:set_input_redirected(pn,false) end
			self:diffusealpha(0)
		end,
		ChangeMessageCommand=function(self)
			for i=1,9 do
				local current = ((i-4+selected-1) % #selection)+1
				self:GetChild("Slots"):GetChild("Slot"..i):settext(selection[current]:GetDisplayMainTitle())
			end

			local display = (selected % #selection)+1
			local bnpath = selection[display]:GetBannerPath()
			if not bnpath or bnpath == "" then bnpath = THEME:GetPathG("Common", "fallback banner") end
			local BPMs = selection[display]:GetDisplayBpms()

			self:GetChild("Slots"):GetChild("Banner"):LoadBackground(bnpath)
			self:GetChild("Slots"):GetChild("Search"):settext(search)
			self:GetChild("Slots"):GetChild("Result"):settext(display.."/"..#selection)
			self:GetChild("Slots"):GetChild("Title"):settext(selection[display]:GetDisplayMainTitle() or "")
			self:GetChild("Slots"):GetChild("Subtitle"):settext(selection[display]:GetDisplaySubTitle() or "")
			self:GetChild("Slots"):GetChild("Artist"):settext(selection[display]:GetDisplayArtist() or "")
			self:GetChild("Slots"):GetChild("BPMs"):settext(BPMs[1] == BPMs[2] and math.round(BPMs[1]) or math.round(BPMs[1]).."-"..math.round(BPMs[2]))
			self:GetChild("Slots"):GetChild("Pack"):settext(selection[display]:GetGroupName() or "")

			local difficulties = ""
			local difficulty = {
				["Difficulty_Beginner"]="",["Difficulty_Easy"]="",["Difficulty_Medium"]="",["Difficulty_Hard"]="",["Difficulty_Challenge"]="",["Difficulty_Edit"]="",
				["Difficulty_D1"]="",["Difficulty_D2"]="",["Difficulty_D3"]="",["Difficulty_D4"]="",["Difficulty_D5"]="",
				["Difficulty_D6"]="",["Difficulty_D7"]="",["Difficulty_D8"]="",["Difficulty_D9"]="",["Difficulty_D10"]="",
				["Difficulty_D11"]="",["Difficulty_D12"]="",["Difficulty_D13"]="",["Difficulty_D14"]="",["Difficulty_D15"]=""
			}
			for steps in ivalues(selection[display]:GetStepsByStepsType(category)) do
				difficulty[steps:GetDifficulty()]=addToOutput(difficulty[steps:GetDifficulty()],steps:GetMeter(),"|")
			end
			local coloring = {}
			for diff in ivalues(difficultyList) do
				if difficulty[diff] ~= "" then
					local begin = string.len(difficulties)
					if begin > 0 then begin = begin + 1 end
					difficulties=addToOutput(difficulties,difficulty[diff],"|")
					coloring[#coloring+1] = {FIRST = begin, LAST = string.len(difficulties)-begin, COLOR = DifficultyToColor(diff)}
				end
			end

			self:GetChild("Slots"):GetChild("Difficulties"):settext(difficulties):ClearAttributes()
			for i,pair in pairs(coloring) do
				self:GetChild("Slots"):GetChild("Difficulties"):AddAttribute(pair.FIRST, {
					Length = pair.LAST,
					Diffuse = pair.COLOR
				})
			end
		end,
		Def.Quad{
			InitCommand=function(self) self:FullScreen():diffuse(color("0,0,0,0.5")) end,
		},
		Def.Sprite {
			Texture = THEME:GetPathG("ScreenOptions","page/search page"),
			InitCommand=function(self) self:Center():zoom(WideScreenDiff()) end
		},
		Def.Sprite {
			Texture = THEME:GetPathB("ScreenOptions","overlay/_frame"),
			InitCommand=function(self) self:Center():zoom(WideScreenDiff()) end
		},
		Def.Sprite {
			Texture = THEME:GetPathG("ScreenSelectMusic","Triangle/glow"),
			InitCommand=function(self) self:xy(SCREEN_CENTER_X-272,SCREEN_CENTER_Y-7):zoomx(-1):halign(0) end
		},
		Def.ActorFrame{
			Name="Slots",
			Def.BitmapText {
				File = "_v 26px bold white",
				Text="Search:",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+7.5,SCREEN_CENTER_Y-20+20*-5.5):zoom(2/3):maxwidth(100):valign(0):halign(0):shadowlength(0):vertspacing(-3) end
			},
			Def.BitmapText {
				Name="Search",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+77.5,SCREEN_CENTER_Y-20+20*-5.5):zoom(2/3):maxwidth(310):valign(0):halign(0):shadowlength(0):vertspacing(-3) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text="Result:",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+7.5,SCREEN_CENTER_Y-20+20*-4.5):zoom(2/3):maxwidth(100):valign(0):halign(0):shadowlength(0):vertspacing(-3) end
			},
			Def.BitmapText {
				Name="Result",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+77.5,SCREEN_CENTER_Y-20+20*-4.5):zoom(2/3):maxwidth(310):valign(0):halign(0):shadowlength(0):vertspacing(-3) end
			},
			Def.Sprite {
				Texture = THEME:GetPathB("ScreenEvaluation","underlay/evaluation banner mask"),
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+147.5,SCREEN_CENTER_Y-50):zbuffer(true):blend(Blend.NoEffect):zwrite(true):ztest(false) end,
			},
			Def.Sprite {
				Name = "Banner",
				InitCommand=function(self)
					self:xy(SCREEN_CENTER_X+147.5,SCREEN_CENTER_Y-50):scaletoclipped(isFinal() and 170 or 174,isFinal() and 64 or 68):ztest(true):zbuffer(true):zwrite(false)
				end,
			},
			Def.Sprite {
				Texture = THEME:GetPathG("ScreenEvaluation","_BannerFrame"..(isFinal() and "Final" or "Normal")),
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+147.5,SCREEN_CENTER_Y-50):ztest(false) end,
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text="Title:",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+7.5,SCREEN_CENTER_Y-20+20*1):zoom(2/3):maxwidth(100):valign(0):halign(0):shadowlength(0):vertspacing(-3) end
			},
			Def.BitmapText {
				Name="Title",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+77.5,SCREEN_CENTER_Y-20+20*1):zoom(2/3):maxwidth(310):valign(0):halign(0):shadowlength(0):vertspacing(-3) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text="Subtitle:",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+7.5,SCREEN_CENTER_Y-20+20*2):zoom(2/3):maxwidth(100):valign(0):halign(0):shadowlength(0):vertspacing(-3) end
			},
			Def.BitmapText {
				Name="Subtitle",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+77.5,SCREEN_CENTER_Y-20+20*2):zoom(2/3):maxwidth(310):valign(0):halign(0):shadowlength(0):vertspacing(-3) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text="Artist:",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+7.5,SCREEN_CENTER_Y-20+20*3):zoom(2/3):maxwidth(100):valign(0):halign(0):shadowlength(0):vertspacing(-3) end
			},
			Def.BitmapText {
				Name="Artist",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+77.5,SCREEN_CENTER_Y-20+20*3):zoom(2/3):maxwidth(310):valign(0):halign(0):shadowlength(0):vertspacing(-3) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text="BPMs:",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+7.5,SCREEN_CENTER_Y-20+20*4):zoom(2/3):maxwidth(100):valign(0):halign(0):shadowlength(0):vertspacing(-3) end
			},
			Def.BitmapText {
				Name="BPMs",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+77.5,SCREEN_CENTER_Y-20+20*4):zoom(2/3):maxwidth(310):valign(0):halign(0):shadowlength(0):vertspacing(-3) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text="Pack:",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+7.5,SCREEN_CENTER_Y-20+20*5):zoom(2/3):maxwidth(100):valign(0):halign(0):shadowlength(0):vertspacing(-3) end
			},
			Def.BitmapText {
				Name="Pack",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+77.5,SCREEN_CENTER_Y-20+20*5):zoom(2/3):maxwidth(310):valign(0):halign(0):shadowlength(0):vertspacing(-3) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text="Difficulties:",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+7.5,SCREEN_CENTER_Y-20+20*6):zoom(2/3):maxwidth(100):valign(0):halign(0):shadowlength(0):vertspacing(-3) end
			},
			Def.BitmapText {
				Name="Difficulties",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X+77.5,SCREEN_CENTER_Y-20+20*6):zoom(2/3):maxwidth(310):valign(0):halign(0):shadowlength(0):vertspacing(-3) end
			},
			Def.BitmapText {
				Name="Slot1",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X-272,SCREEN_CENTER_Y-7-28*4):maxwidth(265):halign(0):shadowlength(0):vertspacing(-3):diffuse(color(".5,.5,.5,1")) end
			},
			Def.BitmapText {
				Name="Slot2",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X-272,SCREEN_CENTER_Y-7-28*3):maxwidth(265):halign(0):shadowlength(0):vertspacing(-3):diffuse(color(".5,.5,.5,1")) end
			},
			Def.BitmapText {
				Name="Slot3",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X-272,SCREEN_CENTER_Y-7-28*2):maxwidth(265):halign(0):shadowlength(0):vertspacing(-3):diffuse(color(".5,.5,.5,1")) end
			},
			Def.BitmapText {
				Name="Slot4",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X-272,SCREEN_CENTER_Y-7-28*1):maxwidth(265):halign(0):shadowlength(0):vertspacing(-3):diffuse(color(".5,.5,.5,1")) end
			},
			Def.BitmapText {
				Name="Slot5",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X-272,SCREEN_CENTER_Y-7):maxwidth(265):halign(0):shadowlength(0):vertspacing(-3) end,
				OnCommand=function(self) self:diffuseshift():effectcolor1(color("#FFFFFF")):effectcolor2(color("#808080")) end
			},
			Def.BitmapText {
				Name="Slot6",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X-272,SCREEN_CENTER_Y-7+28*1):maxwidth(265):halign(0):shadowlength(0):vertspacing(-3):diffuse(color(".5,.5,.5,1")) end
			},
			Def.BitmapText {
				Name="Slot7",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X-272,SCREEN_CENTER_Y-7+28*2):maxwidth(265):halign(0):shadowlength(0):vertspacing(-3):diffuse(color(".5,.5,.5,1")) end
			},
			Def.BitmapText {
				Name="Slot8",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X-272,SCREEN_CENTER_Y-7+28*3):maxwidth(265):halign(0):shadowlength(0):vertspacing(-3):diffuse(color(".5,.5,.5,1")) end
			},
			Def.BitmapText {
				Name="Slot9",
				File = "_v 26px bold white",
				InitCommand=function(self) self:xy(SCREEN_CENTER_X-272,SCREEN_CENTER_Y-7+28*4):maxwidth(265):halign(0):shadowlength(0):vertspacing(-3):diffuse(color(".5,.5,.5,1")) end
			}
		}
	},
	Def.Quad{
		Name="BG",
		InitCommand=function(self) self:FullScreen():diffuse(color("0,0,0")):diffusealpha(0) end,
		DarkenScreenMessageCommand=function(self) self:linear(0.25):diffusealpha(0.5) end,
		UndarkenScreenMessageCommand=function(self) self:linear(0.25):diffusealpha(0) end
	}
}