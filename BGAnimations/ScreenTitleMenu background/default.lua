if isEtterna("0.55") then
	if "d3d" == string.lower(split(',',PREFSMAN:GetPreference('VideoRenderers'))[1]) then
		SCREENMAN:SystemMessage("Please switch your VideoRenderer!\nD3D can cause graphical bugs!!")
	end
end
if isEtterna("0.60") and PREFSMAN:GetPreference("AutoConnectMultiplayer") == 1 then
	PREFSMAN:SetPreference("AutoConnectMultiplayer", 0)
	GAMEMAN:SetGame(GAMESTATE:GetCurrentGame():GetName(),THEME:GetCurThemeName())
else
	if not KeysChecked and ThemePrefs.Get("KeyboardEnabled") and FILEMAN:DoesFileExist("Save/Keymaps.ini") then
		local keys = IniFile.ReadFile("Save/Keymaps.ini")
		local altAvailable = {true,true}
		local ctrlAvailable = {true,true}
		local shiftAvailable = {true,true}
		if keys and keys[GAMESTATE:GetCurrentGame():GetName()] then
			for key, value in pairs(keys[GAMESTATE:GetCurrentGame():GetName()]) do
				if string.find(value,"alt") then if string.find(value,"left") then altAvailable[1] = false else altAvailable[2] = false end end
				if string.find(value,"ctrl") then if string.find(value,"left") then ctrlAvailable[1] = false else ctrlAvailable[2] = false end end
				if string.find(value,"shift") then if string.find(value,"left") then shiftAvailable[1] = false else shiftAvailable[2] = false end end
			end
			KeysChecked = true
		end

		local err = ""
		if not altAvailable[1] then err = addToOutput(err,"LEFT ALT"," & ") end
		if not altAvailable[2] then err = addToOutput(err,"RIGHT ALT"," & ") end
		if not ctrlAvailable[1] then err = addToOutput(err,"LEFT CTRL"," & ") end
		if not ctrlAvailable[2] then err = addToOutput(err,"RIGHT CTRL"," & ") end
		if not shiftAvailable[1] then err = addToOutput(err,"LEFT SHIFT"," & ") end
		if not shiftAvailable[2] then err = addToOutput(err,"RIGHT SHIFT"," & ") end
		if err ~= "" then
			SCREENMAN:SystemMessage("These keys have been mapped elsewhere: "..err.."\nPlease check the \"Config Key/Joy Mappings\" options or the \"Save\\Keymaps.ini\" file!")
		end
	end
end
if isEtterna("0.55") and UsesStepCache() and ThemePrefs.Get("UseStepCacheQuickload") then QuickLoadStepCache() end

local versions = {
	["Etterna"]					= "etterna",
	["StepMania - Etterna"]		= "etterna",
	["ITGmania"]				= "itgmania",
	["OpenDDR"]					= "openddr",
	["OutFox"]					= "outfox",
	["StepMania"]				= isLTEKStepMania() and "ltek" or tonumber(split("-",ProductVersion())[1]) == 5.3 and "oldfox" or "stepmania",
	["StepManiaY"]				= "smy"
}

local groups = SONGMAN:GetSongGroupNames()
local ITG3ADDONS, ITG3UNLOCKS, REBIRTH, REBIRTHPLUS, REBIRTHTWO = false, false, false, false, false
setenv("RotationCheck",false)
setenv("USBCheck",false)
setenv("isVS",false)
setenv("Workout",false)
ResetData()

for group in ivalues(groups) do
	if string.find(group,"In The Groove 3 Unlocks",1,true) then
		ITG3UNLOCKS = true
	elseif string.find(group,"In The Groove 3 +",1,true) then
		ITG3ADDONS = true
	elseif string.find(group,"In The Groove Rebirth 2",1,true) then
		REBIRTHTWO = true
	elseif string.find(group,"In The Groove Rebirth +",1,true) then
		REBIRTHPLUS = true
	elseif string.find(group,"In The Groove Rebirth",1,true) then
		REBIRTH = true
	end
end

