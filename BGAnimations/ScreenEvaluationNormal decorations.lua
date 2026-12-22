local c = { [PLAYER_1] = nil, [PLAYER_2] = nil }
local tChild
local t = Def.ActorFrame{
	InitCommand = function(self) tChild = self:GetChildren() end,
	LoadFallbackB()
}
local view = { [PLAYER_1] = 0, [PLAYER_2] = 0 }
local judges = { [PLAYER_1] = isOpenDDR() and 4 or 5, [PLAYER_2] = isOpenDDR() and 4 or 5 }
if getenv("SetScoreFA"..pname(PLAYER_1)) then judges[PLAYER_1]=judges[PLAYER_1]+1 end
if getenv("SetScoreFA"..pname(PLAYER_2)) then judges[PLAYER_2]=judges[PLAYER_2]+1 end
local enableOffsets = ThemePrefs.Get("ShowOffset")
local offsetInfo = {
	[PLAYER_1] = getenv("OffsetTableP1"),
	[PLAYER_2] = getenv("OffsetTableP2")
}

local timing = GetTimingDifficulty()
local timingChange = { 1.50,1.33,1.16,1.00,0.84,0.66,0.50,0.33,0.20 }
local W0 = 0.0135*timingChange[timing]
local W1 = (isOpenDDR() and 0.0167 or PREFSMAN:GetPreference("TimingWindowSecondsW1"))*timingChange[timing]
local W2 = (isOpenDDR() and 0.0333 or PREFSMAN:GetPreference("TimingWindowSecondsW2"))*timingChange[timing]
local W3 = (isOpenDDR() and 0.0920 or PREFSMAN:GetPreference("TimingWindowSecondsW3"))*timingChange[timing]
local W4 = (isOpenDDR() and 0.1420 or PREFSMAN:GetPreference("TimingWindowSecondsW4"))*timingChange[timing]
local W5 = (isOpenDDR() and 0.0000 or PREFSMAN:GetPreference("TimingWindowSecondsW5"))*timingChange[timing]
local Wadd = (isOpenDDR() or isEtterna("0.72")) and 0.0000 or PREFSMAN:GetPreference("TimingWindowAdd")

local highscore = { [PLAYER_1] = (getenv("HighscoreTableP1") or {}), [PLAYER_2] = (getenv("HighscoreTableP2") or {}) }
local target = { [PLAYER_1] = (getenv("TargetTableP1") or {}), [PLAYER_2] = (getenv("TargetTableP2") or {}) }
local Hmax = { [PLAYER_1] = 0, [PLAYER_2] = 0 }
local Hmul = { [PLAYER_1] = 1, [PLAYER_2] = 1 }
local Tmax = { [PLAYER_1] = 0, [PLAYER_2] = 0 }
local Tmul = { [PLAYER_1] = 1, [PLAYER_2] = 1 }
local maxJ = { [PLAYER_1] = 0, [PLAYER_2] = 0 }
local maxT = { [PLAYER_1] = 0, [PLAYER_2] = 0 }
local maxEarly = { [PLAYER_1] = 0, [PLAYER_2] = 0 }
local maxLate = { [PLAYER_1] = 0, [PLAYER_2] = 0 }
local maxView = { [PLAYER_1] = 5, [PLAYER_2] = 5 }

for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
	if target[pn] ~= {} then
		if highscore[pn] ~= {} then
			maxView[pn] = 7
		else
			maxView[pn] = 6
		end
	end
end

for pn in ivalues(GAMESTATE:GetEnabledPlayers()) do
	if #highscore[pn] > 0 then
		for score in ivalues(highscore[pn]) do
			Hmax[pn] = math.max(Hmax[pn],math.abs(score[2]))
		end
		while Hmul[pn]*4 <= Hmax[pn]*1.1 do
			if Hmul[pn] < 5 then
				Hmul[pn] = Hmul[pn] + 1
			else
				Hmul[pn] = Hmul[pn] + 5
			end
		end
	end
	if #target[pn] > 0 then
		for score in ivalues(target[pn]) do
			Tmax[pn] = math.max(Tmax[pn],math.abs(score[2]))
		end
		while Tmul[pn]*4 <= Tmax[pn]*1.1 do
			if Tmul[pn] < 5 then
				Tmul[pn] = Tmul[pn] + 1
			else
				Tmul[pn] = Tmul[pn] + 5
			end
		end
	end
end

