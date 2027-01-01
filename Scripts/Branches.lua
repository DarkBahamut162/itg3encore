function SelectMusicOrCourse()
	if IsNetSMOnline() then
		return "ScreenNetSelectMusic"..(isFinal() and "Final" or "")
	elseif isITGmaniaOnline() then
		return "ScreenSelectMusic"
	elseif GAMESTATE:IsCourseMode() then
		return "ScreenSelectCourse"..(isFinal() and "Final" or "")
	else
		return "ScreenSelectMusic"..(isFinal() and "Final" or "")
	end
end

function IsAprilFools()
	return MonthOfYear() + 1 == 4 and DayOfMonth() == 1
end

Branch.TitleScreen = function()
	if GAMESTATE:GetCoinMode() == 'CoinMode_Home' then return IsAprilFools() and "ScreenTitleMenuAlt" or "ScreenTitleMenu" end
	return IsAprilFools() and "ScreenTitleAlt" or "ScreenTitleJoin"
end

Branch.BeforeStartGame = function()
	if GAMESTATE:GetCoinMode() ~= 'CoinMode_Home' then
		if PREFSMAN:GetPreference("ShowCaution") then return "ScreenWarning" end
	end
	return "ScreenSelectProfile"
end

Branch.StartGame = function()
	if GAMESTATE:GetCoinMode() == 'CoinMode_Home' then
		if isVS() or getenv("isVS") then return "ScreenSelectNumPlayers" end
	else
		return "ScreenSelectPlayMode"
	end
	return "ScreenSelectStyle"
end

Branch.BeforeSelectStyle = function()
	if GAMESTATE:GetCoinMode() == 'CoinMode_Free' then
		return "ScreenSelectPlayMode"
	else
		return Branch.TitleScreen()
	end
end

Branch.AfterSelectStyle = function()
	if IsNetSMOnline() then return SMOnlineScreen() end
	if ThemePrefs.Get("EnableOnlineLobbies") and isITGmania() and NETWORK:IsUrlAllowed("ws://syncservice.groovestats.com:1337") then return "ScreenOnlineLobbies" end
	if getenv("Workout") then return "ScreenWorkoutMenu" end
	if GAMESTATE:IsCourseMode() then return "ScreenSelectCourse"..(isFinal() and "Final" or "") end
	if IsNetConnected() then return "ScreenNetSelectMusic" end
	return "ScreenSelectMusic"..(isFinal() and "Final" or "")
end

Branch.AfterWorkoutMenu = function()
	if isITGmaniaOnline() then return "ScreenSelectMusic" end
	if GAMESTATE:IsCourseMode() then return "ScreenSelectCourse"..(isFinal() and "Final" or "") end
	return "ScreenSelectMusic"..(isFinal() and "Final" or "")
end

Branch.PostProfileSave = function()
	if GAMESTATE:IsEventMode() then return SelectMusicOrCourse() else
		if not isEtterna() and not GAMESTATE:IsCourseMode() and ThemePrefs.Get("TrueRounds") then
			local songsPerPlay = PREFSMAN:GetPreference("SongsPerPlay")
			local totalStageNum = GetTotalStageCost(false)
			local TrueLeft = songsPerPlay-totalStageNum
			local NumStagesLeft = GAMESTATE:GetNumStagesLeft(GAMESTATE:GetMasterPlayerNumber())
			if NumStagesLeft < TrueLeft then
				for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
					for i=1, TrueLeft - NumStagesLeft do
						GAMESTATE:AddStageToPlayer(pn)
					end
				end
			end
		end
	end
	if STATSMAN:GetCurStageStats():AllFailed() or GAMESTATE:GetSmallestNumStagesLeftForAnyHumanPlayer() == 0 then return "ScreenNameEntryTraditional" end
	return SelectMusicOrCourse()
end

Branch.PlayerOptions = function()
	if isITGmaniaOnline() then MESSAGEMAN:Broadcast("SongSelected") end
	local restricted = { PlayMode_Oni = true }
	local optionsScreen = "ScreenPlayerOptions"
	if not isEtterna("0.70.2") and restricted[GAMESTATE:GetPlayMode()] then
		optionsScreen = "ScreenPlayerOptionsRestricted"
	end
	if SCREENMAN:GetTopScreen():GetGoToOptions() then
		return optionsScreen
	else
		return Branch.BeforeGameplay()
	end
end

Branch.SongOptions = function()
	if SCREENMAN:GetTopScreen():GetGoToOptions() then
		return "ScreenSongOptions"
	else
		return Branch.BeforeGameplay()
	end
end

Branch.BeforeGameplay = function()
	if isOutFox(20210815) then
		return "ScreenLoadGameplayElements"
	else
		return "ScreenStageInformation"
	end
end

Branch.AfterGameplay = function()
	if GAMESTATE:IsCourseMode() then
		if isNonstop() then
			return "ScreenEvaluationNonstop"
		else
			return "ScreenEvaluationOni"
		end
	elseif isVS() then
		return "ScreenEvaluationRave"
	else
		if IsNetSMOnline() then
			return "ScreenNetEvaluation"
		else
			return "ScreenEvaluationNormal"
		end
	end
end

Branch.AfterSaveSummary = function()
	if STATSMAN:GetBestGrade() <= 0 or getenv("ForcedPerfectEnding") then setenv("ForcedPerfectEnding",false) return "ScreenEndingPerfect"
	elseif STATSMAN:GetBestGrade() <= 3 or getenv("ForcedGoodEnding") then setenv("ForcedGoodEnding",false) return "ScreenEndingGood"
	elseif STATSMAN:GetBestGrade() <= 6 or getenv("ForcedOkayEnding") then setenv("ForcedOkayEnding",false) return "ScreenEndingOkay"
	else return "ScreenEndingNormal" end
end

Branch.AfterStageInformation = function()
	if getenv("Workout") then return "ScreenGameplayWorkout" end
	return "ScreenGameplay"
end

Branch.AfterGameplayWorkout = function()
	if isNonstop() or isEndless() then return "ScreenEvaluationCourseWorkout" end
	return "ScreenEvaluationWorkout"
end

Branch.AfterEvaluation = function()
	return "ScreenProfileSave"
end

Branch.AfterEvaluationWorkout = function()
	if isEndless() then return "ScreenWorkoutMenu" end
	if isITGmaniaOnline() then return "ScreenSelectMusic" end
	if GAMESTATE:IsCourseMode() then return "ScreenSelectCourse"..(isFinal() and "Final" or "") end
	return "ScreenSelectMusic"..(isFinal() and "Final" or "")
end

Branch.ScreenSelectMusicPrevScreen = function()
	if getenv("Workout") then return "ScreenWorkoutMenu" end
	if ThemePrefs.Get("ShowSummary") and GAMESTATE:IsEventMode() and #Master > 0 then return "ScreenSummary" end
	return Branch.TitleScreen()
end
