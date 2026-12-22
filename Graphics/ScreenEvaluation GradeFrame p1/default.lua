local offsetInfo = getenv("OffsetTableP1")
local offsetInfoAll = getenv("OffsetTableAllP1")
local columnInfo = getenv("perColJudgeData")
local showOffset = ThemePrefs.Get("ShowOffset")
local showColumnGrades = ThemePrefs.Get("ShowColumnGrades")
local showAll = false
local early = {
	["TapNoteScore_W0"] = 0,
	["TapNoteScore_W1"] = 0,
	["TapNoteScore_W2"] = 0,
	["TapNoteScore_W3"] = 0,
	["TapNoteScore_W4"] = 0,
	["TapNoteScore_W5"] = 0
}
local late = {
	["TapNoteScore_W0"] = 0,
	["TapNoteScore_W1"] = 0,
	["TapNoteScore_W2"] = 0,
	["TapNoteScore_W3"] = 0,
	["TapNoteScore_W4"] = 0,
	["TapNoteScore_W5"] = 0
}
local earlyP1 = {
	["TapNoteScore_W0"] = 0,
	["TapNoteScore_W1"] = 0,
	["TapNoteScore_W2"] = 0,
	["TapNoteScore_W3"] = 0,
	["TapNoteScore_W4"] = 0,
	["TapNoteScore_W5"] = 0
}
local lateP1 = {
	["TapNoteScore_W0"] = 0,
	["TapNoteScore_W1"] = 0,
	["TapNoteScore_W2"] = 0,
	["TapNoteScore_W3"] = 0,
	["TapNoteScore_W4"] = 0,
	["TapNoteScore_W5"] = 0
}
local column = {}
local perfect = 0
local perfectP1 = 0

local counter = 0
local average = 0
local median = 0
local offset = {}
local errors = {}

local StepsOrTrail = GAMESTATE:IsCourseMode() and GAMESTATE:GetCurrentTrail(PLAYER_1) or GAMESTATE:GetCurrentSteps(PLAYER_1)
local max = StepsOrTrail:GetRadarValues(PLAYER_1):GetValue("RadarCategory_TapsAndHolds") or 0
local maxP1 = 0
local misses = 0
local missesP1 = 0

if not VersionDateCheck(20150500) then
	local SongOrCourse = GAMESTATE:IsCourseMode() and GAMESTATE:GetCurrentCourse() or GAMESTATE:GetCurrentSong()
	maxP1 = RadarCategory_Notes(SongOrCourse,StepsOrTrail)
else
	maxP1 = StepsOrTrail:GetRadarValues(PLAYER_1):GetValue("RadarCategory_Notes")
end

local peak = -1
local peak_counter = 0
local maxRange = -1
local NumColumns = GAMESTATE:GetCurrentStyle():ColumnsPerPlayer()
local maxJudg = 0

local totalCounter = 0