local function sortArray(array)
	local check = {}
	local output = {}
	if array ~= "" then
		for _,v in ipairs(split("|",array)) do
			if not check[v] then
				output[#output+1] = v
				check[v] = true
			end
		end
	end
	return output
end

local GrooveStats = isITGmania() and RequestResponseActor()..{
	SendRequestCommand=function(self)
		if GS.IsConnected then MESSAGEMAN:Broadcast("GrooveStatsUpdate") return end
		if ThemePrefs.Get("EnableGrooveStats") then
			GS.GetScores = false
			GS.Leaderboard = false
			GS.AutoSubmit = false
			self:playcommand("MakeGrooveStatsRequest", {
				endpoint="?action=newSession&chartHashVersion=3",
				method="GET",
				timeout=10,
				callback=NewSessionRequestProcessor
			})
		end
	end
} or Def.ActorFrame{
	RequestResponseActor_SM("PingLauncher", 5)..{
		InitCommand=function(self)
			if ThemePrefs.Get("EnableGrooveStats") and not isITGmania() then
				GS.Launcher = false
				MESSAGEMAN:Broadcast("PingLauncher", {
					data={action="ping", protocol=1},
					callback=function(res)
						if res == nil then return end
						GS.Launcher = true
						MESSAGEMAN:Broadcast("NewSessionRequest")
					end
				})
			end
		end
	},
	RequestResponseActor_SM("NewSession", 10)..{
		NewSessionRequestMessageCommand=function(self)
			if GS.IsConnected then MESSAGEMAN:Broadcast("GrooveStatsUpdate") return end
			if ThemePrefs.Get("EnableGrooveStats") and GS.Launcher then
				GS.GetScores = false
				GS.Leaderboard = false
				GS.AutoSubmit = false
				MESSAGEMAN:Broadcast("NewSession", {
					data={action="groovestats/new-session", ChartHashVersion=3},
					callback=NewSessionRequestProcessor_SM
				})
			end
		end
	}
}

local function adjust()
	if isStepManiaY() then
		return 45
	elseif isITGmania() then
		return 50
	else
		return 60
	end
end

return Def.ActorFrame{
	OnCommand=function(self)
		if isOutFox(20200500) then
			GAMESTATE:UpdateDiscordGameMode(GAMESTATE:GetCurrentGame():GetName())
			GAMESTATE:UpdateDiscordScreenInfo("Title Menu","",1)
		end
	end,
	OffCommand=function(self) if isTopScreen('ScreenTitleJoin') then SOUND:StopMusic() end end,
	Def.Sprite {
		Texture = THEME:GetPathB("ScreenSelectMusic","background/CJ126 "..(isFinal() and "Final" or "Normal")),
		InitCommand=function(self) self:FullScreen():diffusealpha(0) end,
		OnCommand=function(self) self:linear(1.5):diffusealpha(1) end
	},
	Def.Sprite {
		Texture = "_lower",
		InitCommand=function(self) self:Center():blend(Blend.Add):zoomtowidth(SCREEN_WIDTH) end,
		OnCommand=function(self) self:queuecommand("Anim") end,
		AnimCommand=function(self) self:croptop(-0.8):cropbottom(1):fadebottom(0.45):fadetop(0.45):linear(3):croptop(1):cropbottom(-0.8):sleep(1):queuecommand("Anim") end
	},
	Def.Sprite {
		Texture = "_upper",
		InitCommand=function(self) self:Center():blend(Blend.Add):zoomtowidth(SCREEN_WIDTH) end,
		OnCommand=function(self) self:queuecommand("Anim") end,
		AnimCommand=function(self) self:croptop(-0.8):cropbottom(1):fadebottom(0.45):fadetop(0.45):linear(3):croptop(1):cropbottom(-0.8):sleep(1):queuecommand("Anim") end
	},
	Def.Sprite {
		Texture = "_lower",
		InitCommand=function(self) self:Center():blend(Blend.Add):zoomtowidth(SCREEN_WIDTH) end,
		OnCommand=function(self) self:queuecommand("Anim") end,
		AnimCommand=function(self) self:croptop(-0.8):cropbottom(1):fadebottom(0.45):fadetop(0.45):linear(3):croptop(1):cropbottom(-0.8):sleep(1):queuecommand("Anim") end
	},
	Def.Sprite {
		Texture = "_upper",
		InitCommand=function(self) self:Center():blend(Blend.Add):zoomtowidth(SCREEN_WIDTH) end,
		OnCommand=function(self) self:queuecommand("Anim") end,
		AnimCommand=function(self) self:croptop(-0.8):cropbottom(1):fadebottom(0.45):fadetop(0.45):linear(3):croptop(1):cropbottom(-0.8):sleep(1):queuecommand("Anim") end
	},

	Def.Sprite {
		Texture = "_topright",
		InitCommand=function(self) self:blend(Blend.Add):FullScreen() end,
		OnCommand=function(self) self:queuecommand("Anim") end,
		AnimCommand=function(self) self:diffusealpha(1):sleep(0.3):diffusealpha(1):croptop(-0.8):cropbottom(1):fadebottom(0.45):fadetop(0.45):sleep(0.5):diffusealpha(1):linear(3):croptop(1):cropbottom(-0.8):sleep(0.3):queuecommand("Anim") end
	},
	Def.Sprite {
		Texture = "_center",
		InitCommand=function(self) self:blend(Blend.Add):FullScreen() end,
		OnCommand=function(self) self:queuecommand("Anim") end,
		AnimCommand=function(self) self:diffusealpha(1):sleep(0.3):diffusealpha(1):croptop(-0.8):cropbottom(1):fadebottom(0.45):fadetop(0.45):sleep(0.8):diffusealpha(1.5):linear(3):croptop(1):cropbottom(-0.8):sleep(0.3):queuecommand("Anim") end
	},
	Def.Sprite {
		Texture = "_2top",
		InitCommand=function(self) self:blend(Blend.Add):FullScreen() end,
		OnCommand=function(self) self:queuecommand("Anim") end,
		AnimCommand=function(self) self:cropright(-0.8):cropleft(1):fadeleft(0.45):faderight(0.45):sleep(0.1):diffusealpha(1):linear(3):cropright(1):cropleft(-0.8):sleep(0.25):queuecommand("Anim") end
	},
	Def.Sprite {
		Texture = "_left",
		InitCommand=function(self) self:blend(Blend.Add):FullScreen() end,
		OnCommand=function(self) self:queuecommand("Anim") end,
		AnimCommand=function(self) self:cropright(-0.8):cropleft(1):fadeleft(0.45):faderight(0.45):sleep(0.4):diffusealpha(1):linear(3):cropright(1):cropleft(-0.8):sleep(0.2):queuecommand("Anim") end
	},
	Def.Sprite {
		Texture = "_right",
		InitCommand=function(self) self:blend(Blend.Add):FullScreen() end,
		OnCommand=function(self) self:queuecommand("Anim") end,
		AnimCommand=function(self) self:cropleft(-0.8):cropright(1):faderight(0.45):fadeleft(0.45):sleep(0.2):diffusealpha(1):linear(3):cropleft(1):cropright(-0.8):sleep(0.5):queuecommand("Anim") end
	},
	Def.Sprite {
		Texture = "_2center",
		InitCommand=function(self) self:blend(Blend.Add):FullScreen() end,
		OnCommand=function(self) self:queuecommand("Anim") end,
		AnimCommand=function(self) self:cropright(-0.8):cropleft(1):fadeleft(0.45):faderight(0.45):sleep(0.4):diffusealpha(1):linear(3):cropright(1):cropleft(-0.8):sleep(0.2):queuecommand("Anim") end
	},
	Def.ActorFrame{
		InitCommand=function(self) self:CenterX():y(SCREEN_CENTER_Y-10):zoom(WideScreenDiff()) end,
		OnCommand=function(self) if IsHome() and isScreenTitle() then self:CenterX():sleep(0.6):x(SCREEN_CENTER_X-(142/3)*(WideScreenDiff_(16/10))) end end,
		SetCommand=function(self) if IsHome() and isScreenTitle() then self:x(SCREEN_CENTER_X-(142/3)*WideScreenDiff()) else self:CenterX() end end,
		ZoomCommand=function(self) if IsHome() and isScreenTitle() then self:zoom(WideScreenDiff_(16/10)) else self:zoom(WideScreenDiff()) end end,
		ScreenChangedMessageCommand=function(self) self:playcommand("Set"):playcommand("Zoom") end,
		Def.ActorFrame{
			Name="LogoFrame",
			Def.Sprite {
				Texture = "glow "..(isFinal() and "final" or "normal"),
				InitCommand=function(self) self:blend(Blend.Add):zoom(0) end,
				OnCommand=function(self) self:sleep(0.1):bounceend(0.4):zoom(1):diffuseshift():effectcolor1(color("#FFFFFFFF")):effectcolor2(color("#FFFFFF00")):effectperiod(5):effectoffset(0.3) end
			},
			Def.Sprite {
				Texture = "newlogo "..(isFinal() and "final" or "normal"),
				InitCommand=function(self) self:zoom(0) end,
				OnCommand=function(self) self:sleep(0.1):bounceend(0.4):zoom(1) end
			},
			Def.ActorFrame{
				Name="LightsFrame",
				Def.Sprite {
					Texture = "light "..(isFinal() and "final" or "normal"),
					InitCommand=function(self) self:zoom(1):blend(Blend.Add) end,
					OnCommand=function(self) self:queuecommand("Diffuse") end,
					DiffuseCommand=function(self) self:diffusealpha(0):sleep(2):linear(0.3):diffusealpha(1):sleep(0.05):linear(0.5):diffusealpha(0):queuecommand("Diffuse") end
				},
				Def.Sprite {
					Texture = "light "..(isFinal() and "final" or "normal"),
					InitCommand=function(self) self:zoom(1):blend(Blend.Add):diffusealpha(0) end,
					GoodEndingMessageCommand=function(self) self:stoptweening():diffuse(color("#ffc600")):linear(0.3):diffusealpha(1):sleep(0.25):linear(1):diffusealpha(0) end
				},
				Def.Sprite {
					Texture = "light "..(isFinal() and "final" or "normal"),
					InitCommand=function(self) self:zoom(1):blend(Blend.Add):diffusealpha(0) end,
					GoodEndingMessageCommand=function(self) self:stoptweening():diffuse(color("#ffc600")):linear(0.3):diffusealpha(1):sleep(0.25):linear(1):diffusealpha(0) end
				}
			}
		},
		Def.Sprite {
			Texture = "encore "..(isFinal() and "final" or "normal"),
			InitCommand=function(self) self:x(103):y(isFinal() and 115 or 105) end,
			OnCommand=function(self) self:cropright(1.3):sleep(0.7):linear(1):cropright(-0.3) end
		},
		Def.Sprite {
			Texture = "encore glow "..(isFinal() and "final" or "normal"),
			InitCommand=function(self) self:x(103):y(isFinal() and 115 or 105) end,
			OnCommand=function(self) self:cropleft(-0.3):cropright(1):faderight(0.1):fadeleft(0.1):sleep(0.7):linear(1):cropleft(1):cropright(-0.3) end
		}
	},
	Def.ActorFrame{
		Def.Sprite {
			Texture = "../_overlay/addons",
			InitCommand=function(self) self:x(SCREEN_RIGHT):y(SCREEN_CENTER_Y+adjust()+27.5*0*WideScreenDiff()):zoom(0.65*WideScreenDiff()):addy((IsHome() and isScreenTitle()) and -200 or 0) end,
			OnCommand=function(self) self:horizalign(right):addx(200):sleep(0.9):decelerate(0.25):addx(-200):playcommand("Fade") end,
			FadeCommand=function(self) self:glow(1,1,1,0):sleep(2):linear(0.3):glow(1,1,1,0.25):sleep(0.05):glow(1,1,1,0):sleep(1):queuecommand("Fade") end,
			ScreenChangedMessageCommand=function(self) self:stoptweening():playcommand("Init"):playcommand("On") end,
			Condition=ITG3ADDONS and isFinal()
		},
		Def.Sprite {
			Texture = "../_overlay/joinin",
			InitCommand=function(self) self:x(SCREEN_RIGHT+20*WideScreenDiff()):y(SCREEN_CENTER_Y+adjust()+27.5*0*WideScreenDiff()):zoom(0.475*WideScreenDiff()):addy((IsHome() and isScreenTitle()) and -200 or 0) end,
			OnCommand=function(self) self:horizalign(right):addx(200):sleep(0.9):decelerate(0.25):addx(-200):playcommand("Fade") end,
			FadeCommand=function(self) self:glow(1,1,1,0):sleep(2):linear(0.3):glow(1,1,1,0.25):sleep(0.05):glow(1,1,1,0):sleep(1):queuecommand("Fade") end,
			ScreenChangedMessageCommand=function(self) self:stoptweening():playcommand("Init"):playcommand("On") end,
			Condition=ITG3ADDONS and not isFinal()
		},
		Def.BitmapText {
			File = "_v profile",
			InitCommand=function(self) self:settext("ITG3 ADDONS"):shadowlength(1):x(SCREEN_RIGHT-106*WideScreenDiff()):y(SCREEN_CENTER_Y+adjust()+27.5*0*WideScreenDiff()):addy((IsHome() and isScreenTitle()) and -200 or 0) end,
			OnCommand=function(self) self:horizalign(left):addx(200):sleep(0.9):decelerate(0.25):addx(-200):zoom(0.7*WideScreenDiff()) end,
			ScreenChangedMessageCommand=function(self) self:stoptweening():playcommand("Init"):playcommand("On") end,
			Condition=ITG3ADDONS and not isFinal()
		},
		Def.Sprite {
			Texture = "../_overlay/unlocks",
			InitCommand=function(self) self:x(SCREEN_RIGHT):y(SCREEN_CENTER_Y+adjust()+27.5*1*WideScreenDiff()):zoom(0.65*WideScreenDiff()):addy((IsHome() and isScreenTitle()) and -200 or 0) end,
			OnCommand=function(self) self:horizalign(right):addx(200):sleep(0.9):decelerate(0.25):addx(-200):playcommand("Fade") end,
			FadeCommand=function(self) self:glow(1,1,1,0):sleep(2):linear(0.3):glow(1,1,1,0.25):sleep(0.05):glow(1,1,1,0):sleep(1):queuecommand("Fade") end,
			ScreenChangedMessageCommand=function(self) self:stoptweening():playcommand("Init"):playcommand("On") end,
			Condition=ITG3UNLOCKS and isFinal()
		},
		Def.Sprite {
			Texture = "../_overlay/joinin",
			InitCommand=function(self) self:x(SCREEN_RIGHT+20*WideScreenDiff()):y(SCREEN_CENTER_Y+adjust()+27.5*1*WideScreenDiff()):zoom(0.475*WideScreenDiff()):addy((IsHome() and isScreenTitle()) and -200 or 0) end,
			OnCommand=function(self) self:horizalign(right):addx(200):sleep(0.9):decelerate(0.25):addx(-200):playcommand("Fade") end,
			FadeCommand=function(self) self:glow(1,1,1,0):sleep(2):linear(0.3):glow(1,1,1,0.25):sleep(0.05):glow(1,1,1,0):sleep(1):queuecommand("Fade") end,
			ScreenChangedMessageCommand=function(self) self:stoptweening():playcommand("Init"):playcommand("On") end,
			Condition=ITG3UNLOCKS and not isFinal()
		},
		Def.BitmapText {
			File = "_v profile",
			InitCommand=function(self) self:settext("ITG3 UNLOCKS"):shadowlength(1):x(SCREEN_RIGHT-106*WideScreenDiff()):y(SCREEN_CENTER_Y+adjust()+27.5*1*WideScreenDiff()):addy((IsHome() and isScreenTitle()) and -200 or 0) end,
			OnCommand=function(self) self:horizalign(left):addx(200):sleep(0.9):decelerate(0.25):addx(-200):zoom(0.7*WideScreenDiff()) end,
			ScreenChangedMessageCommand=function(self) self:stoptweening():playcommand("Init"):playcommand("On") end,
			Condition=ITG3UNLOCKS and not isFinal()
		},
		Def.Sprite {
			Texture = "../_overlay/rebirth1",
			InitCommand=function(self) self:x(SCREEN_RIGHT):y(SCREEN_CENTER_Y+adjust()+27.5*2*WideScreenDiff()):zoom(0.65*WideScreenDiff()):addy((IsHome() and isScreenTitle()) and -200 or 0) end,
			OnCommand=function(self) self:horizalign(right):addx(200):sleep(0.9):decelerate(0.25):addx(-200):playcommand("Fade") end,
			FadeCommand=function(self) self:glow(1,1,1,0):sleep(2):linear(0.3):glow(1,1,1,0.25):sleep(0.05):glow(1,1,1,0):sleep(1):queuecommand("Fade") end,
			ScreenChangedMessageCommand=function(self) self:stoptweening():playcommand("Init"):playcommand("On") end,
			Condition=REBIRTH and isFinal()
		},
		Def.Sprite {
			Texture = "../_overlay/joinin",
			InitCommand=function(self) self:x(SCREEN_RIGHT+20*WideScreenDiff()):y(SCREEN_CENTER_Y+adjust()+27.5*2*WideScreenDiff()):zoom(0.475*WideScreenDiff()):addy((IsHome() and isScreenTitle()) and -200 or 0) end,
			OnCommand=function(self) self:horizalign(right):addx(200):sleep(0.9):decelerate(0.25):addx(-200):playcommand("Fade") end,
			FadeCommand=function(self) self:glow(1,1,1,0):sleep(2):linear(0.3):glow(1,1,1,0.25):sleep(0.05):glow(1,1,1,0):sleep(1):queuecommand("Fade") end,
			ScreenChangedMessageCommand=function(self) self:stoptweening():playcommand("Init"):playcommand("On") end,
			Condition=REBIRTH and not isFinal()
		},
		Def.BitmapText {
			File = "_v profile",
			InitCommand=function(self) self:settext("REBIRTH"):shadowlength(1):x(SCREEN_RIGHT-106*WideScreenDiff()):y(SCREEN_CENTER_Y+adjust()+27.5*2*WideScreenDiff()):addy((IsHome() and isScreenTitle()) and -200 or 0) end,
			OnCommand=function(self) self:horizalign(left):addx(200):sleep(0.9):decelerate(0.25):addx(-200):zoom(0.7*WideScreenDiff()) end,
			ScreenChangedMessageCommand=function(self) self:stoptweening():playcommand("Init"):playcommand("On") end,
			Condition=REBIRTH and not isFinal()
		},
		Def.Sprite {
			Texture = "../_overlay/rebirth+",
			InitCommand=function(self) self:x(SCREEN_RIGHT):y(SCREEN_CENTER_Y+adjust()+27.5*3*WideScreenDiff()):zoom(0.65*WideScreenDiff()):addy((IsHome() and isScreenTitle()) and -200 or 0) end,
			OnCommand=function(self) self:horizalign(right):addx(200):sleep(0.9):decelerate(0.25):addx(-200):playcommand("Fade") end,
			FadeCommand=function(self) self:glow(1,1,1,0):sleep(2):linear(0.3):glow(1,1,1,0.25):sleep(0.05):glow(1,1,1,0):sleep(1):queuecommand("Fade") end,
			ScreenChangedMessageCommand=function(self) self:stoptweening():playcommand("Init"):playcommand("On") end,
			Condition=REBIRTHPLUS and isFinal()
		},
		Def.Sprite {
			Texture = "../_overlay/joinin",
			InitCommand=function(self) self:x(SCREEN_RIGHT+20*WideScreenDiff()):y(SCREEN_CENTER_Y+adjust()+27.5*3*WideScreenDiff()):zoom(0.475*WideScreenDiff()):addy((IsHome() and isScreenTitle()) and -200 or 0) end,
			OnCommand=function(self) self:horizalign(right):addx(200):sleep(0.9):decelerate(0.25):addx(-200):playcommand("Fade") end,
			FadeCommand=function(self) self:glow(1,1,1,0):sleep(2):linear(0.3):glow(1,1,1,0.25):sleep(0.05):glow(1,1,1,0):sleep(1):queuecommand("Fade") end,
			ScreenChangedMessageCommand=function(self) self:stoptweening():playcommand("Init"):playcommand("On") end,
			Condition=REBIRTHPLUS and not isFinal()
		},
		Def.BitmapText {
			File = "_v profile",
			InitCommand=function(self) self:settext("REBIRTH +"):shadowlength(1):x(SCREEN_RIGHT-106*WideScreenDiff()):y(SCREEN_CENTER_Y+adjust()+27.5*3*WideScreenDiff()):addy((IsHome() and isScreenTitle()) and -200 or 0) end,
			OnCommand=function(self) self:horizalign(left):addx(200):sleep(0.9):decelerate(0.25):addx(-200):zoom(0.7*WideScreenDiff()) end,
			ScreenChangedMessageCommand=function(self) self:stoptweening():playcommand("Init"):playcommand("On") end,
			Condition=REBIRTHPLUS and not isFinal()
		},
		Def.Sprite {
			Texture = "../_overlay/rebirth2",
			InitCommand=function(self) self:x(SCREEN_RIGHT):y(SCREEN_CENTER_Y+adjust()+27.5*4*WideScreenDiff()):zoom(0.65*WideScreenDiff()):addy((IsHome() and isScreenTitle()) and -200 or 0) end,
			OnCommand=function(self) self:horizalign(right):addx(200):sleep(0.9):decelerate(0.25):addx(-200):playcommand("Fade") end,
			FadeCommand=function(self) self:glow(1,1,1,0):sleep(2):linear(0.3):glow(1,1,1,0.25):sleep(0.05):glow(1,1,1,0):sleep(1):queuecommand("Fade") end,
			ScreenChangedMessageCommand=function(self) self:stoptweening():playcommand("Init"):playcommand("On") end,
			Condition=REBIRTHTWO and isFinal()
		},
		Def.Sprite {
			Texture = "../_overlay/joinin",
			InitCommand=function(self) self:x(SCREEN_RIGHT+20*WideScreenDiff()):y(SCREEN_CENTER_Y+adjust()+27.5*4*WideScreenDiff()):zoom(0.475*WideScreenDiff()):addy((IsHome() and isScreenTitle()) and -200 or 0) end,
			OnCommand=function(self) self:horizalign(right):addx(200):sleep(0.9):decelerate(0.25):addx(-200):playcommand("Fade") end,
			FadeCommand=function(self) self:glow(1,1,1,0):sleep(2):linear(0.3):glow(1,1,1,0.25):sleep(0.05):glow(1,1,1,0):sleep(1):queuecommand("Fade") end,
			ScreenChangedMessageCommand=function(self) self:stoptweening():playcommand("Init"):playcommand("On") end,
			Condition=REBIRTHTWO and not isFinal()
		},
		Def.BitmapText {
			File = "_v profile",
			InitCommand=function(self) self:settext("REBIRTH 2"):shadowlength(1):x(SCREEN_RIGHT-106*WideScreenDiff()):y(SCREEN_CENTER_Y+adjust()+27.5*4*WideScreenDiff()):addy((IsHome() and isScreenTitle()) and -200 or 0) end,
			OnCommand=function(self) self:horizalign(left):addx(200):sleep(0.9):decelerate(0.25):addx(-200):zoom(0.7*WideScreenDiff()) end,
			ScreenChangedMessageCommand=function(self) self:stoptweening():playcommand("Init"):playcommand("On") end,
			Condition=REBIRTHTWO and not isFinal()
		}
	},
	Def.ActorFrame{
		Def.Sprite {
			Texture = "_lside",
			Condition=not isFinal(),
			InitCommand=function(self) self:x(SCREEN_LEFT):y(SCREEN_BOTTOM+100*WideScreenDiff()):zoom(WideScreenDiff()):halign(0):valign(1) end,
			OnCommand=function(self) self:decelerate(0.4):y(SCREEN_BOTTOM) end,
			OffCommand=function(self) self:accelerate(0.5):addy(100) end
		},
		Def.Sprite {
			Texture = "width",
			Condition=not isFinal(),
			InitCommand=function(self) self:x(SCREEN_LEFT+48*WideScreenDiff()):y(SCREEN_BOTTOM+100*WideScreenDiff()):zoom(WideScreenDiff()):halign(0):valign(1):zoomtowidth(SCREEN_WIDTH-96*WideScreenDiff()) end,
			OnCommand=function(self) self:decelerate(0.4):y(SCREEN_BOTTOM) end,
			OffCommand=function(self) self:accelerate(0.5):addy(100) end
		},
		Def.Sprite {
			Texture = "_rside",
			Condition=not isFinal(),
			InitCommand=function(self) self:x(SCREEN_RIGHT):y(SCREEN_BOTTOM+100*WideScreenDiff()):zoom(WideScreenDiff()):halign(1):valign(1) end,
			OnCommand=function(self) self:decelerate(0.4):y(SCREEN_BOTTOM) end,
			OffCommand=function(self) self:accelerate(0.5):addy(100) end
		},
		Def.Sprite {
			Texture = "up",
			Condition=isFinal(),
			InitCommand=function(self) self:CenterX():y(SCREEN_TOP-500*WideScreenDiff()):zoom(WideScreenDiff()):valign(0):zoomtowidth(WideScreenDiff_(16/10) < 1 and SCREEN_WIDTH*4/3 or SCREEN_WIDTH) end,
			OnCommand=function(self) self:decelerate(0.4):y(SCREEN_TOP) end,
			OffCommand=function(self) self:accelerate(0.5):addy(-500) end
		},
		Def.Sprite {
			Texture = "base "..(isFinal() and "final" or "normal"),
			InitCommand=function(self) self:CenterX():y(SCREEN_BOTTOM+100*WideScreenDiff()):zoom(WideScreenDiff()):valign(1) if isFinal() then self:zoomtowidth(WideScreenDiff_(16/10) < 1 and SCREEN_WIDTH*4/3 or SCREEN_WIDTH) end end,
			OnCommand=function(self) self:decelerate(0.4):y(SCREEN_BOTTOM) end,
			OffCommand=function(self) self:accelerate(0.5):addy(100) end
		}
	},
	Def.ActorFrame{
		Condition=not isFinal(),
		Def.Sprite {
			Texture = "_upleft",
			InitCommand=function(self) self:x(SCREEN_LEFT):y(SCREEN_TOP-100):zoom(WideScreenDiff()):horizalign(left):vertalign(top) end,
			OnCommand=function(self) self:decelerate(0.4):y(SCREEN_TOP) end,
			OffCommand=function(self) self:accelerate(0.5):addy(-100) end
		},
		Def.Sprite {
			Texture = "_upwidth",
			InitCommand=function(self) self:x(SCREEN_LEFT+310*WideScreenDiff()):zoom(WideScreenDiff()):vertalign(top):horizalign(left):zoomtowidth(SCREEN_WIDTH-630*WideScreenDiff()) end,
			OnCommand=function(self) self:y(SCREEN_TOP-100):decelerate(0.4):y(SCREEN_TOP) end,
			OffCommand=function(self) self:accelerate(0.5):addy(-100) end
		},
		Def.Sprite {
			Texture = "_upright",
			InitCommand=function(self) self:x(SCREEN_RIGHT):y(SCREEN_TOP-100):zoom(WideScreenDiff()):horizalign(right):vertalign(top) end,
			OnCommand=function(self) self:decelerate(0.4):y(SCREEN_TOP) end,
			OffCommand=function(self) self:accelerate(0.5):addy(-100) end
		}
	},
	Def.Sprite {
		Texture = "roxor",
		InitCommand=function(self) self:x(isFinal() and SCREEN_LEFT+50*WideScreenDiff() or SCREEN_LEFT+135*WideScreenDiff()):y(isFinal() and SCREEN_TOP+32*WideScreenDiff() or SCREEN_TOP+30*WideScreenDiff()):valign(1):zoom(WideScreenDiff()):diffusealpha(0) end,
		OnCommand=function(self) self:sleep(0.5):linear(0.5):diffusealpha(1) end,
		OffCommand=function(self) self:accelerate(0.5):addy(isFinal() and -500 or -100) end
	},
	Def.Sprite {
		Texture = isFinal() and "newbx" or THEME:GetPathB("","_thanks/_bx"),
		InitCommand=function(self) self:x(isFinal() and SCREEN_LEFT+155*WideScreenDiff() or SCREEN_LEFT+268*WideScreenDiff()):y(isFinal() and SCREEN_TOP+35*WideScreenDiff() or SCREEN_TOP+32*WideScreenDiff()):valign(isFinal() and 0.5 or 1):zoom(isFinal() and 0.8*WideScreenDiff() or 0.5*WideScreenDiff()):diffusealpha(0) end,
		OnCommand=function(self) self:sleep(0.5):linear(0.5):diffusealpha(1) end,
		OffCommand=function(self) self:accelerate(0.5):addy(isFinal() and -500 or -100) end
	},
	loadfile(THEME:GetPathB("","_thanks/_"..versions[ProductBrand and ProductBrand() or ProductFamily()]))()..{
		InitCommand=function(self) self:x(isFinal() and SCREEN_LEFT+105*WideScreenDiff() or SCREEN_LEFT+360*WideScreenDiff()):y(isFinal() and SCREEN_TOP+10*WideScreenDiff() or SCREEN_TOP+16*WideScreenDiff()):valign(1):zoom(WideScreenDiff()):diffusealpha(0) end,
		OnCommand=function(self) self:sleep(0.5):linear(0.5):diffusealpha(1) end,
		OffCommand=function(self) self:accelerate(0.5):addy(isFinal() and -500 or -100) end,
		Condition=isFinal() and true or SCREEN_LEFT+360*WideScreenDiff() < SCREEN_CENTER_X
	},
	loadfile(THEME:GetPathB("ScreenTitleMenu","background/icon"))()..{
		OffCommand=function(self) self:accelerate(0.5):addy(isFinal() and -500 or -100) end 
	},
	Def.Quad{
		InitCommand=function(self) self:FullScreen() end,
		OnCommand=function(self) self:diffusealpha(0):sleep(0.1):accelerate(0.5):diffusealpha(1):sleep(0.2):decelerate(0.5):diffusealpha(0) end
	},
	Def.Sound {
		File = THEME:GetPathS("","_logo"),
		OnCommand=function(self) self:play() end
	},
	Def.BitmapText {
		File = "ScreenOptions serial number",
		InitCommand=function(self) self:x(SCREEN_LEFT+25*WideScreenDiff()):y(isFinal() and SCREEN_BOTTOM-50*WideScreenDiff() or SCREEN_BOTTOM-42*WideScreenDiff()):shadowlength(2):horizalign(left):maxwidth(SCREEN_WIDTH/5*3/WideScreenDiff()):zoom(0.5*WideScreenDiff()) end,
		OnCommand=function(self) self:diffusealpha(0):sleep(0.5):linear(0.5):diffusealpha(1):playcommand("Refresh") end,
		OffCommand=function(self) self:stoptweening():accelerate(0.5):addy(100) end,
		ScreenChangedMessageCommand=function(self) self:playcommand("Refresh") end,
		EngineVersionMessageCommand=function(self) self:playcommand("Refresh") end,
		RefreshCommand=function(self)
			if not isTopScreen("ScreenLogo") then
				if isStepManiaY() then
					local config = STEPMANIAY:GetConfig()
					local date = config["update"]["latest"]
					local toUpdate = config["update"]["required"]
					local currentVersion = ProductVersion()
					local currentDate = VersionDate()
					local latestVersion = date:sub(1,5)
					local latestDate = "20"..date:sub(-10):sub(1,6)
					-- +1 because of TimeZone BS
					if not toUpdate or currentVersion == latestVersion and tonumber(currentDate)+1 >= tonumber(latestDate) then
						self:diffuse(Color("Green"))
					elseif currentVersion == latestVersion and tonumber(currentDate)+1 <= tonumber(latestDate) then
						self:diffuse(Color("Yellow"))
					else
						self:diffuse(Color("Red"))
					end
				elseif isITGmania() and not isStepManiaY() and tobool(PREFSMAN:GetPreference("HttpEnabled")) and string.find(PREFSMAN:GetPreference("HttpAllowHosts"),"*.itgmania.com") then
					self:diffuse(Color("Green"))
					local newest = split("%.",EngineVersion)
					local current = split("%.",ProductVersion())
					for i=1,#newest do
						if tonumber(newest[i]) and tonumber(current[i]) then
							if tonumber(newest[i]) > tonumber(current[i]) then
								if i <= 2 then self:diffuse(Color("Red")) else self:diffuse(Color("Yellow")) end
								break
							end
						else
							self:diffuse(Color("Red"))
						end
					end
				end
				self:settext((ProductBrand and ProductBrand() or ProductFamily()) .. " " .. ProductVersion() .. (not isEtterna(20191216) and " (" .. VersionDate() .. ")" or ""))
			end
		end
	},
	Def.BitmapText {
		File = "ScreenOptions serial number",
		InitCommand=function(self) self:x(SCREEN_LEFT+25*WideScreenDiff()):y(isFinal() and SCREEN_BOTTOM-66*WideScreenDiff() or SCREEN_BOTTOM-58*WideScreenDiff()):shadowlength(2):horizalign(left):maxwidth(SCREEN_WIDTH/5*3/WideScreenDiff()):zoom(0.5*WideScreenDiff()) end,
		OnCommand=function(self) self:diffusealpha(0):sleep(0.5):linear(0.5):diffusealpha(1):playcommand("Refresh") end,
		OffCommand=function(self) self:stoptweening():accelerate(0.5):addy(100) end,
		ScreenChangedMessageCommand=function(self) self:playcommand("Refresh") end,
		CheckVersionMessageCommand=function(self) self:playcommand("Refresh") end,
		RefreshCommand=function(self)
			if not isTopScreen("ScreenLogo") then
				local version = GetThemeVersion()
				if (isITGmania() or isStepManiaY()) and tobool(PREFSMAN:GetPreference("HttpEnabled")) and string.find(PREFSMAN:GetPreference("HttpAllowHosts"),"api.github.com") and ThemeVersion ~= "????????" then
					local color = Color("Red")
					if CheckVersion == "????????" then CheckThemeVersion() end
					if split(" ",ThemeVersion)[1]==split(" ",CheckVersion)[1] then
						local time1 = tonumber(split(" ",ThemeVersion)[2])
						local time2 = tonumber(split(" ",CheckVersion)[2])
						if time1 ~= time2 then
							color = Color("Yellow")
						else
							color = Color("Green")
						end
					else
						color = Color("Red")
					end
					self:diffuse(color)
				end
				self:settext("ITG3Encore"..(isFinal() and "|Final" or "").." ("..version..")")
			end
		end
	},
	Def.BitmapText {
		File = "ScreenOptions serial number",
		Condition=UsesStepCache(),
		InitCommand=function(self) self:x(SCREEN_LEFT+25*WideScreenDiff()):y(isFinal() and SCREEN_BOTTOM-82*WideScreenDiff() or SCREEN_BOTTOM-74*WideScreenDiff()):shadowlength(2):horizalign(left):maxwidth(SCREEN_WIDTH/5*3/WideScreenDiff()):zoom(0.5*WideScreenDiff()) end,
		OnCommand=function(self) self:diffusealpha(0):sleep(0.5):linear(0.5):diffusealpha(1):playcommand("Refresh") end,
		OffCommand=function(self) self:stoptweening():accelerate(0.5):addy(100) end,
		ScreenChangedMessageCommand=function(self) self:playcommand("Refresh") end,
		RefreshCommand=function(self)
			if not isTopScreen("ScreenLogo") then
				self:settext("DB9's StepCache: v"..getCacheVersion())
			end
		end
	},
	Def.BitmapText {
		Name = "GameInfo",
		File = "_r bold 30px",
		InitCommand=function(self) self:x(isFinal() and SCREEN_CENTER_X+5*WideScreenDiff() or SCREEN_LEFT+5):y(isFinal() and SCREEN_TOP+50*WideScreenDiff() or SCREEN_TOP+40*WideScreenDiff()):shadowlength(2):valign(0):halign(isFinal() and 0.5 or 0):maxwidth(isFinal() and SCREEN_WIDTH/4*3/WideScreenDiff_(16/9) or SCREEN_WIDTH/WideScreenDiff()):zoom(0.6*WideScreenDiff()) end,
		OnCommand=function(self) self:diffusealpha(0):sleep(0.5):linear(0.5):diffusealpha(1):playcommand("Refresh") end,
		OffCommand=function(self) self:accelerate(0.5):addy(isFinal() and -500 or -100) end,
		ScreenChangedMessageCommand=function(self) self:playcommand("Refresh") end,
		RefreshCommand=function(self)
			if not isTopScreen("ScreenLogo") then
				local songs = SONGMAN:GetAllSongs()
				local songsSingle = 0
				local songsDouble = 0

				local groupsSingle = {}
				local groupsDouble = {}
				local groupsSingleSet = {}
				local groupsDoubleSet = {}
				local groupsSingleCount = 0
				local groupsDoubleCount = 0

				local coursesMarathonSingle = 0
				local coursesMarathonDouble = 0
				local coursesSurvivalSingle = 0
				local coursesSurvivalDouble = 0

				if (StepsTypeSingle() or StepsTypeDouble()) and (IsGame("dance") or isOutFoxV() or not isOutFox()) then
					local auto = nil
					local style = IsAutoStyle()
					local versus = false
					local double = false
					if style then
						if IsGame("dance") and ThemePrefs.Get("AutoStyleDance") then
							style = ThemePrefs.Get("AutoStyleDance")
						elseif IsGame("groove") and ThemePrefs.Get("AutoStyleGroove") then
							style = ThemePrefs.Get("AutoStyleGroove")
						elseif IsGame("solo") and ThemePrefs.Get("AutoStyleSolo") then
							style = ThemePrefs.Get("AutoStyleSolo")
						elseif IsGame("pump") and ThemePrefs.Get("AutoStylePump") then
							style = ThemePrefs.Get("AutoStylePump")
						elseif IsGame("smx") and ThemePrefs.Get("AutoStyleSmx") then
							style = ThemePrefs.Get("AutoStyleSmx")
						elseif IsGame("be-mu") and ThemePrefs.Get("AutoStyleBeMu") then
							style = ThemePrefs.Get("AutoStyleBeMu")
						elseif IsGame("beat") and ThemePrefs.Get("AutoStyleBeat") then
							style = ThemePrefs.Get("AutoStyleBeat")
						elseif IsGame("po-mu") and ThemePrefs.Get("AutoStylePoMu") then
							style = ThemePrefs.Get("AutoStylePoMu")
						elseif IsGame("popn") and ThemePrefs.Get("AutoStylePopn") then
							style = ThemePrefs.Get("AutoStylePopn")
						elseif IsGame("techno") and ThemePrefs.Get("AutoStyleTechno") then
							style = ThemePrefs.Get("AutoStyleTechno")
						end
						for i,choice in ipairs(ChoiceSingle()) do if choice == style then auto = i end end
						for i,choice in ipairs(ChoiceVersus()) do if choice == style then auto = i versus = true end end
						for i,choice in ipairs(ChoiceDouble()) do if choice == style then auto = i double = true end end
					end
					local StepsTypeSingle = StepsTypeSingle()[auto or GetUserPrefN("StylePosition")]
					local StepsTypeDouble = StepsTypeDouble()[auto or GetUserPrefN("StylePosition")]
					if #songs > 0 then
						for i=1,#songs do
							if songs[i]:HasStepsType(StepsTypeSingle) then
								local group = songs[i]:GetGroupName()
								if not groupsSingleSet[group] then
									groupsSingleSet[group] = true
									groupsSingle[#groupsSingle+1] = group
								end
								songsSingle = songsSingle + 1
							end
							if StepsTypeDouble then
								if songs[i]:HasStepsType(StepsTypeDouble) then
									local group = songs[i]:GetGroupName()
									if not groupsDoubleSet[group] then
										groupsDoubleSet[group] = true
										groupsDouble[#groupsDouble+1] = group
									end
									songsDouble = songsDouble + 1
								end
							end
						end
					end
					if isOutFox() and ((not isOutFoxV043() and (IsGame("po-mu") or IsGame("be-mu")))) and not isEtterna("0.55") then else
						local courses = {}
						if not isEtterna("0.55") then
							courses = SONGMAN:GetAllCourses(PREFSMAN:GetPreference("AutogenGroupCourses"))
						end
						if #courses > 0 then
							for i=1,#courses do
								if courses[i]:GetCourseType() == "CourseType_Nonstop" then
									if courses[i]:IsPlayableIn(StepsTypeSingle) then coursesMarathonSingle = coursesMarathonSingle + 1 end
									if StepsTypeDouble and songsDouble > 0 then
										if courses[i]:IsPlayableIn(StepsTypeDouble) then coursesMarathonDouble = coursesMarathonDouble + 1 end
									end
								end
								if courses[i]:GetCourseType() == "CourseType_Oni" or courses[i]:GetCourseType() == "CourseType_Survival" then
									if courses[i]:IsPlayableIn(StepsTypeSingle) then coursesSurvivalSingle = coursesSurvivalSingle + 1 end
									if StepsTypeDouble and songsDouble > 0 then
										if courses[i]:IsPlayableIn(StepsTypeDouble) then coursesSurvivalDouble = coursesSurvivalDouble + 1 end
									end
								end
							end
						end
					end

					groupsSingleCount = #groupsSingle
					groupsDoubleCount = #groupsDouble

					table.sort(groupsSingle)
					table.sort(groupsDouble)
					SongGroupsSingle = groupsSingle
					SongGroupsDouble = groupsDouble

					local output = ""
					if groupsSingleCount == groupsDoubleCount then
						output = addToOutput(output,"Songs: "..songsSingle.." singles & "..songsDouble.." doubles in "..groupsSingleCount.." groups","\n")
					else
						output = addToOutput(output,"Songs: "..songsSingle.." singles ("..groupsSingleCount.." groups) & "..songsDouble.." doubles ("..groupsDoubleCount.." groups)","\n")
					end

					if not isEtterna("0.55") then
						if isOutFox() and ((not isOutFoxV043() and (IsGame("po-mu") or IsGame("be-mu")))) then
							output = addToOutput(output,"Courses: ? marathons & ? survivals","\n")
						else
							local temp = "Courses:"
							if coursesMarathonSingle == coursesMarathonDouble then
								temp = addToOutput(temp,coursesMarathonSingle.." marathons"," ")
							else
								temp = addToOutput(temp,coursesMarathonSingle.."s/"..coursesMarathonDouble.."d marathons"," ")
							end
							if coursesSurvivalSingle == coursesSurvivalDouble then
								temp = addToOutput(temp,coursesSurvivalSingle.." survivals"," & ")
							else
								temp = addToOutput(temp,coursesSurvivalSingle.."s/"..coursesSurvivalDouble.."d survivals"," & ")
							end
							output = addToOutput(output,temp,"\n")
						end
					end
					output = addToOutput(output,"Current Game Mode: "..GAMESTATE:GetCurrentGame():GetName(),"\n")
					if isTopScreen('ScreenTitleJoin') and (IsAutoPlayMode(true) and IsAutoStyle()) then output = addToOutput(output,IsAutoPlayMode(),"\n") end
					if isTopScreen('ScreenTitleJoin') and (IsAutoPlayMode(true) and IsAutoStyle()) or (isTopScreen('ScreenTitleMenu') and IsAutoStyle()) then
						output = addToOutput(output,"Auto Style: "..StyleName()[auto or GetUserPrefN("StylePosition")],"\n")
						if versus then output = output.." (Versus)" elseif double then output = output.." (Double)" else output = output.." (Single)" end
						if ThemePrefs.Get("AllowBattle") then output = addToOutput(output,"Auto Battle: "..string.gsub(" "..ThemePrefs.Get("AutoBattle"), "%W%l", string.upper):sub(2),"\n") end
					else
						output = addToOutput(output,"Current Style: "..StyleName()[GetUserPrefN("StylePosition")],"\n")
					end
					self:settext(output):vertspacing(-10)
				else
					if GameModeEnabled() then
						self:settext("Information: The song/course counter currently only works in Dance Mode!\nSome other functionalities might also be broken!\nCurrent Game Mode: "..GAMESTATE:GetCurrentGame():GetName()):diffuse(Color.Yellow)
					else
						self:settext("WARNING: This Game Mode isn't supported here!\nErrors might occur!"):diffuse(Color.Red)
					end
				end
			end
		end
	},
	Def.ActorFrame{
		Condition=(ThemePrefs.Get("EnableGrooveStats") or isOutFoxOnline() or isStepManiaY()),
		Name="OnlineInfo",
		OnCommand=function(self)
			self:zoom(0.5):x(10)
			if isStepManiaY() then self:queuecommand("SMY") end
			if isFinal() then self:y(72) else self:y(self:GetParent():GetChild("GameInfo"):GetHeight()*0.6+(isFinal() and 50*WideScreenDiff() or 40*WideScreenDiff())+8) end
			self:queuecommand("SendRequest"):diffusealpha(0):sleep(0.5):linear(0.5):diffusealpha(1)
		end,
		SMYCommand=function(self)
			local online = STEPMANIAY and STEPMANIAY:IsOnline() or false
			local status = self:GetChild("Status")
			local stepmaniay = self:GetChild("StepManiaY")
			if online then
				status:diffuse(Color("Green")):settext("   StepManiaY")
				stepmaniay:diffuse(Color("Green"))
			else
				status:diffuse(Color("Red")):settext("   StepManiaY")
				stepmaniay:diffuse(Color("Red"))
			end
		end,
		SendRequestCommand=function(self)
			if isOutFoxOnline() then
				local status = self:GetChild("Status")
				local outfox = self:GetChild("OutFox")
				if isOutFoxV042() and not isOutFoxV043() then
					status:diffuse(Color("Yellow")):settext("   OutFox Online\nNo Score Submissions"):valign(0.2):halign(0)
					outfox:diffuse(Color("Yellow"))
				else
					status:diffuse(Color("Green")):settext("   OutFox Online")
					outfox:diffuse(Color("Green"))
				end
			end	
		end,
		ResponseMachineLoginMessageCommand=function(self,params)
			tryingConnection = false
			if isOutFoxOnline() then
				local online = params.Response ~= nil
				local color = online and "Green" or "Red"
				self:GetChild("Status"):diffuse(Color(color)):settext("   OutFox Online"..(params.Reason and " "..params.Reason or ""))
				self:GetChild("OutFox"):diffuse(Color(color))
			end
		end,
		OffCommand=function(self) self:accelerate(0.5):addy(isFinal() and -500 or -100) end,
		GrooveStatsUpdateMessageCommand=function(self)
			local status = self:GetChild("Status")
			local groovestats = self:GetChild("GrooveStats")
			local service1 = self:GetChild("Service1")
			local service2 = self:GetChild("Service2")
			local service3 = self:GetChild("Service3")
			if GS and GS.IsConnected then
				status:settext(GS.Launcher and "   GrooveStats (Launcher)" or "   GrooveStats")
				if GS.GetScores and GS.Leaderboard and GS.AutoSubmit then
					status:diffuse(Color("Green"))
					groovestats:diffuse(Color("Green"))
				elseif not GS.GetScores and not GS.Leaderboard and not GS.AutoSubmit then
					status:diffuse(Color("Red"))
					groovestats:diffuse(Color("Red"))
				else
					status:diffuse(Color("Yellow"))
					groovestats:diffuse(Color("Yellow"))
				end
				if GS.GetScores then service1:diffuse(Color("Green")) else service1:diffuse(Color("Red")) end
				if GS.Leaderboard then service2:diffuse(Color("Green")) else service2:diffuse(Color("Red")) end
				if GS.AutoSubmit then service3:diffuse(Color("Green")) else service3:diffuse(Color("Red")) end
			else
				status:settext("   GrooveStats"):diffuse(Color("Red"))
				groovestats:diffuse(Color("Red"))
				service1:diffuse(color("#ff000000"))
				service2:diffuse(color("#ff000000"))
				service3:diffuse(color("#ff000000"))
			end
		end,
		Def.Sprite{
			Name="GrooveStats",
			Texture=THEME:GetPathG("GS","White"),
			InitCommand=function(self) self:addx(10):diffuse(color("#ff000000")):setsize(32,32) end
		},
		Def.Sprite{
			Name="OutFox",
			Texture=THEME:GetPathG("OF","Online"),
			InitCommand=function(self) self:addx(10):diffuse(color("#ff000000")):setsize(32,32) end
		},
		Def.Sprite{
			Name="StepManiaY",
			Texture=THEME:GetPathG("SMY","Online"),
			InitCommand=function(self) self:addx(10):diffuse(color("#ff000000")):setsize(32,32) end
		},
		Def.BitmapText {
			File = "Common Normal",
			Name="Status",
			Text="   GrooveStats",
			InitCommand=function(self) self:horizalign(left):diffuse(color("#ff000000")):shadowlength(2) end
		},
		Def.BitmapText {
			File = "Common Normal",
			Name="Service1",
			Text="playerScores",
			InitCommand=function(self) self:addy(30):horizalign(left):diffuse(color("#ff000000")):shadowlength(2) end
		},
		Def.BitmapText {
			File = "Common Normal",
			Name="Service2",
			Text="playerLeaderboards",
			InitCommand=function(self) self:addy(60):horizalign(left):diffuse(color("#ff000000")):shadowlength(2) end
		},
		Def.BitmapText {
			File = "Common Normal",
			Name="Service3",
			Text="scoreSubmit",
			InitCommand=function(self) self:addy(90):horizalign(left):diffuse(color("#ff000000")):shadowlength(2) end
		},

		GrooveStats
	},
	Def.ActorFrame{
		Condition=ThemePrefs.Get("ShowClock"),
		Name="TIME & DATE",
		InitCommand=function(self) self:CenterX():y(isFinal() and SCREEN_BOTTOM+11*WideScreenDiff() or SCREEN_BOTTOM-6*WideScreenDiff()) end,
		Def.BitmapText {
			File = "_v 26px bold black",
			SetCommand=function(self) self:settext( string.format('%02i:%02i:%02i %s %02i %04i', Hour(), Minute(), Second(), string.sub(MonthToString(MonthOfYear()),1,3), DayOfMonth(), Year()) ):sleep(1/6):queuecommand("Set") end,
			InitCommand=function(self) self:y(-48*WideScreenDiff()):zoom(0.5*WideScreenDiff()):diffusealpha(0) end,
			OnCommand=function(self) self:sleep(0.5):playcommand("Set"):linear(0.5):diffusealpha(1) end,
			OffCommand=function(self) self:stoptweening():accelerate(0.5):addy(100) end,
			ScreenChangedMessageCommand=function(self) if not isTopScreen("ScreenLogo") then self:visible(true):playcommand("Set") else self:visible(false) end end,
		}
	}
}