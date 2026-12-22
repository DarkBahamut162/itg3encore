local player = ...

return Def.BitmapText {
	File = "_r bold numbers",
	Name="TrueScore"..pname(player),
	InitCommand=function(self)
		if ThemePrefs.Get("ShowPercentage") then
			if getenv("SetScoreType"..pname(GAMESTATE:IsHumanPlayer(PLAYER_1) and PLAYER_1 or OtherPlayer[PLAYER_1])) == 2 then self:visible(false)
			else
				self:halign(-0.05):maxwidth(96):diffuseshift():effectcolor1(PlayerColor(player)):effectcolor2(PlayerColorSemi(player)):effectclock("timerglobal"):effectperiod(1.75)
			end
		end
		if isTopScreen("ScreenEvaluationWorkout") or isTopScreen("ScreenEvaluationCourseWorkout") then
			self:x(player == PLAYER_1 and SCREEN_CENTER_X-58*WideScreenDiff() or SCREEN_CENTER_X+58*WideScreenDiff()):y(SCREEN_CENTER_Y+92*WideScreenDiff()):zoom(2/3*WideScreenDiff()):addy((getenv("SetScoreFA"..pname(player)) or forceFA(player)) and -12*WideScreenDiff() or 0)
		elseif isTopScreen("ScreenEvaluationRave") then
			self:x(player == PLAYER_1 and SCREEN_CENTER_X-196*WideScreenDiff() or SCREEN_CENTER_X+196*WideScreenDiff()):y(SCREEN_CENTER_Y+160*WideScreenDiff()):zoom(WideScreenDiff())
		else
			self:x(player == PLAYER_1 and SCREEN_CENTER_X-199*WideScreenDiff() or SCREEN_CENTER_X+199*WideScreenDiff()):y(SCREEN_CENTER_Y+52*WideScreenDiff()):zoom(WideScreenDiff())
		end
		self:settext(FormatPercentScore(DP(player)))
	end,
	OnCommand=function(self)
		self:addx(player == PLAYER_1 and -EvalTweenDistance() or EvalTweenDistance()):sleep(3):decelerate(0.3):addx(player == PLAYER_1 and EvalTweenDistance() or -EvalTweenDistance())
	end,
	OffCommand=function(self) self:accelerate(0.3):addx(player == PLAYER_1 and -EvalTweenDistance() or EvalTweenDistance()) end
}