if ShowStandardDecoration("StepsDisplay") then
	for pn in ivalues(GAMESTATE:GetEnabledPlayers()) do
		local t2 = Def.ActorFrame{
			Def.Sprite {
				Texture = THEME:GetPathG("_difficulty icons",isFinal() and "final" or "normal"),
				InitCommand=function(self) self:zoomy(0.8):animate(0):zoomx((pn==PLAYER_2) and -0.8 or 0.8):playcommand("Update") end,
				UpdateCommand=function(self)
					local StepsOrTrail = GAMESTATE:IsCourseMode() and GAMESTATE:GetCurrentTrail(pn) or GAMESTATE:GetCurrentSteps(pn)
					if StepsOrTrail then self:setstate(DifficultyToState(StepsOrTrail:GetDifficulty())) end
				end
			},
			Def.Sprite {
				Condition=getenv("Flare"..pname(pn)) > 0 and not GAMESTATE:IsCourseMode(),
				Texture = THEME:GetPathB("ScreenGameplay","overlay/_border"),
				InitCommand=function(self) self:zoomy(0.4):zoomx((pn==PLAYER_2) and -0.4 or 0.4):playcommand("ChangeBorder")  end,
				ChangeBorderCommand=function(self)
					local level = getenv("Flare"..pname(pn))
					local float = getenv("FlareFloat"..pname(pn))
					if level == 0 then
						self:diffusealpha(0)
					elseif float then
						local float = getenv("FlareDisplay"..pname(pn))
						if type(float[#float][2]) ~= 'table' then
							level = #split("|",float[#float][2])
						else
							level = #float[#float][2]
						end
						if level <= getenv("Flare"..pname(pn)) and tonumber(float[#float][2][level]) <= 0 then
							self:diffusealpha(0)
						else
							if flareColor[level] == "rainbow" then self:rainbow() else self:stopeffect():diffuse(color(flareColor[level])) end
						end
					else
						if flareColor[level] == "rainbow" then self:rainbow() else self:stopeffect():diffuse(color(flareColor[level])) end
					end
				end
			},
			Def.BitmapText {
				Condition=getenv("Flare"..pname(pn)) > 0 and not GAMESTATE:IsCourseMode(),
				File = "_v 26px bold black",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):addy(-11*WideScreenDiff()):playcommand("ChangeBorder") end,
				ChangeBorderMessageCommand=function(self)
					local level = getenv("Flare"..pname(pn))
					local float = getenv("FlareFloat"..pname(pn))
					if level == 0 then
						self:diffusealpha(0)
					elseif float then
						local float = getenv("FlareDisplay"..pname(pn))
						if type(float[#float][2]) ~= 'table' then
							level = #split("|",float[#float][2])
						else
							level = #float[#float][2]
						end
						if level <= getenv("Flare"..pname(pn)) and tonumber(float[#float][2][level]) <= 0 then
							self:diffusealpha(0)
						else
							self:settext("FLARE "..flareName[level])
						end
					end
				end
			},
			Def.StepsDisplay {
				InitCommand=function(self) self:Load("StepsDisplayEvaluation",pn):SetFromGameState(pn) end,
				UpdateNetEvalStatsMessageCommand=function(self,param)
					if GAMESTATE:IsPlayerEnabled(pn) or isVS() then self:SetFromSteps(param.Steps) end
				end
			}
		}
		t[#t+1] = t2 .. {
			InitCommand=function(self)
				self:name("StepsDisplay"..pname(pn))
				ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
			end
		}
	end
end

for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
	if GAMESTATE:IsPlayerEnabled(pn) then
		if ThemePrefs.Get("EnableGrooveStats") then
			t[#t+1] = loadfile(THEME:GetPathG(Var "LoadingScreen", "GrooveStatsRecord"))(pn) .. {
				InitCommand=function(self)
					self:player(pn):name("GrooveStatsRecord" .. PlayerNumberToString(pn))
					ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
				end
			}
		else
			t[#t+1] = loadfile(THEME:GetPathG(Var "LoadingScreen", "MachineRecord"))(pn) .. {
				InitCommand=function(self)
					self:player(pn):name("MachineRecord" .. PlayerNumberToString(pn))
					ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
				end
			}
		end
		t[#t+1] = loadfile(THEME:GetPathG(Var "LoadingScreen", "PersonalRecord"))(pn)..{
			InitCommand=function(self)
				self:player(pn):name("PersonalRecord" .. PlayerNumberToString(pn))
				ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
			end
		}
		t[#t+1] = loadfile(THEME:GetPathG(Var "LoadingScreen", "FlareRecord"))(pn)..{
			InitCommand=function(self)
				self:player(pn):name("FlareRecord" .. PlayerNumberToString(pn)):visible(getenv("EvalCombo"..pname(pn)))
				ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
			end
		}
		t[#t+1] = loadfile(THEME:GetPathG(Var "LoadingScreen", "IIDXClearRecord"))(pn)..{
			InitCommand=function(self)
				self:player(pn):name("IIDXClearRecord" .. PlayerNumberToString(pn)):visible(getenv("EvalCombo"..pname(pn)))
				ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
			end
		}
		t[#t+1] = loadfile(THEME:GetPathG(Var "LoadingScreen", "AutoPlayer"))(pn) .. {
			InitCommand=function(self)
				self:player(pn):name("AutoPlayer" .. PlayerNumberToString(pn))
				ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
			end
		}
		if PROFILEMAN:IsPersistentProfile(pn) then
			t[#t+1] = loadfile(THEME:GetPathG(Var "LoadingScreen", "PacemakerRecord"))(pn)..{
				InitCommand=function(self)
					self:player(pn):name("PacemakerRecord" .. PlayerNumberToString(pn))
					ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
				end
			}
		end
	end
end

local function CalcMinusStepSeconds(pn)
	if isEtterna("0.55") then return 0 end
	local fSecs = 0

	if GAMESTATE:IsCourseMode() then
		local trail = GAMESTATE:GetCurrentTrail(pn):GetTrailEntry(1)
		if trail then
			local song = trail:GetSong()
			if song then
				fSecs = fSecs + song:GetFirstSecond()
			end
		end
	else
		fSecs = fSecs + GAMESTATE:GetCurrentSong():GetFirstSecond()
	end

    local songoptions = GAMESTATE:GetSongOptionsObject("ModsLevel_Song")
    if not songoptions then return fSecs end

    return fSecs / songoptions:MusicRate()
end

local function CalcMaxStepSeconds(pn)
	if isEtterna("0.55") then return 0 end
	local fSecs = 0

	if GAMESTATE:IsCourseMode() then
		for trail in ivalues(GAMESTATE:GetCurrentTrail(pn):GetTrailEntries()) do
			if trail then
				local song = trail:GetSong()
				if song then
					fSecs = fSecs + song:GetLastSecond() - song:GetFirstSecond()
				end
			end
		end
	else
		fSecs = fSecs + GAMESTATE:GetCurrentSong():GetLastSecond() - GAMESTATE:GetCurrentSong():GetFirstSecond()
	end

    local songoptions = GAMESTATE:GetSongOptionsObject("ModsLevel_Song")
    if not songoptions then return fSecs end

    return fSecs / songoptions:MusicRate()
end

local function GetVertices(flare,level)
	local graphH = 68
	local graphW = 192
    local vertices = {}
	local max = flare[#flare][1]

    for i=1, #flare - 1 do
		local curX = flare[i][1]
		local nextX = flare[i+1][1]
		local curY = flare[i][2][level] or 0
		local nextY = flare[i+1][2][level] or 0
		if string.find(curY,"-") then curY = 0 end
		if string.find(nextY,"-") then nextY = 0 end
        local col = color(flareColor[level] == "rainbow" and "#ffffff" or flareColor[level])
        vertices[#vertices+1] = { {math.min(1,curX/max)*graphW, (curY/10000)*graphH, 0}, col }
        vertices[#vertices+1] = { {math.min(1,curX/max)*graphW, 0, 0}, col }
        vertices[#vertices+1] = { {math.min(1,nextX/max)*graphW, 0, 0}, col }
        vertices[#vertices+1] = { {math.min(1,nextX/max)*graphW, (nextY/10000)*graphH, 0}, col }
    end
    return vertices
end

local function GetVerticesOutFox(lives,pn)
	local graphH = 68
	local graphW = 192
    local vertices = {}
	local max = #lives

    for i=1, #lives - 1 do
		local curX = i
		local nextX = i+1
		local curY = lives[i] or 0
		local nextY = lives[i+1] or 0
        vertices[#vertices+1] = { {math.min(1,curX/max)*graphW, curY*graphH, 0}, PlayerColor(pn) }
        vertices[#vertices+1] = { {math.min(1,curX/max)*graphW, 0, 0}, PlayerColorSemi(pn) }
        vertices[#vertices+1] = { {math.min(1,nextX/max)*graphW, 0, 0}, PlayerColorSemi(pn) }
        vertices[#vertices+1] = { {math.min(1,nextX/max)*graphW, nextY*graphH, 0}, PlayerColor(pn) }
    end
    return vertices
end

local function GetVerticesBackground(other)
	local graphH = 68
	local graphW = 192
    local vertices = {}

	if other then
		vertices[#vertices+1] = { {graphW*1.0, 0, 0}, color("#80000080") }
		vertices[#vertices+1] = { {graphW*0.5, 0, 0}, color("#80000080") }
		vertices[#vertices+1] = { {graphW*0.5, -graphH, 0}, color("#80000080") }
		vertices[#vertices+1] = { {graphW*1.0, -graphH, 0}, color("#80000080") }
		vertices[#vertices+1] = { {graphW*0.0, 0, 0}, color("#00008080") }
		vertices[#vertices+1] = { {graphW*0.5, 0, 0}, color("#00008080") }
		vertices[#vertices+1] = { {graphW*0.5, -graphH, 0}, color("#00008080") }
		vertices[#vertices+1] = { {graphW*0.0, -graphH, 0}, color("#00008080") }
	else
		vertices[#vertices+1] = { {0, -graphH*0.0, 0}, color("#80000080") }
		vertices[#vertices+1] = { {0, -graphH*0.5, 0}, color("#80000080") }
		vertices[#vertices+1] = { {graphW, -graphH*0.5, 0}, color("#80000080") }
		vertices[#vertices+1] = { {graphW, -graphH*0.0, 0}, color("#80000080") }
		vertices[#vertices+1] = { {0, -graphH*1.0, 0}, color("#00008080") }
		vertices[#vertices+1] = { {0, -graphH*0.5, 0}, color("#00008080") }
		vertices[#vertices+1] = { {graphW, -graphH*0.5, 0}, color("#00008080") }
		vertices[#vertices+1] = { {graphW, -graphH*1.0, 0}, color("#00008080") }
	end

	return vertices
end

local function GetVerticesOffsetDot(pn)
	local offset = offsetInfo[pn]
	local graphH = 68/2
	local graphW = 192
    local vertices = {}
	local max = TotalPossibleStepSeconds()
	local min = CalcMinusStepSeconds(pn)
	local JudgeScale = isOutFoxV(20230624) and GAMESTATE:GetPlayerState(pn):GetPlayerOptions("ModsLevel_Preferred"):JudgeScale() or 1
	local jugd = (getenv("SetScoreFA"..pname(pn)) or forceFA(pn)) and {{W0*JudgeScale+Wadd,color("#7BE8FF")},{W1*JudgeScale+Wadd,color("#FFFFFF")}} or {{W1*JudgeScale+Wadd,color("#7BE8FF")}}
	jugd[#jugd+1]={W2*JudgeScale+Wadd,color("#FFA959")}
	jugd[#jugd+1]={W3*JudgeScale+Wadd,color("#67FF19")}
	jugd[#jugd+1]={W4*JudgeScale+Wadd,color("#D366FF")}
	if not isOpenDDR() then jugd[#jugd+1]={W5*JudgeScale+Wadd,color("#FF7149")} end
	local maxjudg = math.round(jugd[judges[pn]][1],3)
    local lines = isOutFox(20201100)

    for off=1, #offset do
		local curX = offset[off][1]-min
		local nextX = offset[off][1]-min
		local curY = offset[off][2]
		local nextY = offset[off][2]
		for j=1, judges[pn] do
			if offset[off][2] == "Miss" then
				if lines then
					vertices[#vertices+1] = { {math.min(1,curX/max)*graphW, -2*graphH, 0}, color("#FF080880") }
					vertices[#vertices+1] = { {math.min(1,curX/max)*graphW, 0, 0}, color("#FF080880") }
					break
				else
					vertices[#vertices+1] = { {math.min(1,(curX/max-0.0015))*graphW, -2*graphH, 0}, color("#FF080880") }
					vertices[#vertices+1] = { {math.min(1,(curX/max-0.0015))*graphW, 0, 0}, color("#FF080880") }
					vertices[#vertices+1] = { {math.min(1,(curX/max+0.0015))*graphW, 0, 0}, color("#FF080880") }
					vertices[#vertices+1] = { {math.min(1,(curX/max+0.0015))*graphW, -2*graphH, 0}, color("#FF080880") }
					break
				end
			else
				if math.abs(offset[off][2]) <= jugd[j][1] then
					curY = curY / maxjudg - 1
					nextY = nextY / maxjudg - 1

					if lines then
						vertices[#vertices+1] = { {math.min(1,curX/max)*graphW, (curY-0.01)*graphH, 0}, jugd[j][2] }
						vertices[#vertices+1] = { {math.min(1,nextX/max)*graphW, (nextY+0.01)*graphH, 0}, jugd[j][2] }
						break
					else
						vertices[#vertices+1] = { {math.min(1,curX/max-0.0015)*graphW, (curY-0.01)*graphH, 0}, jugd[j][2] }
						vertices[#vertices+1] = { {math.min(1,curX/max-0.0015)*graphW, (curY+0.01)*graphH, 0}, jugd[j][2] }
						vertices[#vertices+1] = { {math.min(1,nextX/max+0.0015)*graphW, (nextY+0.01)*graphH, 0}, jugd[j][2] }
						vertices[#vertices+1] = { {math.min(1,nextX/max+0.0015)*graphW, (nextY-0.01)*graphH, 0}, jugd[j][2] }
						break
					end
				end
			end
		end
    end
    return vertices
end

local function GetVerticesPacemakerDot(PMT,pn)
	local graphH = 68/2
	local graphW = 192
    local vertices = {}
	local max = TotalPossibleStepSeconds()
	local min = CalcMinusStepSeconds(pn)
	local offset = PMT and target[pn] or highscore[pn]
	local PMmax = PMT and Tmul[pn] or Hmul[pn]
	PMmax = PMmax * 4

    local lines = isOutFox(20201100)

    for off=2, #offset do
		local currentX = offset[off][1]-min
		local currentY = offset[off][2]*-1
		local color = currentY > 0 and color("#FF0000") or color("#00FF00")
		currentY = currentY / PMmax - 1
		if currentX > 0 then
			if lines then
				vertices[#vertices+1] = { {math.min(1,currentX/max)*graphW, (currentY-0.01)*graphH, 0}, color }
				vertices[#vertices+1] = { {math.min(1,currentX/max)*graphW, (currentY+0.01)*graphH, 0}, color  }
			else
				vertices[#vertices+1] = { {math.min(1,currentX/max-0.0015)*graphW, (currentY-0.01)*graphH, 0}, color }
				vertices[#vertices+1] = { {math.min(1,currentX/max-0.0015)*graphW, (currentY+0.01)*graphH, 0}, color }
				vertices[#vertices+1] = { {math.min(1,currentX/max+0.0015)*graphW, (currentY+0.01)*graphH, 0}, color }
				vertices[#vertices+1] = { {math.min(1,currentX/max+0.0015)*graphW, (currentY-0.01)*graphH, 0}, color }
			end
		end
    end
    return vertices
end

local function GetVerticesOffsetLine(pn)
	local data = offsetInfo[pn]
	local graphH = 68
	local graphW = 192/2
    local vertices = {}
	local max = 0
	local JudgeScale = isOutFoxV(20230624) and GAMESTATE:GetPlayerState(pn):GetPlayerOptions("ModsLevel_Preferred"):JudgeScale() or 1
	local jugd = (getenv("SetScoreFA"..pname(pn)) or forceFA(pn)) and {{W0*JudgeScale+Wadd,color("#7BE8FF")},{W1*JudgeScale+Wadd,color("#FFFFFF")}} or {{W1*JudgeScale+Wadd,color("#7BE8FF")}}
	jugd[#jugd+1]={W2*JudgeScale+Wadd,color("#FFA959")}
	jugd[#jugd+1]={W3*JudgeScale+Wadd,color("#67FF19")}
	jugd[#jugd+1]={W4*JudgeScale+Wadd,color("#D366FF")}
	if not isOpenDDR() then jugd[#jugd+1]={W5*JudgeScale+Wadd,color("#FF7149")} end
	local maxjudg = math.round(jugd[judges[pn]][1],3)
    local lines = isOutFox(20201100)

	local offset = {}
	for t in ivalues(data) do
		if t[2] and t[2] ~= "Miss" then
			if type(t[2]) == "string" then t[2] = tonumber(t[2]) end
			t[2]=math.round(t[2],3)
			offset[t[2]] = (offset[t[2]] or 0) + 1
		end
	end
	for check = -maxjudg,maxjudg+0.001,0.001 do
		check=math.round(check,3)
		if offset[check] then max=math.max(max,offset[check]) end
	end
	for i = -maxjudg,maxjudg+0.001,0.001 do
		i=math.round(i,3)
		if offset[i] then
			for j=1, judges[pn] do
				if math.abs(i) <= jugd[j][1] then
					if lines then
						vertices[#vertices+1] = { {math.min(1,i/maxjudg)*graphW+graphW, -(offset[i]/max)*graphH, 0}, jugd[j][2] }
						vertices[#vertices+1] = { {math.min(1,i/maxjudg)*graphW+graphW, (0)*graphH, 0}, jugd[j][2] }
						break
					else
						vertices[#vertices+1] = { {math.min(1,i/maxjudg)*graphW+graphW, -(offset[i]/max)*graphH, 0}, jugd[j][2] }
						vertices[#vertices+1] = { {math.min(1,i/maxjudg-0.01)*graphW+graphW, (0)*graphH, 0}, jugd[j][2] }
						vertices[#vertices+1] = { {math.min(1,i/maxjudg+0.01)*graphW+graphW, (0)*graphH, 0}, jugd[j][2] }
						vertices[#vertices+1] = { {math.min(1,i/maxjudg)*graphW+graphW, -(offset[i]/max)*graphH, 0}, jugd[j][2] }
						break
					end
				end
			end
		end
    end
    return vertices
end

local function GetVerticesJudgmentTime(pn)
	local data = offsetInfo[pn]
	local graphH = 68
	local graphW = 192/2
    local vertices = {}
    local lines = isOutFox(20201100)

	local countJudgments = 0
	local judgments = {}
	local second = -1
	local max = 0

	for t in ivalues(data) do
		if not judgments[math.floor(t[1])] then judgments[math.floor(t[1])] = {} end
		if second < math.floor(t[1]) then second = math.floor(t[1]) countJudgments = 0 end
		countJudgments = countJudgments + 1
		judgments[math.floor(t[1])][t[3]] = judgments[math.floor(t[1])][t[3]] and judgments[math.floor(t[1])][t[3]] + 1 or 1
		maxJ[pn] = math.max(maxJ[pn],countJudgments)
		max = math.max(max,second)
	end

	local JudgmentColor = {
		"TapNoteScore_Miss",
		"TapNoteScore_W5",
		"TapNoteScore_W4",
		"TapNoteScore_W3",
		"TapNoteScore_W2",
		"TapNoteScore_W1",
		"TapNoteScore_W0"
	}
	local current = 0
	local counter = 0

	maxJ[pn] = math.ceil(maxJ[pn]/2)*2
	MESSAGEMAN:Broadcast("SetJudgeText",{Player=pn})

	local first = math.floor(CalcMinusStepSeconds(pn))
	local trueMax = math.floor(CalcMaxStepSeconds(pn))
	for sec=first, max do
		current = 0
		if judgments[sec] then
			for judge in ivalues(JudgmentColor) do
				if judgments[sec][judge] then
					counter = judgments[sec][judge]
					if lines then
						vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax)*2*graphW, -((current+counter)/maxJ[pn])*graphH, 0}, TapNoteScoreToColor(judge) }
						vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax)*2*graphW, -(current/maxJ[pn])*graphH, 0}, TapNoteScoreToColor(judge) }
					else
						vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax-0.01)*2*graphW, -((current+counter)/maxJ[pn])*graphH, 0}, TapNoteScoreToColor(judge) }
						vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax-0.01)*2*graphW, -(current/maxJ[pn])*graphH, 0}, TapNoteScoreToColor(judge) }
						vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax+0.01)*2*graphW, -(current/maxJ[pn])*graphH, 0}, TapNoteScoreToColor(judge) }
						vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax+0.01)*2*graphW, -((current+counter)/maxJ[pn])*graphH, 0}, TapNoteScoreToColor(judge) }
					end
					current = current + counter
				end
			end
		end
	end
    return vertices,trueMax
end

local function GetVerticesTimingTime(pn)
	local data = offsetInfo[pn]
	local graphH = 68
	local graphW = 192/2
    local vertices = {}
    local lines = isOutFox(20201100)
	local isFA = getenv("SetScoreFA"..pname(pn)) or forceFA(pn)
	local JudgmentNumber = {
		["TapNoteScore_Miss"] = 1,
		["TapNoteScore_W5"] = 2,
		["TapNoteScore_W4"] = 3,
		["TapNoteScore_W3"] = 4,
		["TapNoteScore_W2"] = 5,
		["TapNoteScore_W1"] = 6,
		["TapNoteScore_W0"] = 7
	}

	local timings = {}
	local second = -1
	local countEarly = 0
	local countLate = 0
	local max = 0

	for t in ivalues(data) do
		if t[2] and t[2] ~= "Miss" then
			if type(t[2]) == "string" then t[2] = tonumber(t[2]) end
			if JudgmentNumber[t[3]] <= (isFA and 6 or 5) then
				if not timings[math.floor(t[1])] then timings[math.floor(t[1])] = {} end
				if second < math.floor(t[1]) then second = math.floor(t[1]) countEarly = 0 countLate = 0 end
				if t[2] < 0 then
					countEarly = countEarly + 1
					if not timings[math.floor(t[1])]["Early"] then timings[math.floor(t[1])]["Early"] = {} end
					timings[math.floor(t[1])]["Early"][t[3]] = timings[math.floor(t[1])]["Early"][t[3]] and timings[math.floor(t[1])]["Early"][t[3]] + 1 or 1
					maxEarly[pn] = math.min(maxEarly[pn],t[2])
				elseif t[2] > 0 then
					countLate = countLate + 1
					if not timings[math.floor(t[1])]["Late"] then timings[math.floor(t[1])]["Late"] = {} end
					timings[math.floor(t[1])]["Late"][t[3]] = timings[math.floor(t[1])]["Late"][t[3]] and timings[math.floor(t[1])]["Late"][t[3]] + 1 or 1
					maxLate[pn] = math.max(maxLate[pn],t[2])
				end
				maxT[pn] = math.max(maxT[pn],math.max(countEarly,countLate))
			end
			max = math.max(max,second)
		end
	end

	local JudgmentColor = {
		"TapNoteScore_Miss",
		"TapNoteScore_W5",
		"TapNoteScore_W4",
		"TapNoteScore_W3",
		"TapNoteScore_W2",
		"TapNoteScore_W1"
	}
	local current = 0
	local counterEarly = 0
	local counterLate = 0

	maxT[pn] = math.ceil(maxT[pn]/2)*2
	MESSAGEMAN:Broadcast("SetTimingText",{Player=pn})

	local first = math.floor(CalcMinusStepSeconds(pn))
	local trueMax = math.floor(CalcMaxStepSeconds(pn))
	local add = graphH*0.5
	for sec=first, max do
		counterEarly = 0
		counterLate = 0
		if timings[sec] then
			for i,judge in ipairs(JudgmentColor) do
				if i <= (isFA and 6 or 5) then
					if timings[sec]["Early"] and timings[sec]["Early"][judge] then
						current = timings[sec]["Early"][judge]
						if lines then
							vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax)*2*graphW, -((counterEarly+current)/maxT[pn])*graphH*0.5-graphH*0.5, 0}, TapNoteScoreToColor(judge) }
							vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax)*2*graphW, -(counterEarly/maxT[pn])*graphH*0.5-graphH*0.5, 0}, TapNoteScoreToColor(judge) }
						else
							vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax-0.01)*2*graphW, -((counterEarly+current)/maxT[pn])*graphH*0.5-graphH*0.5, 0}, TapNoteScoreToColor(judge) }
							vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax-0.01)*2*graphW, -(counterEarly/maxT[pn])*graphH*0.5-graphH*0.5, 0}, TapNoteScoreToColor(judge) }
							vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax+0.01)*2*graphW, -(counterEarly/maxT[pn])*graphH*0.5-graphH*0.5, 0}, TapNoteScoreToColor(judge) }
							vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax+0.01)*2*graphW, -((counterEarly+current)/maxT[pn])*graphH*0.5-graphH*0.5, 0}, TapNoteScoreToColor(judge) }
						end
						counterEarly = counterEarly + current
					end
				end
				if i >= (isFA and 1 or 2) then
					if timings[sec]["Late"] and timings[sec]["Late"][judge] then
						current = timings[sec]["Late"][judge]
						if lines then
							vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax)*2*graphW, ((counterLate+current)/maxT[pn])*graphH*0.5-graphH*0.5, 0}, TapNoteScoreToColor(judge) }
							vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax)*2*graphW, (counterLate/maxT[pn])*graphH*0.5-graphH*0.5, 0}, TapNoteScoreToColor(judge) }
						else
							vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax-0.01)*2*graphW, ((counterLate+current)/maxT[pn])*graphH*0.5-graphH*0.5, 0}, TapNoteScoreToColor(judge) }
							vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax-0.01)*2*graphW, (counterLate/maxT[pn])*graphH*0.5-graphH*0.5, 0}, TapNoteScoreToColor(judge) }
							vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax+0.01)*2*graphW, (counterLate/maxT[pn])*graphH*0.5-graphH*0.5, 0}, TapNoteScoreToColor(judge) }
							vertices[#vertices+1] = { {math.min(1,(sec-first)/trueMax+0.01)*2*graphW, ((counterLate+current)/maxT[pn])*graphH*0.5-graphH*0.5, 0}, TapNoteScoreToColor(judge) }
						end
						counterLate = counterLate + current
					end
				end
			end
		end
	end
    return vertices,trueMax
end

local names = {
	"Life Graph",
	"Judgment Scatterplot",
	"Judgment Histogram",
	"Judgment over Time",
	"Timing over Time",
	"Pacemaker Highscore",
	"Pacemaker Target"
}

local function SwitchView(pn)
	local check = view[pn] % maxView[pn]
	c[pn]["Graph"..pname(pn)]:diffusealpha(check == 0 and 1 or 0)
	c[pn]["Dot"..pname(pn)]:diffusealpha(check == 1 and 1 or 0)
	c[pn]["Line"..pname(pn)]:diffusealpha(check == 2 and 1 or 0)
	c[pn]["Judge"..pname(pn)]:diffusealpha(check == 3 and 1 or 0)
	c[pn]["Timing"..pname(pn)]:diffusealpha(check == 4 and 1 or 0)
	c[pn]["Highscore"..pname(pn)]:diffusealpha(check == 5 and 1 or 0)
	c[pn]["Target"..pname(pn)]:diffusealpha(check == 6 and 1 or 0)
	c[pn]["Name"..pname(pn)]:settext(names[check+1])
	tChild["StageAward"..pname(pn)]:diffusealpha(check == 0 and 1 or 0)
	tChild["PeakComboAward"..pname(pn)]:diffusealpha(check == 0 and 1 or 0)
end

local checkUpdate = false
local ctrlHeld = false
local keyboardEnabled = ThemePrefs.Get("KeyboardEnabled")
local holdLeft = false
local holdRight = false

local InputHandler = function(event)
	if keyboardEnabled then
		if event.type == "InputEventType_FirstPress" then
			if string.find(event.DeviceInput.button,"ctrl") and not ctrlHeld then ctrlHeld = true end
		elseif event.type == "InputEventType_Release" then
			if string.find(event.DeviceInput.button,"ctrl") and ctrlHeld then ctrlHeld = false end
		end
	else
		if event.type == "InputEventType_FirstPress" then
			if event.GameButton == "Select" and not ctrlHeld then ctrlHeld = true end
		elseif event.type == "InputEventType_Release" then
			if event.GameButton == "Select" and ctrlHeld then ctrlHeld = false end
		end
	end
	if not event.PlayerNumber or not event.button then return false end
	if not GAMESTATE:IsHumanPlayer(event.PlayerNumber) then return false end
	if offsetInfo == nil or offsetInfo[event.PlayerNumber] == nil or #offsetInfo[event.PlayerNumber] == 0 or not getenv("EvalCombo"..pname(event.PlayerNumber)) then return false end
	if not ctrlHeld and event.type == "InputEventType_FirstPress" then
		if event.GameButton == "MenuLeft" or event.GameButton == "MenuRight" then
			if event.GameButton == "MenuLeft" then
				if holdRight then addOrRemoveFavorite(event.PlayerNumber) elseif not holdLeft then holdLeft = true end
				view[event.PlayerNumber] = view[event.PlayerNumber] - 1
				if view[event.PlayerNumber] % maxView[event.PlayerNumber] == 6 and #target[event.PlayerNumber] == 0 then
					view[event.PlayerNumber] = view[event.PlayerNumber] - 1
				end
				if view[event.PlayerNumber] % maxView[event.PlayerNumber] == 5 and #highscore[event.PlayerNumber] == 0 then
					view[event.PlayerNumber] = view[event.PlayerNumber] - 1
				end
			elseif event.GameButton == "MenuRight" then
				if holdLeft then addOrRemoveFavorite(event.PlayerNumber) elseif not holdRight then holdRight = true end
				view[event.PlayerNumber] = view[event.PlayerNumber] + 1
				if view[event.PlayerNumber] % maxView[event.PlayerNumber] == 5 and #highscore[event.PlayerNumber] == 0 then
					view[event.PlayerNumber] = view[event.PlayerNumber] + 1
				end
				if view[event.PlayerNumber] % maxView[event.PlayerNumber] == 6 and #target[event.PlayerNumber] == 0 then
					view[event.PlayerNumber] = view[event.PlayerNumber] + 1
				end
			end
			SwitchView(event.PlayerNumber)
		elseif event.GameButton == "MenuUp" or event.GameButton == "MenuDown" then
			if event.GameButton == "MenuUp" and judges[event.PlayerNumber] < (isOpenDDR() and 4 or 5) then
				judges[event.PlayerNumber] = judges[event.PlayerNumber] + 1
				checkUpdate = true
			elseif event.GameButton == "MenuDown" and judges[event.PlayerNumber] > 1 then
				judges[event.PlayerNumber] = judges[event.PlayerNumber] - 1
				checkUpdate = true
			end
			if checkUpdate then
				c[event.PlayerNumber]["Dot"..pname(event.PlayerNumber)]:playcommand("Draw")
				c[event.PlayerNumber]["Line"..pname(event.PlayerNumber)]:playcommand("Draw")
				checkUpdate = false
			end
		end
	elseif event.type == "InputEventType_Release" then
		if event.GameButton == "MenuLeft" then if holdLeft then holdLeft = false end end
		if event.GameButton == "MenuRight" then if holdRight then holdRight = false end end
	end
end

local function GraphDisplay(pn)
	local length = TotalPossibleStepSeconds()
	local min = CalcMinusStepSeconds(pn)
	local lastMarvelousSecond = getenv("LastFantastic"..pname(pn)) - min
	local lastPerfectSecond = getenv("LastPerfect"..pname(pn)) - min
	local lastGreatSecond = getenv("LastGreat"..pname(pn)) - min

	local PSS = STATSMAN:GetCurStageStats():GetPlayerStageStats(pn)
	local combo = PSS:GetComboList()
	local trueLast = #combo > 0 and combo[1]["StartSecond"]+combo[1]["SizeSeconds"] or 0
	local maxLast = lastGreatSecond ~= 0 and lastGreatSecond or lastPerfectSecond ~= 0 and lastPerfectSecond or lastMarvelousSecond
	local fix = trueLast < maxLast and trueLast/maxLast or 1
	local lastGreatSecond = lastGreatSecond * fix
	local lastPerfectSecond = lastPerfectSecond * fix
	local lastMarvelousSecond = lastMarvelousSecond * fix

	local display = Def.ActorFrame{
		InitCommand=function(self) c[pn] = self:GetChildren() end,
		OnCommand=function() if enableOffsets and not isVS() then SCREENMAN:GetTopScreen():AddInputCallback(InputHandler) end end,
		OffCommand=function() if enableOffsets and not isVS() then SCREENMAN:GetTopScreen():RemoveInputCallback(InputHandler) end end,
		Def.BitmapText {
			Name = "Name"..pname(pn),
			File = "_v 26px bold white",
			Text = names[1],
			InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):y(-0.5):x(pn == PLAYER_1 and 104 or -104):rotationz(pn == PLAYER_1 and 90 or -90):maxwidth(210):shadowlength(1) end
		}
	}
	local float = getenv("FlareDisplay"..pname(pn))
	local last = 1
	local flareLevel = getenv("Flare"..pname(pn))

	if flareLevel > 0 and getenv("FlareFloat"..pname(pn)) and not GAMESTATE:IsCourseMode() then
		if type(float[#float][2]) ~= 'table' then
			last = #split("|",float[#float][2])
		else
			last = #float[#float][2]
		end
		float[#float][1] = length
		local flareDisplay = Def.ActorFrame{ Name="Graph"..pname(pn) }
		for flare=last,10 do
			for i=1,#float do
				if type(float[i][2]) ~= 'table' then
					float[i][2] = split("|",float[i][2])
				end
			end
			flareDisplay[#flareDisplay+1] = Def.ActorMultiVertex{
				InitCommand=function(self)
					local vertices = GetVertices(float,flare)
					self:SetDrawState({Mode = 'DrawMode_Quads'})
					self:SetVertices(1, vertices)
					self:SetNumVertices(#vertices)
					self:rotationx(180)
					self:x(-96):y(34)
					if flare == 10 then self:rainbow() end
				end
			}
		end
		display[#display+1] = flareDisplay
	else
		if isOutFox() and isMGD(pn) then
			local lives = PSS:GetLifeRecord(length, 192)
			local mod = GetLives(pn)/100
			for i=1,#lives do lives[i]=lives[i]*mod end
			display[#display+1] = Def.ActorMultiVertex{
				Name="Graph"..pname(pn),
				InitCommand=function(self)
					local vertices = GetVerticesOutFox(lives,pn)
					self:SetDrawState({Mode = 'DrawMode_Quads'})
					self:SetVertices(1, vertices)
					self:SetNumVertices(#vertices)
					self:rotationx(180)
					self:x(-96):y(34)
				end
			}
		else
			display[#display+1] = Def.ActorFrame{
				Name="Graph"..pname(pn),
				Def.GraphDisplay {
					InitCommand=function(self) self:Load("GraphDisplay"..pname(pn)) end,
					BeginCommand=function(self)
						local ss = SCREENMAN:GetTopScreen():GetStageStats()
						self:Set( ss, ss:GetPlayerStageStats(pn) ):player( pn )
						if not isOutFox() and isMGD(pn) then
							local lives = GetLives(pn)/100
							self:zoomy(lives):addy(66*(1-lives)/2)
						end
						if not isOutFox() and isVS() then self:MaskDest() end
					end
				},
				Def.ActorFrame {
					Condition=not isSurvival(pn) and flareLevel == 0,
					Def.Sprite {
						Texture = THEME:GetPathB("ScreenEvaluation","underlay/FGC "..pname(pn)),
						Condition=not isVS() and getenv("EvalCombo"..pname(pn)) and not (isOni() and not isLifeline(pn)),
						InitCommand=function(self)
							self:croptop(0.78) if not (PSS:FullComboOfScore('TapNoteScore_W3') and PlayerFullComboed(pn)) then self:cropright(1-(lastGreatSecond/length)) end
						end
					},
					Def.Sprite {
						Texture = THEME:GetPathB("ScreenEvaluation","underlay/FEC "..pname(pn)),
						Condition=not isVS() and getenv("EvalCombo"..pname(pn)) and not (isOni() and not isLifeline(pn)),
						InitCommand=function(self)
							self:croptop(0.78) if not (PSS:FullComboOfScore('TapNoteScore_W2') and PlayerFullComboed(pn)) then self:cropright(1-(lastPerfectSecond/length)) end
						end
					},
					Def.Sprite {
						Texture = THEME:GetPathB("ScreenEvaluation","underlay/FFC "..pname(pn)),
						Condition=not isVS() and getenv("EvalCombo"..pname(pn)) and not (isOni() and not isLifeline(pn)),
						InitCommand=function(self)
							self:croptop(0.78) if not (PSS:FullComboOfScore('TapNoteScore_W1') and PlayerFullComboed(pn)) then self:cropright(1-(lastMarvelousSecond/length)) end
						end
					}
				}
			}
		end
	end
	if enableOffsets and offsetInfo and offsetInfo[pn] and #offsetInfo[pn] > 0 and getenv("EvalCombo"..pname(pn)) then
		display[#display+1] = Def.ActorFrame {
			Name="Dot"..pname(pn),
			InitCommand=function(self) self:diffusealpha(0) end,
			Def.ActorMultiVertex{
				InitCommand=function(self) self:playcommand("Draw") end,
				DrawCommand=function(self)
					local vertices = GetVerticesBackground()
					self:SetDrawState({Mode = 'DrawMode_Quads'})
					self:SetVertices(1, vertices)
					self:SetNumVertices(#vertices)
					self:x(-96):y(34)
				end
			},
			Def.ActorMultiVertex{
				InitCommand=function(self) self:playcommand("Draw") end,
				DrawCommand=function(self)
					local vertices = GetVerticesOffsetDot(pn)
					self:SetDrawState(isOutFox(20201100) and {Mode = 'DrawMode_Lines'} or {Mode = 'DrawMode_Quads'})
					self:SetVertices(1, vertices)
					self:SetNumVertices(#vertices)
					self:x(-96):y(34)
				end
			}
		}
		display[#display+1] = Def.ActorFrame {
			Name="Line"..pname(pn),
			InitCommand=function(self) self:diffusealpha(0) end,
			Def.ActorMultiVertex{
				InitCommand=function(self) self:playcommand("Draw") end,
				DrawCommand=function(self)
					local vertices = GetVerticesBackground(true)
					self:SetDrawState({Mode = 'DrawMode_Quads'})
					self:SetVertices(1, vertices)
					self:SetNumVertices(#vertices)
					self:x(-96):y(34)
				end
			},
			Def.ActorMultiVertex{
				InitCommand=function(self) self:playcommand("Draw") end,
				DrawCommand=function(self)
					local vertices = GetVerticesOffsetLine(pn)
					self:SetDrawState(isOutFox(20201100) and {Mode = 'DrawMode_Lines'} or {Mode = 'DrawMode_Quads'})
					self:SetVertices(1, vertices)
					self:SetNumVertices(#vertices)
					self:x(-96):y(34)
				end
			}
		}
		display[#display+1] = Def.ActorFrame {
			Name="Judge"..pname(pn),
			InitCommand=function(self) self:diffusealpha(0) end,
			Def.BitmapText {
				File = "_v 26px bold white",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(-34):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end,
				SetJudgeTextMessageCommand=function(self,param) if param.Player==pn then self:settext("   "..maxJ[pn].."  ") end end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end,
				SetJudgeTextMessageCommand=function(self,param) if param.Player==pn then self:settext("   "..(maxJ[pn]/2).."  ") end end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "   0  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(34):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.ActorMultiVertex{
				InitCommand=function(self) self:playcommand("Draw") end,
				DrawCommand=function(self)
					local vertices,max = GetVerticesJudgmentTime(pn)
					self:SetDrawState(isOutFox(20201100) and {Mode = 'DrawMode_Lines'} or {Mode = 'DrawMode_Quads'})
					local width = 192/max*1.4
					if isOutFox(20201100) then self:SetLineWidth(width) end
					self:SetVertices(1, vertices)
					self:SetNumVertices(#vertices)
					self:x(-96):y(34):zoomx(0.99):addx(1)
				end
			}
		}
		display[#display+1] = Def.ActorFrame {
			Name="Timing"..pname(pn),
			InitCommand=function(self) self:diffusealpha(0) end,
			Def.BitmapText {
				File = "_v 26px bold white",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(-34):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end,
				SetTimingTextMessageCommand=function(self,param) if param.Player==pn then self:settext("   "..maxT[pn].."  ") end end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(-17):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end,
				SetTimingTextMessageCommand=function(self,param) if param.Player==pn then self:settext("   "..(maxT[pn]/2).."  ") end end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "   0  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(17):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end,
				SetTimingTextMessageCommand=function(self,param) if param.Player==pn then self:settext("   "..(maxT[pn]/2).."  ") end end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(34):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end,
				SetTimingTextMessageCommand=function(self,param) if param.Player==pn then self:settext("   "..maxT[pn].."  ") end end
			},
			--[[
			Def.BitmapText {
				File = "_v 26px bold white",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and 96 or -96):y(-28):halign(pn == PLAYER_1 and 1 or 0):draworder(10):shadowlength(1) end,
				SetTimingTextMessageCommand=function(self,param) if param.Player==pn then self:settext(string.format("%0.3f",maxEarly[pn])) end end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and 96 or -96):y(28):halign(pn == PLAYER_1 and 1 or 0):draworder(10):shadowlength(1) end,
				SetTimingTextMessageCommand=function(self,param) if param.Player==pn then self:settext(string.format("%0.3f",maxLate[pn])) end end
			},
			]]--
			Def.ActorFrame {
				Def.ActorMultiVertex{
					InitCommand=function(self) self:playcommand("Draw") end,
					DrawCommand=function(self)
						local vertices = GetVerticesBackground()
						self:SetDrawState({Mode = 'DrawMode_Quads'})
						self:SetVertices(1, vertices)
						self:SetNumVertices(#vertices)
						self:x(-96):y(34)
					end
				},
				Def.ActorMultiVertex{
					InitCommand=function(self) self:playcommand("Draw") end,
					DrawCommand=function(self)
						local vertices,max = GetVerticesTimingTime(pn)
						self:SetDrawState(isOutFox(20201100) and {Mode = 'DrawMode_Lines'} or {Mode = 'DrawMode_Quads'})
						local width = 192/max*1.4
						if isOutFox(20201100) then self:SetLineWidth(width) end
						self:SetVertices(1, vertices)
						self:SetNumVertices(#vertices)
						self:x(-96):y(34):zoomx(0.99):addx(1)
					end
				}
			}
		}
		display[#display+1] = Def.ActorFrame {
			Name="Highscore"..pname(pn),
			InitCommand=function(self) self:diffusealpha(0) end,
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  +"..(Hmul[pn]*4).."  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(-34):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  +"..(Hmul[pn]*3).."  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(-25.5):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  +"..(Hmul[pn]*2).."  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(-17):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  +"..(Hmul[pn]*1).."  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(-8.5):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  0  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  -"..(Hmul[pn]*1).."  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(8.5):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  -"..(Hmul[pn]*2).."  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(17):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  -"..(Hmul[pn]*3).."  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(25.5):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  -"..(Hmul[pn]*4).."  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(34):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.ActorMultiVertex{
				InitCommand=function(self) self:playcommand("Draw") end,
				DrawCommand=function(self)
					local vertices = GetVerticesBackground()
					self:SetDrawState({Mode = 'DrawMode_Quads'})
					self:SetVertices(1, vertices)
					self:SetNumVertices(#vertices)
					self:x(-96):y(34)
				end
			},
			Def.ActorMultiVertex{
				InitCommand=function(self) self:playcommand("Draw") end,
				DrawCommand=function(self)
					local vertices = GetVerticesPacemakerDot(false,pn)
					self:SetDrawState(isOutFox(20201100) and {Mode = 'DrawMode_Lines'} or {Mode = 'DrawMode_Quads'})
					self:SetVertices(1, vertices)
					self:SetNumVertices(#vertices)
					self:x(-96):y(34)
				end
			}
		}
		display[#display+1] = Def.ActorFrame {
			Name="Target"..pname(pn),
			InitCommand=function(self) self:diffusealpha(0) end,
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  +"..(Tmul[pn]*4).."  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(-34):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  +"..(Tmul[pn]*3).."  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(-25.5):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  +"..(Tmul[pn]*2).."  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(-17):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  +"..(Tmul[pn]*1).."  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(-8.5):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  0  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  -"..(Tmul[pn]*1).."  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(8.5):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  -"..(Tmul[pn]*2).."  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(17):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  -"..(Tmul[pn]*3).."  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(25.5):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.BitmapText {
				File = "_v 26px bold white",
				Text = "  -"..(Tmul[pn]*4).."  ",
				InitCommand=function(self) self:zoom(0.33*WideScreenDiff()):x(pn == PLAYER_1 and -96 or 96):y(34):halign(pn == PLAYER_1 and 1 or 0):shadowlength(1) end
			},
			Def.ActorMultiVertex{
				InitCommand=function(self) self:playcommand("Draw") end,
				DrawCommand=function(self)
					local vertices = GetVerticesBackground()
					self:SetDrawState({Mode = 'DrawMode_Quads'})
					self:SetVertices(1, vertices)
					self:SetNumVertices(#vertices)
					self:x(-96):y(34)
				end
			},
			Def.ActorMultiVertex{
				InitCommand=function(self) self:playcommand("Draw") end,
				DrawCommand=function(self)
					local vertices = GetVerticesPacemakerDot(true,pn)
					self:SetDrawState(isOutFox(20201100) and {Mode = 'DrawMode_Lines'} or {Mode = 'DrawMode_Quads'})
					self:SetVertices(1, vertices)
					self:SetNumVertices(#vertices)
					self:x(-96):y(34)
				end
			}
		}
	end

	return Def.ActorFrame {
		Def.ActorFrame {
			Condition=not isOutFox() and isVS(),
			Def.Quad{
				OnCommand=function(self) self:valign(0):zoomto(194,SCREEN_WIDTH):MaskSource(false):y(34) end
			},
			Def.Quad{
				OnCommand=function(self) self:valign(1):zoomto(194,SCREEN_WIDTH):MaskSource(false):y(-34) end
			}
		},
		display
	}
end

if ShowStandardDecoration("GraphDisplay") then
	for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
		if GAMESTATE:IsPlayerEnabled(pn) then
			t[#t+1] = GraphDisplay(pn) .. {
				InitCommand=function(self)
					self:name("GraphDisplay"..pname(pn))
					ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
				end
			}
		end
	end
end

local function ComboGraph( pn )
	return Def.ActorFrame {
		Def.ComboGraph {
			InitCommand=function(self) self:Load("ComboGraph"..pname(pn)) end,
			BeginCommand=function(self)
				local ss = SCREENMAN:GetTopScreen():GetStageStats()
				self:Set( ss, ss:GetPlayerStageStats(pn) ):player( pn )
			end
		}
	}
end

if ShowStandardDecoration("ComboGraph") then
	for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
		if GAMESTATE:IsPlayerEnabled(pn) then
			t[#t+1] = ComboGraph(pn) .. {
				InitCommand=function(self)
					self:name("ComboGraph"..pname(pn))
					ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
				end
			}
		end
	end
end

local function StageAward( pn )
	return loadfile(THEME:GetPathG("ScreenEvaluation", "StageAward"))(pn)..{
		InitCommand=function(self) self:player(pn):name("StageAward"..pname(pn)) end
	}
end

if ShowStandardDecoration("StageAward") then
	for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
		if GAMESTATE:IsPlayerEnabled(pn) then
			t[#t+1] = StageAward(pn) .. {
				InitCommand=function(self)
					self:name("StageAward"..pname(pn))
					ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
				end
			}
		end
	end
end

local function PeakComboAward( pn )
	return loadfile( THEME:GetPathG(Var "LoadingScreen", "PeakComboAward"))(pn) .. {
		InitCommand=function(self) self:player(pn):name("PeakComboAward"..pname(pn)) end
	}
end

if ShowStandardDecoration("PeakComboAward") then
	for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
		if GAMESTATE:IsPlayerEnabled(pn) then
			t[#t+1] = PeakComboAward(pn) .. {
				InitCommand=function(self)
					self:name("PeakComboAward"..pname(pn))
					ActorUtil.LoadAllCommandsAndSetXY(self,Var "LoadingScreen")
				end
			}
		end
	end
end

return t