local player = ...
local taps = 0
local holds = 0

local StepsOrTrail = GAMESTATE:IsCourseMode() and GAMESTATE:GetCurrentTrail(player) or GAMESTATE:GetCurrentSteps(player)
if StepsOrTrail then
	local holdlifts = isOutFox(20210400) and GAMESTATE:GetPlayerState(player):GetPlayerOptions('ModsLevel_Song'):HoldLifts() or false
	if IsCourseSecret() or not IsCourseFixed() then
		taps = RadarCategory_Trail(StepsOrTrail,player,"RadarCategory_TapsAndHolds")
		holds = RadarCategory_Trail(StepsOrTrail,player,"RadarCategory_Holds") + RadarCategory_Trail(StepsOrTrail,player,"RadarCategory_Rolls")*(holdlifts and 2 or 1)
	else
		taps = StepsOrTrail:GetRadarValues(player):GetValue("RadarCategory_TapsAndHolds") or 0
		holds = (StepsOrTrail:GetRadarValues(player):GetValue('RadarCategory_Holds') + StepsOrTrail:GetRadarValues(player):GetValue('RadarCategory_Rolls'))*(holdlifts and 2 or 1)
	end
end

return Def.BitmapText {
	File = "_r bold numbers",
	Name="TrueScore"..pname(player),
	InitCommand=function(self)
		self:valign(0):maxwidth(96):maxheight(11)
		if getenv("SetScoreType"..pname(GAMESTATE:IsHumanPlayer(PLAYER_1) and PLAYER_1 or OtherPlayer[PLAYER_1])) == 2 then self:visible(false)
		else
			self:halign(-0.05):diffuseshift():effectcolor1(PlayerColor(nil)):effectcolor2(PlayerColorSemi(nil)):effectclock("timerglobal"):effectperiod(1.75)
		end
		if isTopScreen("ScreenEvaluationWorkout") or isTopScreen("ScreenEvaluationCourseWorkout") then
			self:x(player == PLAYER_1 and SCREEN_CENTER_X-58*WideScreenDiff() or SCREEN_CENTER_X+58*WideScreenDiff()):y(SCREEN_CENTER_Y+88*WideScreenDiff()):zoom(2/3*WideScreenDiff())
		elseif isTopScreen("ScreenEvaluationRave") then
			self:x(player == PLAYER_1 and SCREEN_CENTER_X-196*WideScreenDiff() or SCREEN_CENTER_X+196*WideScreenDiff()):y(SCREEN_CENTER_Y+170*WideScreenDiff()):zoom(WideScreenDiff())
		else
			self:x(player == PLAYER_1 and SCREEN_CENTER_X-199*WideScreenDiff() or SCREEN_CENTER_X+199*WideScreenDiff()):y(SCREEN_CENTER_Y+60*WideScreenDiff()):zoom(WideScreenDiff())
		end
		local stats = STATSMAN:GetCurStageStats():GetPlayerStageStats(player)
		local w1 = stats:GetTapNoteScores('TapNoteScore_W1')
		local w2 = stats:GetTapNoteScores('TapNoteScore_W2')
		local w3 = stats:GetTapNoteScores('TapNoteScore_W3')
		local w4 = stats:GetTapNoteScores('TapNoteScore_W4')
		local w5 = stats:GetTapNoteScores('TapNoteScore_W5')
		local ms = stats:GetTapNoteScores('TapNoteScore_Miss')
		local hd = stats:GetHoldNoteScores('HoldNoteScore_Held')
		local lg = stats:GetHoldNoteScores('HoldNoteScore_LetGo')
		local mh = stats:GetHoldNoteScores('HoldNoteScore_MissedHold')
		local hm = stats:GetTapNoteScores('TapNoteScore_HitMine')
		local W0Count = getenv("W0"..pname(player))
		local W1Count = getenv("W1"..pname(player))
		local cur = (W0Count*3.5)+(W1Count*3)+(w2*2)+w3+hd-hm
		local all = taps*3.5+holds
		self:settext(FormatPercentScore(math.floor(cur/all*10000)/10000))
	end,
	OnCommand=function(self)
		self:addx(player == PLAYER_1 and -EvalTweenDistance() or EvalTweenDistance()):sleep(3):decelerate(0.3):addx(player == PLAYER_1 and EvalTweenDistance() or -EvalTweenDistance())
	end,
	OffCommand=function(self) self:accelerate(0.3):addx(player == PLAYER_1 and -EvalTweenDistance() or EvalTweenDistance()) end
}