if offsetInfo and showOffset then
	for t in ivalues(offsetInfo) do
		if t[2] and t[2] ~= "Miss" then
			t[2] = tonumber(t[2])
			if t[2] < 0 then
				early[t[3]] = early[t[3]] + 1
			elseif t[2] > 0 then
				late[t[3]] = late[t[3]] + 1
			else
				perfect = perfect + 1
			end
			average = average + t[2]
			counter = counter + 1
			table.insert(offset,t[2])
			t[2] = math.round(t[2],3)
			if math.abs(t[2]) > maxRange then maxRange = math.abs(t[2]) end
			errors[t[2]] = (errors[t[2]] or 0) + 1
		elseif t[2] and t[2] == "Miss" then
			misses = misses + 1
		end
	end

	for t in ivalues(offsetInfoAll or {}) do
		if t[2] and t[2] ~= "Miss" then
			t[2] = tonumber(t[2])
			if t[2] < 0 then
				earlyP1[t[3]] = earlyP1[t[3]] + 1
			elseif t[2] > 0 then
				lateP1[t[3]] = lateP1[t[3]] + 1
			else
				perfectP1 = perfectP1 + 1
			end
			totalCounter = totalCounter + 1
		elseif t[2] and t[2] == "Miss" then
			missesP1 = missesP1 + 1
		end
	end

	for i = -maxRange,maxRange*2+0.001,0.001 do
		i = math.round(i,3)
		if errors[i] and errors[i] > peak_counter then
			peak = i
			peak_counter = errors[i]
		end
	end

    table.sort(offset)
	if #offset > 0 then
		if #offset % 2 == 1 then
			median = offset[math.ceil(#offset/2)]
		else
			median = (offset[#offset/2] + offset[#offset/2+1])/2
		end
	end

	average = math.round(average/counter,3)
end

if columnInfo then
	for col=1,NumColumns do
		column[col] = {
			["TapNoteScore_W0"] = 0,
			["TapNoteScore_W1"] = 0,
			["TapNoteScore_W2"] = 0,
			["TapNoteScore_W3"] = 0,
			["TapNoteScore_W4"] = 0,
			["TapNoteScore_W5"] = 0,
			["TapNoteScore_Miss"] = 0
		}
		for tns,t in pairs(columnInfo[PLAYER_1][col]) do
			tns = "TapNoteScore_"..tns
			if column[col][tns] then column[col][tns] = t end
			maxJudg = math.max(maxJudg,t)
		end
	end
end

showOffset = showOffset and offsetInfo and #offsetInfo > 0 and (counter+misses) > 0 and getenv("EvalComboP1")
local faplus = getenv("SetScoreFA"..pname(PLAYER_1)) or forceFA(PLAYER_1)
local c

local width = {
	["TapNoteScore_W0"] = 300,
	["TapNoteScore_W1"] = 290,
	["TapNoteScore_W2"] = 280,
	["TapNoteScore_W3"] = 270,
	["TapNoteScore_W4"] = 260,
	["TapNoteScore_W5"] = 250,
	["TapNoteScore_Miss"] = 240
}
local ctrlHeld = false
local keyboardEnabled = ThemePrefs.Get("KeyboardEnabled")
local switched = false

local function GetJudgmentsOfTNS(tns)
	local output = ""
	for col=1,NumColumns do
		local current = column[col][tns] and column[col][tns] or "0"
		for len=string.len(current),string.len(maxJudg)-1 do current = " "..current end
		output = addToOutput(output,current,"x")
	end
	return output
end

local function GetGradeTextPercent(percent)
	local grades = {
		{1.00," ★★ "},
		{0.99," ★☆ "},
		{0.98," ☆☆ "},
		{0.96,"  ☆ "},
		{0.94," S+ "},
		{0.92,"  S "},
		{0.89," S- "},
		{0.86," A+ "},
		{0.83,"  A "},
		{0.80," A- "},
		{0.76," B+ "},
		{0.72,"  B "},
		{0.68," B- "},
		{0.64," C+ "},
		{0.60,"  C "},
		{0.55," C- "},
		{0.50," D+ "},
		{0.45,"  D "},
	}

	if percent and percent >= grades[1][1] then return grades[1][2] end

	for g=1,#grades-1 do
		if percent < grades[g][1] and percent >= grades[g+1][1] then return grades[g+1][2] end
	end

	return " F "
end

local iidx = IsGame("beat") or IsGame("be-mu")
local popn = IsGame("popn") or IsGame("po-mu")
local Single = iidx and "IIDX Grade: "..IIDXGrade(IIDX(PLAYER_1)) or popn and "POPN Grade: "..POPNGrade(POPN(PLAYER_1)) or ""
local Column = ""
for col = 1,NumColumns do
	local current = 0
	local total = 0
	
	if iidx then
		for i,tns in ipairs({"TapNoteScore_W0","TapNoteScore_W1","TapNoteScore_W2","TapNoteScore_W3","TapNoteScore_W4","TapNoteScore_W5","TapNoteScore_Miss"}) do
			if math.max(0,4-i) > 0 then
				current = (current or 0) + column[col][tns]*math.max(0,4-i)
			end
			total = (total or 0) + column[col][tns]*(faplus and 3 or 2)
		end
	elseif popn then
		for tns,points in pairs({
			["TapNoteScore_W0"] = 1.3,
			["TapNoteScore_W1"] = 1,
			["TapNoteScore_W2"] = 0.7,
			["TapNoteScore_W3"] = 0.4,
			["TapNoteScore_W4"] = 0,
			["TapNoteScore_W5"] = 0,
			["TapNoteScore_Miss"] = 0
		}) do
			current = (current + 0) + column[col][tns]*points
			total = (total + 0) + column[col][tns]*(faplus and 1.3 or 1)
		end
	else
		for tns,points in pairs({
			["TapNoteScore_W0"] = (faplus and 3.5 or 0),
			["TapNoteScore_W1"] = (faplus and 3 or 5),
			["TapNoteScore_W2"] = (faplus and 2 or 4),
			["TapNoteScore_W3"] = (faplus and 1 or 2),
			["TapNoteScore_W4"] = (faplus and 0 or 0),
			["TapNoteScore_W5"] = (faplus and 0 or -6),
			["TapNoteScore_Miss"] = (faplus and 0 or -12)
		}) do
			current = (current + 0) + column[col][tns]*points
			total = (total + 0) + column[col][tns]*(faplus and 3.5 or 5)
		end
	end

	if iidx then
		Column = addToOutput(Column,total==0 and " / " or IIDXGrade(current/total)," ")
	elseif popn then
		Column = addToOutput(Column,total==0 and " / " or POPNGrade(current/total)," ")
	else
		Column = addToOutput(Column,total==0 and "  / " or GetGradeTextPercent(current/total)," ")
	end
end

local label = (IsGame("beat") or IsGame("be-mu")) and IIDXJudgments() or (IsGame("popn") or IsGame("po-mu")) and POPNJudgments() or ITGJudgments(GAMESTATE:IsCourseMode() and false or GAMESTATE:GetCurrentSteps(PLAYER_1):GetDifficulty() == 'Difficulty_Beginner')
local InputHandler = function(event)
	if keyboardEnabled then
		if event.type == "InputEventType_FirstPress" then
			if string.find(event.DeviceInput.button,"left ctrl") and not ctrlHeld then ctrlHeld = true end
		elseif event.type == "InputEventType_Release" then
			if string.find(event.DeviceInput.button,"left ctrl") and ctrlHeld then ctrlHeld = false end
		end
	else
		if event.type == "InputEventType_FirstPress" then
			if event.GameButton == "Select" and not ctrlHeld then ctrlHeld = true end
		elseif event.type == "InputEventType_Release" then
			if event.GameButton == "Select" and ctrlHeld then ctrlHeld = false end
		end
	end
	if event.PlayerNumber ~= PLAYER_1 and not ctrlHeld then return false end
	if ctrlHeld and event.type == "InputEventType_FirstPress" then
		if event.GameButton == "MenuLeft" or event.GameButton == "MenuRight" then
			if not switched then
				if showOffset and showColumnGrades then c.Error:GetChild("IIDX"):settext(Column) end
				if faplus then c.JudgeFrames:GetChild("W0"):GetChild("W0JudgmentP1"):settext("") end
				c.JudgeFrames:GetChild("W1"):GetChild("W1JudgmentP1"):settext("")
				c.JudgeFrames:GetChild("W2"):GetChild("W2JudgmentP1"):settext("")
				c.JudgeFrames:GetChild("W3"):GetChild("W3JudgmentP1"):settext("")
				c.JudgeFrames:GetChild("W4"):GetChild("W4JudgmentP1"):settext("")
				c.JudgeFrames:GetChild("W5"):GetChild("W5JudgmentP1"):settext("")
				c.JudgeFrames:GetChild("Miss"):GetChild("MissJudgmentP1"):settext("")
				if faplus then c.JudgeFrames:GetChild("W0"):GetChild("W0ColumnP1"):diffusealpha(1) end
				c.JudgeFrames:GetChild("W1"):GetChild("W1ColumnP1"):diffusealpha(1)
				c.JudgeFrames:GetChild("W2"):GetChild("W2ColumnP1"):diffusealpha(1)
				c.JudgeFrames:GetChild("W3"):GetChild("W3ColumnP1"):diffusealpha(1)
				c.JudgeFrames:GetChild("W4"):GetChild("W4ColumnP1"):diffusealpha(1)
				c.JudgeFrames:GetChild("W5"):GetChild("W5ColumnP1"):diffusealpha(1)
				c.JudgeFrames:GetChild("Miss"):GetChild("MissColumnP1"):diffusealpha(1)
				local screen = SCREENMAN:GetTopScreen()
				if screen then
					if faplus then
						c.JudgeFrames:GetChild("W0"):GetChild("W0NumberP1"):diffusealpha(0)
						c.JudgeFrames:GetChild("W1"):GetChild("W1NumberP1"):diffusealpha(0)
					else
						screen:GetChild("W1NumberP1"):diffusealpha(0)
					end
					screen:GetChild("W2NumberP1"):diffusealpha(0)
					screen:GetChild("W3NumberP1"):diffusealpha(0)
					screen:GetChild("W4NumberP1"):diffusealpha(0)
					screen:GetChild("W5NumberP1"):diffusealpha(0)
					screen:GetChild("MissNumberP1"):diffusealpha(0)
				end
				switched = true
			elseif switched then
				if showOffset and showColumnGrades then c.Error:GetChild("IIDX"):settext(Single) end
				if faplus then c.JudgeFrames:GetChild("W0"):GetChild("W0JudgmentP1"):settext(string.upper(label["TapNoteScore_W0"])) end
				c.JudgeFrames:GetChild("W1"):GetChild("W1JudgmentP1"):settext(string.upper(label["TapNoteScore_W1"]))
				c.JudgeFrames:GetChild("W2"):GetChild("W2JudgmentP1"):settext(string.upper(label["TapNoteScore_W2"]))
				c.JudgeFrames:GetChild("W3"):GetChild("W3JudgmentP1"):settext(string.upper(label["TapNoteScore_W3"]))
				c.JudgeFrames:GetChild("W4"):GetChild("W4JudgmentP1"):settext(string.upper(label["TapNoteScore_W4"]))
				c.JudgeFrames:GetChild("W5"):GetChild("W5JudgmentP1"):settext(isOpenDDR() and string.upper(label["TapNoteScore_Miss"]) or string.upper(label["TapNoteScore_W5"]))
				c.JudgeFrames:GetChild("Miss"):GetChild("MissJudgmentP1"):settext(string.upper(label["TapNoteScore_Miss"]))
				if faplus then c.JudgeFrames:GetChild("W0"):GetChild("W0ColumnP1"):diffusealpha(0) end
				c.JudgeFrames:GetChild("W1"):GetChild("W1ColumnP1"):diffusealpha(0)
				c.JudgeFrames:GetChild("W2"):GetChild("W2ColumnP1"):diffusealpha(0)
				c.JudgeFrames:GetChild("W3"):GetChild("W3ColumnP1"):diffusealpha(0)
				c.JudgeFrames:GetChild("W4"):GetChild("W4ColumnP1"):diffusealpha(0)
				c.JudgeFrames:GetChild("W5"):GetChild("W5ColumnP1"):diffusealpha(0)
				c.JudgeFrames:GetChild("Miss"):GetChild("MissColumnP1"):diffusealpha(0)
				local screen = SCREENMAN:GetTopScreen()
				if screen then
					if faplus then
						c.JudgeFrames:GetChild("W0"):GetChild("W0NumberP1"):diffusealpha(1)
						c.JudgeFrames:GetChild("W1"):GetChild("W1NumberP1"):diffusealpha(1)
					else
						screen:GetChild("W1NumberP1"):diffusealpha(1)
					end
					screen:GetChild("W2NumberP1"):diffusealpha(1)
					screen:GetChild("W3NumberP1"):diffusealpha(1)
					screen:GetChild("W4NumberP1"):diffusealpha(1)
					screen:GetChild("W5NumberP1"):diffusealpha(1)
					screen:GetChild("MissNumberP1"):diffusealpha(1)
				end
				switched = false
			end
			if showOffset then
				showAll = not showAll
				if faplus then c.OffsetFrames:GetChild("W0"):RunCommandsOnChildren(function(self) self:playcommand("On") end) end
				c.OffsetFrames:GetChild("W1"):RunCommandsOnChildren(function(self) self:playcommand("On") end)
				c.OffsetFrames:GetChild("W2"):RunCommandsOnChildren(function(self) self:playcommand("On") end)
				c.OffsetFrames:GetChild("W3"):RunCommandsOnChildren(function(self) self:playcommand("On") end)
				c.OffsetFrames:GetChild("W4"):RunCommandsOnChildren(function(self) self:playcommand("On") end)
				c.OffsetFrames:GetChild("W5"):RunCommandsOnChildren(function(self) self:playcommand("On") end)
				if ThemePrefs.Get("ShowOffsetGraphics") then c.OffsetGraphics:RunCommandsRecursively( function(self) self:playcommand("On") end ) end
			end
		end
	end
end

return Def.ActorFrame{
	InitCommand=function(self)
		c = self:GetChildren()
		if ThemePrefs.Get("Recolor") then
			if faplus then
				c.JudgeFrames:GetChild("W0"):GetChild("W0JudgmentP1"):diffuse(TapNoteScoreToColor("TapNoteScore_W1"))
				c.JudgeFrames:GetChild("W1"):GetChild("W1JudgmentP1"):diffuse(TapNoteScoreToColor("TapNoteScore_W0"))
			else
				c.JudgeFrames:GetChild("W1"):GetChild("W1JudgmentP1"):diffuse(TapNoteScoreToColor("TapNoteScore_W1"))
			end
			c.JudgeFrames:GetChild("W2"):GetChild("W2JudgmentP1"):diffuse(TapNoteScoreToColor("TapNoteScore_W2"))
			c.JudgeFrames:GetChild("W3"):GetChild("W3JudgmentP1"):diffuse(TapNoteScoreToColor("TapNoteScore_W3"))
			c.JudgeFrames:GetChild("W4"):GetChild("W4JudgmentP1"):diffuse(TapNoteScoreToColor("TapNoteScore_W4"))
			c.JudgeFrames:GetChild("W5"):GetChild("W5JudgmentP1"):diffuse(TapNoteScoreToColor("TapNoteScore_W5"))
			c.JudgeFrames:GetChild("Miss"):GetChild("MissJudgmentP1"):diffuse(TapNoteScoreToColor("TapNoteScore_Miss"))
		end
	end,
	Def.ActorFrame{
		Name="Error",
		InitCommand=function(self) self:y(-212*WideScreenDiff()) end,
		OnCommand=function() SCREENMAN:GetTopScreen():AddInputCallback(InputHandler) end,
		OffCommand=function() SCREENMAN:GetTopScreen():RemoveInputCallback(InputHandler) end,
		BeginCommand=function(self)
			local screen = SCREENMAN:GetTopScreen()
			if screen then
				c.JudgeFrames:GetChild("W1"):GetChild("W1ColumnP1"):settext(GetJudgmentsOfTNS("TapNoteScore_W1")):maxwidth(width["TapNoteScore_W1"])
				c.JudgeFrames:GetChild("W2"):GetChild("W2ColumnP1"):settext(GetJudgmentsOfTNS("TapNoteScore_W2")):maxwidth(width["TapNoteScore_W2"])
				c.JudgeFrames:GetChild("W3"):GetChild("W3ColumnP1"):settext(GetJudgmentsOfTNS("TapNoteScore_W3")):maxwidth(width["TapNoteScore_W3"])
				c.JudgeFrames:GetChild("W4"):GetChild("W4ColumnP1"):settext(GetJudgmentsOfTNS("TapNoteScore_W4")):maxwidth(width["TapNoteScore_W4"])
				c.JudgeFrames:GetChild("W5"):GetChild("W5ColumnP1"):settext(GetJudgmentsOfTNS("TapNoteScore_W5")):maxwidth(width["TapNoteScore_W5"])
				c.JudgeFrames:GetChild("Miss"):GetChild("MissColumnP1"):settext(GetJudgmentsOfTNS("TapNoteScore_Miss")):maxwidth(width["TapNoteScore_Miss"])
				if faplus then
					c.JudgeFrames:GetChild("W0"):GetChild("W0ColumnP1"):settext(GetJudgmentsOfTNS("TapNoteScore_W0")):maxwidth(width["TapNoteScore_W0"])
					c.Error:addy(4+1.5*WideScreenDiff())
					c.JudgeFrames:GetChild("W0"):addy(25.5*WideScreenDiff())

					screen:GetChild("W1NumberP1"):addy(21.25*WideScreenDiff())
					c.JudgeFrames:GetChild("W1"):addy(21.25*WideScreenDiff())

					screen:GetChild("W2NumberP1"):addy(17*WideScreenDiff())
					c.JudgeFrames:GetChild("W2"):addy(17*WideScreenDiff())

					screen:GetChild("W3NumberP1"):addy(12.75*WideScreenDiff())
					c.JudgeFrames:GetChild("W3"):addy(12.75*WideScreenDiff())

					screen:GetChild("W4NumberP1"):addy(8.5*WideScreenDiff())
					c.JudgeFrames:GetChild("W4"):addy(8.5*WideScreenDiff())

					screen:GetChild("W5NumberP1"):addy(4.25*WideScreenDiff())
					c.JudgeFrames:GetChild("W5"):addy(4.25*WideScreenDiff())

					screen:GetChild("MissNumberP1"):addy(0)
					c.JudgeFrames:GetChild("Miss"):addy(0)

					if showOffset then
						c.OffsetFrames:GetChild("W0"):addy(25.5*WideScreenDiff())
						c.OffsetFrames:GetChild("W1"):addy(21.25*WideScreenDiff())
						c.OffsetFrames:GetChild("W2"):addy(17*WideScreenDiff())
						c.OffsetFrames:GetChild("W3"):addy(12.75*WideScreenDiff())
						c.OffsetFrames:GetChild("W4"):addy(8.5*WideScreenDiff())
						c.OffsetFrames:GetChild("W5"):addy(4.25*WideScreenDiff())
					end
				end
			end
		end,
		Def.BitmapText{
			Name="IIDX",
			Condition=showOffset and showColumnGrades,
			Font= "_z bold 19px",
			InitCommand=function(self) self:x(-75*(WideScreenDiff_(1.4) < 1 and 2/3 or 5/6)*WideScreenDiff()*WideScreenDiff()):maxwidth((WideScreenDiff_(1.4) < 1 and 256 or 300)*WideScreenSemiDiff()*WideScreenSemiDiff()):y(-10*WideScreenDiff()) end,
			OnCommand=function(self,params) self:settext(Single):zoomx(0.6*WideScreenDiff()):zoomy(0.4*WideScreenDiff()):diffusealpha(0):sleep(3.60):linear(0.7):diffusealpha(1) end,
			OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
		},
		Def.BitmapText {
			File="_v 26px bold shadow",
			Condition=showOffset and counter > 0,
			Text="average "..average.." | median "..math.round(median,3).." | peak "..peak,
			InitCommand=function(self) self:x(-78*(WideScreenDiff_(1.4) < 1 and 2/3 or 5/6)*WideScreenDiff()*WideScreenDiff()):maxwidth((WideScreenDiff_(1.4) < 1 and 256 or 300)*WideScreenSemiDiff()):y(faplus and -3*WideScreenDiff() or 2*WideScreenDiff()) end,
			OnCommand=function(self) self:zoomx(0.6*WideScreenDiff()):zoomy(0.4*WideScreenDiff()):diffusealpha(0):sleep(3.60):linear(0.7):diffusealpha(1) end,
			OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
		}
	},
	Def.ActorFrame{
		InitCommand=function(self) if WideScreenDiff_(1.4) < 1 and showOffset then self:zoomx(5/6) end end,
		OnCommand=function()
			if getenv("EvalComboP1") and ThemePrefs.Get("ShowPlayerSteps") and not StepsUpdate[PLAYER_1] then
				local currentStage = GAMESTATE:GetCurrentStageIndex()+SummaryAdjust
				if not StepsUpdate[PLAYER_1] then
					local song = GAMESTATE:GetCurrentSong()
					local steps = GAMESTATE:GetCurrentSteps(PLAYER_1)
					if not VersionDateCheck(20150500) then
						Master[currentStage]["Steps"] = RadarCategory_Notes(song,steps)
					else
						Master[currentStage]["Steps"] = steps:GetRadarValues(player):GetValue("RadarCategory_Notes")
					end
				end
				setenv("StepsPlayed"..pname(PLAYER_1),getenv("StepsPlayed"..pname(PLAYER_1))+totalCounter)
				if ThemePrefs.Get("ShowSummary") then P1[0]["StepsPlayed"]=getenv("StepsPlayedP1")+StepsPlayerP1Adjust end
				P1[currentStage]["Steps"] = totalCounter
				StepsUpdate[PLAYER_1] = true
			end
		end,
		OffCommand=function() StepsUpdate[PLAYER_1] = false end,
		Name="JudgeFrames",
		Def.ActorFrame{
			Name="W0",
			Condition=faplus,
			InitCommand=function(self) self:y(-220*WideScreenDiff()) end,
			Def.Sprite {
				Texture="_0 "..(isFinal() and "Final" or "Normal"),
				InitCommand=function(self) self:x(-155*WideScreenDiff()):horizalign(left) if ThemePrefs.Get("Recolor") then self:diffuse(TapNoteScoreToColor("TapNoteScore_W1")) end end,
				OnCommand=function(self) self:zoom(WideScreenDiff()):addx(-100):diffusealpha(0):sleep(2.9):bounceend(0.4):addx(100):diffusealpha(1) end,
				OffCommand=function(self) self:sleep(0.05):bouncebegin(0.4):addx(-100):diffusealpha(0) end
			},
			Def.BitmapText {
				Name="W0Judgment"..PlayerNumberToString(PLAYER_1),
				File="_v 26px bold shadow",
				Text=string.upper(label["TapNoteScore_W0"]),
				InitCommand=function(self) self:x(-150*WideScreenDiff()):horizalign(left) end,
				OnCommand=function(self) self:zoomx(0.8*WideScreenDiff()):zoomy(0.6*WideScreenDiff()):diffusebottomedge(color("#BBB9FB")):cropright(1.3):faderight(0.1):sleep(3.60):linear(0.7):cropright(-0.3) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.BitmapText {
				Name="W0Column"..PlayerNumberToString(PLAYER_1),
				File=THEME:GetPathF("ScreenEvaluation","JudgmentLineNumber"),
				InitCommand=function(self) self:x(-60*WideScreenDiff()):diffuse(PlayerColor(PLAYER_1)):diffusealpha(0):zoom(0.6*WideScreenDiff()) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.RollingNumbers{
				Font=THEME:GetPathF("ScreenEvaluation","JudgmentLineNumber"),
				InitCommand=function(self)
					self:player(PLAYER_1):name("W0Number" .. PlayerNumberToString(PLAYER_1))
					ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
					self:Load("RollingNumbersJudgment"):targetnumber(getenv("W0"..pname(PLAYER_1)) or 0):x(0):y(0)
				end
			}
		},
		Def.ActorFrame{
			Name="W1",
			InitCommand=function(self) self:y(-195*WideScreenDiff()) end,
			Def.Sprite {
				Texture="_A "..(isFinal() and "Final" or "Normal"),
				InitCommand=function(self) self:x(-155*WideScreenDiff()):horizalign(left) if ThemePrefs.Get("Recolor") then self:diffuse(TapNoteScoreToColor(faplus and "TapNoteScore_W0" or "TapNoteScore_W1")) end end,
				OnCommand=function(self) self:zoom(WideScreenDiff()):addx(-100):diffusealpha(0):sleep(3):bounceend(0.4):addx(100):diffusealpha(1) end,
				OffCommand=function(self) self:sleep(0.05):bouncebegin(0.4):addx(-100):diffusealpha(0) end
			},
			Def.BitmapText {
				Name="W1Judgment"..PlayerNumberToString(PLAYER_1),
				File="_v 26px bold shadow",
				Text=string.upper(label["TapNoteScore_W1"]),
				InitCommand=function(self) self:x(-150*WideScreenDiff()):horizalign(left) end,
				OnCommand=function(self) self:zoomx(0.8*WideScreenDiff()):zoomy(0.6*WideScreenDiff()):diffusebottomedge(color("#BBB9FB")):cropright(1.3):faderight(0.1):sleep(3.60):linear(0.7):cropright(-0.3) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.BitmapText {
				Name="W1Column"..PlayerNumberToString(PLAYER_1),
				File=THEME:GetPathF("ScreenEvaluation","JudgmentLineNumber"),
				InitCommand=function(self) self:x(-63*WideScreenDiff()):diffuse(PlayerColor(PLAYER_1)):diffusealpha(0):zoom(0.6*WideScreenDiff()) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.RollingNumbers{
				Condition=faplus,
				Font=THEME:GetPathF("ScreenEvaluation","JudgmentLineNumber"),
				InitCommand=function(self)
					self:player(PLAYER_1):name("W1Number" .. PlayerNumberToString(PLAYER_1))
					ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
					self:Load("RollingNumbersJudgment"):targetnumber(STATSMAN:GetCurStageStats():GetPlayerStageStats(PLAYER_1):GetTapNoteScores('TapNoteScore_W1')-(getenv("W0"..pname(PLAYER_1)) or 0)):x(-6*WideScreenDiff()):y(0):queuecommand("Reset")
				end,
				ResetCommand=function(self) self:diffusealpha(1) end
			}
		},
		Def.ActorFrame{
			Name="W2",
			InitCommand=function(self) self:y(-170*WideScreenDiff()) end,
			Def.Sprite {
				Texture="_B "..(isFinal() and "Final" or "Normal"),
				InitCommand=function(self) self:x(-155*WideScreenDiff()):horizalign(left) if ThemePrefs.Get("Recolor") then self:diffuse(TapNoteScoreToColor("TapNoteScore_W2")) end end,
				OnCommand=function(self) self:zoom(WideScreenDiff()):addx(-100):diffusealpha(0):sleep(3.10):bounceend(0.4):addx(100):diffusealpha(1) end,
				OffCommand=function(self) self:sleep(0.1):bouncebegin(0.4):addx(-100):diffusealpha(0) end
			},
			Def.BitmapText {
				Name="W2Column"..PlayerNumberToString(PLAYER_1),
				File=THEME:GetPathF("ScreenEvaluation","JudgmentLineNumber"),
				InitCommand=function(self) self:x(-66*WideScreenDiff()):diffuse(PlayerColor(PLAYER_1)):diffusealpha(0):zoom(0.6*WideScreenDiff()) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.BitmapText {
				Name="W2Judgment"..PlayerNumberToString(PLAYER_1),
				File="_v 26px bold shadow",
				Text=string.upper(label["TapNoteScore_W2"]),
				InitCommand=function(self) self:x(-150*WideScreenDiff()):horizalign(left) end,
				OnCommand=function(self) self:zoomx(0.75*WideScreenDiff()):zoomy(0.6*WideScreenDiff()):diffusebottomedge(color("#BBB9FB")):cropright(1.3):faderight(0.1):sleep(3.60):linear(0.7):cropright(-0.3) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			}
		},
		Def.ActorFrame{
			Name="W3",
			InitCommand=function(self) self:y(-145*WideScreenDiff()) end,
			Def.Sprite {
				Texture="_C "..(isFinal() and "Final" or "Normal"),
				InitCommand=function(self) self:x(-155*WideScreenDiff()):horizalign(left) if ThemePrefs.Get("Recolor") then self:diffuse(TapNoteScoreToColor("TapNoteScore_W3")) end end,
				OnCommand=function(self) self:zoom(WideScreenDiff()):addx(-100):diffusealpha(0):sleep(3.20):bounceend(0.4):addx(100):diffusealpha(1) end,
				OffCommand=function(self) self:sleep(0.15):bouncebegin(0.4):addx(-100):diffusealpha(0) end
			},
			Def.BitmapText {
				Name="W3Column"..PlayerNumberToString(PLAYER_1),
				File=THEME:GetPathF("ScreenEvaluation","JudgmentLineNumber"),
				InitCommand=function(self) self:x(-69*WideScreenDiff()):diffuse(PlayerColor(PLAYER_1)):diffusealpha(0):zoom(0.6*WideScreenDiff()) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.BitmapText {
				Name="W3Judgment"..PlayerNumberToString(PLAYER_1),
				File="_v 26px bold shadow",
				Text=string.upper(label["TapNoteScore_W3"]),
				InitCommand=function(self) self:x(-150*WideScreenDiff()):horizalign(left) end,
				OnCommand=function(self) self:zoomx(0.8*WideScreenDiff()):zoomy(0.6*WideScreenDiff()):diffusebottomedge(color("#BBB9FB")):cropright(1.3):faderight(0.1):sleep(3.60):linear(0.7):cropright(-0.3) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			}
		},
		Def.ActorFrame{
			Name="W4",
			InitCommand=function(self) self:y(-120*WideScreenDiff()) end,
			Def.Sprite {
				Texture="_D "..(isFinal() and "Final" or "Normal"),
				InitCommand=function(self) self:x(-155*WideScreenDiff()):horizalign(left) if ThemePrefs.Get("Recolor") then self:diffuse(TapNoteScoreToColor("TapNoteScore_W4")) end end,
				OnCommand=function(self) self:zoom(WideScreenDiff()):addx(-100):diffusealpha(0):sleep(3.30):bounceend(0.4):addx(100):diffusealpha(1) end,
				OffCommand=function(self) self:sleep(0.2):bouncebegin(0.4):addx(-100):diffusealpha(0) end
			},
			Def.BitmapText {
				Name="W4Column"..PlayerNumberToString(PLAYER_1),
				File=THEME:GetPathF("ScreenEvaluation","JudgmentLineNumber"),
				InitCommand=function(self) self:x(-72*WideScreenDiff()):diffuse(PlayerColor(PLAYER_1)):diffusealpha(0):zoom(0.6*WideScreenDiff()) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.BitmapText {
				Name="W4Judgment"..PlayerNumberToString(PLAYER_1),
				File="_v 26px bold shadow",
				Text=string.upper(label["TapNoteScore_W4"]),
				InitCommand=function(self) self:x(-150*WideScreenDiff()):horizalign(left):maxwidth(120) end,
				OnCommand=function(self) self:zoomx(0.8*WideScreenDiff()):zoomy(0.6*WideScreenDiff()):diffusebottomedge(color("#BBB9FB")):cropright(1.3):faderight(0.1):sleep(3.60):linear(0.7):cropright(-0.3) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			}
		},
		Def.ActorFrame{
			Name="W5",
			InitCommand=function(self) self:y(-95*WideScreenDiff()) end,
			Def.Sprite {
				Texture="_E "..(isFinal() and "Final" or "Normal"),
				InitCommand=function(self) self:x(-155*WideScreenDiff()):horizalign(left) if ThemePrefs.Get("Recolor") then self:diffuse(TapNoteScoreToColor("TapNoteScore_W5")) end end,
				OnCommand=function(self) self:zoom(WideScreenDiff()):addx(-100):diffusealpha(0):sleep(3.40):bounceend(0.4):addx(100):diffusealpha(1) end,
				OffCommand=function(self) self:sleep(0.25):bouncebegin(0.4):addx(-100):diffusealpha(0) end
			},
			Def.BitmapText {
				Name="W5Column"..PlayerNumberToString(PLAYER_1),
				File=THEME:GetPathF("ScreenEvaluation","JudgmentLineNumber"),
				InitCommand=function(self) self:x(-75*WideScreenDiff()):diffuse(PlayerColor(PLAYER_1)):diffusealpha(0):zoom(0.6*WideScreenDiff()) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.BitmapText {
				Name="W5Judgment"..PlayerNumberToString(PLAYER_1),
				File="_v 26px bold shadow",
				Text=isOpenDDR() and string.upper(label["TapNoteScore_Miss"]) or string.upper(label["TapNoteScore_W5"]),
				InitCommand=function(self) self:x(-150*WideScreenDiff()):horizalign(left):maxwidth(115) end,
				OnCommand=function(self) self:zoomx(0.8*WideScreenDiff()):zoomy(0.6*WideScreenDiff()):diffusebottomedge(color("#BBB9FB")):cropright(1.3):faderight(0.1):sleep(3.60):linear(0.7):cropright(-0.3) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			}
		},
		Def.ActorFrame{
			Condition=not isOpenDDR(),
			Name="Miss",
			InitCommand=function(self) self:y(-70*WideScreenDiff()) end,
			Def.Sprite {
				Texture="_F "..(isFinal() and "Final" or "Normal"),
				InitCommand=function(self) self:x(-155*WideScreenDiff()):horizalign(left) if ThemePrefs.Get("Recolor") then self:diffuse(TapNoteScoreToColor("TapNoteScore_Miss")) end end,
				OnCommand=function(self) self:zoom(WideScreenDiff()):addx(-100):diffusealpha(0):sleep(3.50):bounceend(0.4):addx(100):diffusealpha(1) end,
				OffCommand=function(self) self:sleep(0.3):bouncebegin(0.4):addx(-100):diffusealpha(0) end
			},
			Def.BitmapText {
				Name="MissColumn"..PlayerNumberToString(PLAYER_1),
				File=THEME:GetPathF("ScreenEvaluation","JudgmentLineNumber"),
				InitCommand=function(self) self:x(-78*WideScreenDiff()):diffuse(PlayerColor(PLAYER_1)):diffusealpha(0):zoom(0.6*WideScreenDiff()) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.BitmapText {
				Name="MissJudgment"..PlayerNumberToString(PLAYER_1),
				File="_v 26px bold shadow",
				Text=string.upper(label["TapNoteScore_Miss"]),
				InitCommand=function(self) self:x(-150*WideScreenDiff()):horizalign(left) end,
				OnCommand=function(self) self:zoomx(0.8*WideScreenDiff()):zoomy(0.6*WideScreenDiff()):diffusebottomedge(color("#BBB9FB")):cropright(1.3):faderight(0.1):sleep(3.60):linear(0.7):cropright(-0.3) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			}
		}
	},
	Def.ActorFrame{
		Condition=showOffset,
		InitCommand=function(self) if WideScreenDiff_(1.4) < 1 then self:zoomx(5/6) end end,
		Name="OffsetFrames",
		Def.ActorFrame{
			Name="W0",
			Condition=faplus,
			InitCommand=function(self) self:y(-220*WideScreenDiff()) end,
			Def.BitmapText {
				File="_ScreenEvaluation numbers",
				InitCommand=function(self) self:x(-155*WideScreenDiff()):y(-15*WideScreenDiff()):horizalign(right):diffuse(color("#FFFFFF")):shadowlength(1):shadowcolor(color("#000000")) end,
				BeginCommand=function(self) self:zoom(0.4*WideScreenDiff()):cropleft(1.3):fadeleft(0.1):sleep(3.60):linear(0.7):cropleft(-0.3) end,
				OnCommand=function(self) self:settextf("%04d",showAll and perfectP1 or perfect):AddAttribute(0, {Length = math.max(4-string.len(''..(showAll and perfectP1 or perfect)), 0),Diffuse = color("#808080")}) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.BitmapText {
				File="_ScreenEvaluation numbers",
				InitCommand=function(self) self:x(-155*WideScreenDiff()):y(-5*WideScreenDiff()):horizalign(right):diffuse(color("#1E90FF")):shadowlength(1):shadowcolor(color("#000000")) end,
				BeginCommand=function(self) self:zoom(0.4*WideScreenDiff()):cropleft(1.3):fadeleft(0.1):sleep(3.60):linear(0.7):cropleft(-0.3) end,
				OnCommand=function(self) self:settextf("%04d",showAll and earlyP1["TapNoteScore_W0"] or early["TapNoteScore_W0"]):AddAttribute(0, {Length = math.max(4-string.len(''..(showAll and earlyP1["TapNoteScore_W0"] or early["TapNoteScore_W0"])), 0),Diffuse = color("#000080")}) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.BitmapText {
				File="_ScreenEvaluation numbers",
				InitCommand=function(self) self:x(-155*WideScreenDiff()):y(5*WideScreenDiff()):horizalign(right):diffuse(color("#FF0000")):shadowlength(1):shadowcolor(color("#000000")) end,
				BeginCommand=function(self) self:zoom(0.4*WideScreenDiff()):cropleft(1.3):fadeleft(0.1):sleep(3.60):linear(0.7):cropleft(-0.3) end,
				OnCommand=function(self) self:settextf("%04d",showAll and lateP1["TapNoteScore_W0"] or late["TapNoteScore_W0"]):AddAttribute(0, {Length = math.max(4-string.len(''..(showAll and lateP1["TapNoteScore_W0"] or late["TapNoteScore_W0"])), 0),Diffuse = color("#800000")}) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			}
		},
		Def.ActorFrame{
			Name="W1",
			InitCommand=function(self) self:y(-195*WideScreenDiff()) end,
			Def.BitmapText {
				Condition=not faplus,
				File="_ScreenEvaluation numbers",
				InitCommand=function(self) self:x(-155*WideScreenDiff()):y(-15*WideScreenDiff()):horizalign(right):diffuse(color("#FFFFFF")):shadowlength(1):shadowcolor(color("#000000")) end,
				BeginCommand=function(self) self:zoom(0.4*WideScreenDiff()):cropleft(1.3):fadeleft(0.1):sleep(3.60):linear(0.7):cropleft(-0.3) end,
				OnCommand=function(self) self:settextf("%04d",showAll and perfectP1 or perfect):AddAttribute(0, {Length = math.max(4-string.len(''..(showAll and perfectP1 or perfect)), 0),Diffuse = color("#808080")}) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.BitmapText {
				File="_ScreenEvaluation numbers",
				InitCommand=function(self) self:x(-155*WideScreenDiff()):y(-5*WideScreenDiff()):horizalign(right):diffuse(color("#1E90FF")):shadowlength(1):shadowcolor(color("#000000")) end,
				BeginCommand=function(self) self:zoom(0.4*WideScreenDiff()):cropleft(1.3):fadeleft(0.1):sleep(3.60):linear(0.7):cropleft(-0.3) end,
				OnCommand=function(self) self:settextf("%04d",showAll and earlyP1["TapNoteScore_W1"] or early["TapNoteScore_W1"]):AddAttribute(0, {Length = math.max(4-string.len(''..(showAll and earlyP1["TapNoteScore_W1"] or early["TapNoteScore_W1"])), 0),Diffuse = color("#000080")}) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.BitmapText {
				File="_ScreenEvaluation numbers",
				InitCommand=function(self) self:x(-155*WideScreenDiff()):y(5*WideScreenDiff()):horizalign(right):diffuse(color("#FF0000")):shadowlength(1):shadowcolor(color("#000000")) end,
				BeginCommand=function(self) self:zoom(0.4*WideScreenDiff()):cropleft(1.3):fadeleft(0.1):sleep(3.60):linear(0.7):cropleft(-0.3) end,
				OnCommand=function(self) self:settextf("%04d",showAll and lateP1["TapNoteScore_W1"] or late["TapNoteScore_W1"]):AddAttribute(0, {Length = math.max(4-string.len(''..(showAll and lateP1["TapNoteScore_W1"] or late["TapNoteScore_W1"])), 0),Diffuse = color("#800000")}) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			}
		},
		Def.ActorFrame{
			Name="W2",
			InitCommand=function(self) self:y(-170*WideScreenDiff()) end,
			Def.BitmapText {
				File="_ScreenEvaluation numbers",
				InitCommand=function(self) self:x(-155*WideScreenDiff()):y(-5*WideScreenDiff()):horizalign(right):diffuse(color("#1E90FF")):shadowlength(1):shadowcolor(color("#000000")) end,
				BeginCommand=function(self) self:zoom(0.4*WideScreenDiff()):cropleft(1.3):fadeleft(0.1):sleep(3.60):linear(0.7):cropleft(-0.3) end,
				OnCommand=function(self) self:settextf("%04d",showAll and earlyP1["TapNoteScore_W2"] or early["TapNoteScore_W2"]):AddAttribute(0, {Length = math.max(4-string.len(''..(showAll and earlyP1["TapNoteScore_W2"] or early["TapNoteScore_W2"])), 0),Diffuse = color("#000080")}) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.BitmapText {
				File="_ScreenEvaluation numbers",
				InitCommand=function(self) self:x(-155*WideScreenDiff()):y(5*WideScreenDiff()):horizalign(right):diffuse(color("#FF0000")):shadowlength(1):shadowcolor(color("#000000")) end,
				BeginCommand=function(self) self:zoom(0.4*WideScreenDiff()):cropleft(1.3):fadeleft(0.1):sleep(3.60):linear(0.7):cropleft(-0.3) end,
				OnCommand=function(self) self:settextf("%04d",showAll and lateP1["TapNoteScore_W2"] or late["TapNoteScore_W2"]):AddAttribute(0, {Length = math.max(4-string.len(''..(showAll and lateP1["TapNoteScore_W2"] or late["TapNoteScore_W2"])), 0),Diffuse = color("#800000")}) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			}
		},
		Def.ActorFrame{
			Name="W3",
			InitCommand=function(self) self:y(-145*WideScreenDiff()) end,
			Def.BitmapText {
				File="_ScreenEvaluation numbers",
				InitCommand=function(self) self:x(-155*WideScreenDiff()):y(-5*WideScreenDiff()):horizalign(right):diffuse(color("#1E90FF")):shadowlength(1):shadowcolor(color("#000000")) end,
				BeginCommand=function(self) self:zoom(0.4*WideScreenDiff()):cropleft(1.3):fadeleft(0.1):sleep(3.60):linear(0.7):cropleft(-0.3) end,
				OnCommand=function(self) self:settextf("%04d",showAll and earlyP1["TapNoteScore_W3"] or early["TapNoteScore_W3"]):AddAttribute(0, {Length = math.max(4-string.len(''..(showAll and earlyP1["TapNoteScore_W3"] or early["TapNoteScore_W3"])), 0),Diffuse = color("#000080")}) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.BitmapText {
				File="_ScreenEvaluation numbers",
				InitCommand=function(self) self:x(-155*WideScreenDiff()):y(5*WideScreenDiff()):horizalign(right):diffuse(color("#FF0000")):shadowlength(1):shadowcolor(color("#000000")) end,
				BeginCommand=function(self) self:zoom(0.4*WideScreenDiff()):cropleft(1.3):fadeleft(0.1):sleep(3.60):linear(0.7):cropleft(-0.3) end,
				OnCommand=function(self) self:settextf("%04d",showAll and lateP1["TapNoteScore_W3"] or late["TapNoteScore_W3"]):AddAttribute(0, {Length = math.max(4-string.len(''..(showAll and lateP1["TapNoteScore_W3"] or late["TapNoteScore_W3"])), 0),Diffuse = color("#800000")}) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			}
		},
		Def.ActorFrame{
			Name="W4",
			InitCommand=function(self) self:y(-120*WideScreenDiff()) end,
			Def.BitmapText {
				File="_ScreenEvaluation numbers",
				InitCommand=function(self) self:x(-155*WideScreenDiff()):y(-5*WideScreenDiff()):horizalign(right):diffuse(color("#1E90FF")):shadowlength(1):shadowcolor(color("#000000")) end,
				BeginCommand=function(self) self:zoom(0.4*WideScreenDiff()):cropleft(1.3):fadeleft(0.1):sleep(3.60):linear(0.7):cropleft(-0.3) end,
				OnCommand=function(self) self:settextf("%04d",showAll and earlyP1["TapNoteScore_W4"] or early["TapNoteScore_W4"]):AddAttribute(0, {Length = math.max(4-string.len(''..(showAll and earlyP1["TapNoteScore_W4"] or early["TapNoteScore_W4"])), 0),Diffuse = color("#000080")}) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.BitmapText {
				File="_ScreenEvaluation numbers",
				InitCommand=function(self) self:x(-155*WideScreenDiff()):y(5*WideScreenDiff()):horizalign(right):diffuse(color("#FF0000")):shadowlength(1):shadowcolor(color("#000000")) end,
				BeginCommand=function(self) self:zoom(0.4*WideScreenDiff()):cropleft(1.3):fadeleft(0.1):sleep(3.60):linear(0.7):cropleft(-0.3) end,
				OnCommand=function(self) self:settextf("%04d",showAll and lateP1["TapNoteScore_W4"] or late["TapNoteScore_W4"]):AddAttribute(0, {Length = math.max(4-string.len(''..(showAll and lateP1["TapNoteScore_W4"] or late["TapNoteScore_W4"])), 0),Diffuse = color("#800000")}) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			}
		},
		Def.ActorFrame{
			Condition=not isOpenDDR(),
			Name="W5",
			InitCommand=function(self) self:y(-95*WideScreenDiff()) end,
			Def.BitmapText {
				File="_ScreenEvaluation numbers",
				InitCommand=function(self) self:x(-155*WideScreenDiff()):y(-5*WideScreenDiff()):horizalign(right):diffuse(color("#1E90FF")):shadowlength(1):shadowcolor(color("#000000")) end,
				BeginCommand=function(self) self:zoom(0.4*WideScreenDiff()):cropleft(1.3):fadeleft(0.1):sleep(3.60):linear(0.7):cropleft(-0.3) end,
				OnCommand=function(self) self:settextf("%04d",showAll and earlyP1["TapNoteScore_W5"] or early["TapNoteScore_W5"]):AddAttribute(0, {Length = math.max(4-string.len(''..(showAll and earlyP1["TapNoteScore_W5"] or early["TapNoteScore_W5"])), 0),Diffuse = color("#000080")}) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			},
			Def.BitmapText {
				File="_ScreenEvaluation numbers",
				InitCommand=function(self) self:x(-155*WideScreenDiff()):y(5*WideScreenDiff()):horizalign(right):diffuse(color("#FF0000")):shadowlength(1):shadowcolor(color("#000000")) end,
				BeginCommand=function(self) self:zoom(0.4*WideScreenDiff()):cropleft(1.3):fadeleft(0.1):sleep(3.60):linear(0.7):cropleft(-0.3) end,
				OnCommand=function(self) self:settextf("%04d",showAll and lateP1["TapNoteScore_W5"] or late["TapNoteScore_W5"]):AddAttribute(0, {Length = math.max(4-string.len(''..(showAll and lateP1["TapNoteScore_W5"] or late["TapNoteScore_W5"])), 0),Diffuse = color("#800000")}) end,
				OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
			}
		}
	},
	Def.Sprite {
		Texture="graph",
		InitCommand=function(self) self:x(-52*WideScreenDiff()):y(100*WideScreenDiff()):zoom(WideScreenDiff()):addx(-EvalTweenDistance()) end,
		OnCommand=function(self) self:sleep(3):decelerate(0.3):addx(EvalTweenDistance()) end,
		OffCommand=function(self) self:accelerate(0.3):addx(-EvalTweenDistance()) end
	},
	Def.ActorFrame{
		Condition=showOffset and ThemePrefs.Get("ShowOffsetGraphics"),
		Name="OffsetGraphics",
		InitCommand=function(self) if WideScreenDiff_(1.4) < 1 and showOffset then self:zoomx(5/6-0.01) end self:diffusealpha(0) end,
		BeginCommand=function(self) self:diffusealpha(0):sleep(3.60):linear(0.7):diffusealpha(1) end,
		OffCommand=function(self) self:linear(0.2):diffusealpha(0) end,
		Def.Quad{
			InitCommand=function(self) self:x(-191*WideScreenDiff()):y(-85*WideScreenDiff()):zoom(WideScreenDiff()):valign(1):diffuse(color("#800000")):zoomto(2,120) end
		},
		Def.Quad{
			InitCommand=function(self) self:x(-191*WideScreenDiff()):y(-85*WideScreenDiff()):zoom(WideScreenDiff()):valign(1):diffuse(color("#FF0000")) end,
			OnCommand=function(self)
				local cur,max,size = 0,perfect,120
				for _,e in pairs(showAll and earlyP1 or early) do max = max + e end
				for _,l in pairs(showAll and lateP1 or late) do
					cur = cur + l
					max = max + l
				end
				self:zoomto(2,cur/max*size)
			end
		},
		Def.Quad{
			InitCommand=function(self) self:x(-193*WideScreenDiff()):y(-205*WideScreenDiff()):zoom(WideScreenDiff()):valign(0):diffuse(color("#404040")):zoomto(2,120) end
		},
		Def.Quad{
			InitCommand=function(self) self:x(-193*WideScreenDiff()):zoom(WideScreenDiff()):valign(0):diffuse(color("#FFFFFF")) end,
			OnCommand=function(self)
				local move,max,size = 0,perfect,120
				for _,l in pairs(showAll and lateP1 or late) do max = max + l end
				for _,e in pairs(showAll and earlyP1 or early) do
					move = move + e
					max = max + e
				end
				self:y((-205+(move/max*size))*WideScreenDiff()):zoomto(2,perfect/max*size)
			end
		},
		Def.Quad{
			InitCommand=function(self) self:x(-195.5*WideScreenDiff()):y(-205*WideScreenDiff()):zoom(WideScreenDiff()):valign(0):diffuse(color("#000080")):zoomto(2,120) end
		},
		Def.Quad{
			InitCommand=function(self) self:x(-195*WideScreenDiff()):y(-205*WideScreenDiff()):zoom(WideScreenDiff()):valign(0):diffuse(color("#1E90FF")) end,
			OnCommand=function(self)
				local cur,max,size = 0,perfect,120
				for _,l in pairs(showAll and lateP1 or late) do max = max + l end
				for _,e in pairs(showAll and earlyP1 or early) do
					cur = cur + e
					max = max + e
				end
				self:zoomto(2,cur/max*size)
			end
		},
		Def.ActorMultiVertex{
			InitCommand=function(self) self:x(-176*WideScreenDiff()):y(-70*WideScreenDiff()):zoom(WideScreenDiff()):valign(0) end,
			OnCommand=function(self)
				local judgments = {}

				if faplus then
					judgments[#judgments+1]=(showAll and (earlyP1["TapNoteScore_W0"] + lateP1["TapNoteScore_W0"] + perfectP1) or (early["TapNoteScore_W0"] + late["TapNoteScore_W0"]) + perfect)/(showAll and maxP1 or max)*100
					judgments[#judgments+1]=(showAll and (earlyP1["TapNoteScore_W1"] + lateP1["TapNoteScore_W1"]) or (early["TapNoteScore_W1"] + late["TapNoteScore_W1"]))/(showAll and maxP1 or max)*100
				else
					judgments[#judgments+1]=(showAll and (earlyP1["TapNoteScore_W1"] + lateP1["TapNoteScore_W1"] + perfectP1) or (early["TapNoteScore_W1"] + late["TapNoteScore_W1"]) + perfect)/(showAll and maxP1 or max)*100
				end
				judgments[#judgments+1]=(showAll and (earlyP1["TapNoteScore_W2"] + lateP1["TapNoteScore_W2"]) or (early["TapNoteScore_W2"] + late["TapNoteScore_W2"]))/(showAll and maxP1 or max)*100
				judgments[#judgments+1]=(showAll and (earlyP1["TapNoteScore_W3"] + lateP1["TapNoteScore_W3"]) or (early["TapNoteScore_W3"] + late["TapNoteScore_W3"]))/(showAll and maxP1 or max)*100
				judgments[#judgments+1]=(showAll and (earlyP1["TapNoteScore_W4"] + lateP1["TapNoteScore_W4"]) or (early["TapNoteScore_W4"] + late["TapNoteScore_W4"]))/(showAll and maxP1 or max)*100
				judgments[#judgments+1]=(showAll and (earlyP1["TapNoteScore_W5"] + lateP1["TapNoteScore_W5"]) or (early["TapNoteScore_W5"] + late["TapNoteScore_W5"]))/(showAll and maxP1 or max)*100
				judgments[#judgments+1]=(showAll and missesP1 or misses)/(showAll and maxP1 or max)*100

				local vertices = JudgmentCircle(16,judgments)
				self:SetDrawState({Mode = 'DrawMode_Triangles'}):SetVertices(1, vertices):SetNumVertices(#vertices):rotationz(-90)
			end
		}
	},
	Def.BitmapText {
		Condition=ThemePrefs.Get("ShowSurvivedTime"),
		File="_v 26px bold shadow",
		InitCommand=function(self)
			local fail = STATSMAN:GetCurStageStats(PLAYER_1):GetPlayerStageStats(PLAYER_1):GetFailed()
			local alive = STATSMAN:GetCurStageStats():GetPlayerStageStats(PLAYER_1).GetAliveSeconds and STATSMAN:GetCurStageStats():GetPlayerStageStats(PLAYER_1):GetAliveSeconds() or 0
			
			if alive == 0 and not STATSMAN:GetCurStageStats():GetPlayerStageStats(PLAYER_1).GetAliveSeconds then
				local length = TotalPossibleStepSeconds()
				local comboes = STATSMAN:GetCurStageStats():GetPlayerStageStats(PLAYER_1):GetComboList()
				for combo in ivalues(comboes) do alive = combo.SizeSeconds+combo.StartSecond end
			end

			local total = GAMESTATE:IsCourseMode() and TrailUtil.GetTotalSeconds(GAMESTATE:GetCurrentTrail(PLAYER_1)) or 0
			local first = 0
			local last = 0
			if getenv("EvalComboP1") then
				if GAMESTATE:IsCourseMode() then
					self:settext(fail and Time(math.min(alive,total),true).." - "..Time(total,true) or Time(total,true))
					local total = getenv("TimePlayedP1")
					setenv("TimePlayedP1",total+alive)
				else
					if UsesStepCache() then
						first = LoadFromCache(GAMESTATE:GetCurrentSong(),GAMESTATE:GetCurrentSteps(PLAYER_1),"TrueFirstSecond")
						last = LoadFromCache(GAMESTATE:GetCurrentSong(),GAMESTATE:GetCurrentSteps(PLAYER_1),"TrueLastSecond")
					else
						first = GAMESTATE:GetCurrentSong():GetFirstSecond()
						last = GAMESTATE:GetCurrentSong():GetLastSecond()
					end
					self:settext(fail and Time(math.min(alive-first,last-first),true).." - "..Time(last-first,true) or Time(last-first,true))
					local total = getenv("TimePlayedP1")
					setenv("TimePlayedP1",total+math.min(alive-first,last-first))
				end
			end
			if ThemePrefs.Get("ShowSessionTime") then P1[0]["TimePlayed"]=getenv("TimePlayedP1")+TimePlayerP1Adjust end

			self:x(-52*WideScreenDiff()):y(118*WideScreenDiff()):zoomx(0.5*WideScreenDiff()):zoomy(0.4*WideScreenDiff()):addx(-EvalTweenDistance())
			if fail then self:diffuseshift():effectcolor1(color("#FFFFFF")):effectcolor2(color("#FF0000")):effectclock("timerglobal") end
		end,
		OnCommand=function(self) self:sleep(3):decelerate(0.3):addx(EvalTweenDistance()) end,
		OffCommand=function(self) self:accelerate(0.3):addx(-EvalTweenDistance()) end
	},
	Def.BitmapText {
		Condition=getenv("EvalComboP1") and counter~=max and (counter+misses)~=max,
		File="_v 26px bold shadow",
		InitCommand=function(self)
			if STATSMAN:GetCurStageStats(PLAYER_1):GetPlayerStageStats(PLAYER_1):GetFailed() then
				self:diffuseshift():effectcolor1(color("#FFFFFF")):effectcolor2(color("#FF0000")):effectclock("timerglobal"):settext((counter+misses).."/"..max.." ("..math.round(((counter+misses)/max)*100,1).."%)")
			end
			self:x(-52*WideScreenDiff()):y(146*WideScreenDiff()):zoomx(0.5*WideScreenDiff()):zoomy(0.4*WideScreenDiff()):addx(-EvalTweenDistance())
		end,
		OnCommand=function(self) self:sleep(3):decelerate(0.3):addx(EvalTweenDistance()) end,
		OffCommand=function(self) self:accelerate(0.3):addx(-EvalTweenDistance()) end
	},
	Def.Sprite {
		Texture="_glass",
		InitCommand=function(self) self:diffusealpha(0.2):x(-52*WideScreenDiff()):y(100*WideScreenDiff()):zoom(WideScreenDiff()):addx(-EvalTweenDistance()) end,
		OnCommand=function(self) self:sleep(3):decelerate(0.3):addx(EvalTweenDistance()) end,
		OffCommand=function(self) self:accelerate(0.3):addx(-EvalTweenDistance()) end
	}
}