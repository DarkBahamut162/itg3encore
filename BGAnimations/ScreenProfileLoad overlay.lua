local preload = GAMESTATE:GetCoinMode()=='CoinMode_Home' and IsAutoStyle() or (IsAutoPlayMode(true) and IsAutoStyle()) or MemoryCheck()
local showSummary = ThemePrefs.Get("ShowSummary")
if showSummary then SetAllowLateJoin(false) end
DefaultLuaModifiers = IniFile.ReadFile("Save/DefaultLuaModifiers.ini")["LuaOptions"]

return Def.ActorFrame{
	OnCommand=function()
		if isITGmania() then
			local counter = 0
			for _,entry in pairs(SERIES) do
				counter = counter + 1
			end
			if counter == 0 then
				for group in ivalues(isDouble() and SongGroupsDouble or SongGroupsSingle) do
					if FILEMAN:DoesFileExist("Songs/"..group.."/Pack.ini") then
						local pack = RageFileUtil.CreateRageFile()
						if pack:Open("Songs/"..group.."/Pack.ini",1) then
							local file = split("\n",pack:Read():gsub("%\r",""))
							for line in ivalues(file) do
								if line:find("^Series=") then
									local top = line:gsub("^Series=","")
									if not SERIES[top] then SERIES[top] = {} end
									SERIES[top][#SERIES[top]+1]=group
								end
							end
							pack:Close()
						end
						pack:destroy()
					end
				end
			end
		end
	end,
	OffCommand=function()
		for pn in ivalues(GAMESTATE:GetHumanPlayers()) do
			if showSummary and GAMESTATE:IsEventMode() then
				if SummaryBackupCheck() then SCREENMAN:GetTopScreen():SetNextScreenName("ScreenSummaryBackup") end
			end
			if ThemePrefs.Get("ExperimentalProfileLevel") then LoadData(pn) MESSAGEMAN:Broadcast("EnablePlayerStats",{PLAYER=pn}) else MESSAGEMAN:Broadcast("DisablePlayerStats",{PLAYER=pn}) end
			if ThemePrefs.Get("EnableGrooveStats") then LoadGrooveStatsIni(pn) end
			LoadFlare(pn)
			WIFE3Load(pn)
			FAplusLoad(pn)
			IIDXClearLoad(pn)
			PreparePacemaker(pn)
		end
		InitRotationOptions()
		InitPlayerOptions()
	end,
	Def.Quad{
		InitCommand=function(self)
			if preload then
				self:Center():diffuse(color("0,0,0,1")):valign(0):zoomto(SCREEN_WIDTH,SCREEN_HEIGHT):linear(0.5):y(SCREEN_CENTER_Y+60*0.68*WideScreenDiff())
			else
				self:CenterX():y(SCREEN_CENTER_Y+60*0.68*WideScreenDiff()):valign(0):diffuse(color("#000000FF")):zoomto(SCREEN_WIDTH,SCREEN_HEIGHT)
			end
		end
	},
	Def.Quad{
		InitCommand=function(self)
			if preload then
				self:Center():diffuse(color("0,0,0,1")):valign(1):zoomto(SCREEN_WIDTH,SCREEN_HEIGHT):linear(0.5):y(SCREEN_CENTER_Y-60*0.68*WideScreenDiff())
			else
				self:CenterX():y(SCREEN_CENTER_Y-60*0.68*WideScreenDiff()):valign(1):diffuse(color("#000000FF")):zoomto(SCREEN_WIDTH,SCREEN_HEIGHT)
			end
		end
	},
	loadfile(THEME:GetPathB("_statsout","style"))(),
	Def.ActorFrame{
		Condition=MemoryCheck(),
		Def.Sprite {
			Texture = THEME:GetPathG("","profile "..(isFinal() and "final" or "normal")),
			InitCommand=function(self)
				if preload then
					self:Center():zoomx(SCREEN_WIDTH):zoomy(0):linear(0.5):zoomy(0.68*WideScreenDiff())
				else
					self:Center():zoomx(SCREEN_WIDTH):zoomy(0.68*WideScreenDiff())
				end
			end
		},
		Def.BitmapText {
			File = "_z 36px shadowx",
			Text="LOADING USB PROFILES...",
			InitCommand=function(self)
				if preload then
					self:Center():zoom(0.7*WideScreenDiff()):cropright(1.3):faderight(0.1):sleep(0.25):linear(0.7):cropright(-0.3)
				else
					self:Center():zoom(0.7*WideScreenDiff())
				end
			end
		},
		Def.ActorFrame{
			Condition=preload,
			Def.Sprite {
				Texture = THEME:GetPathG("","redflare"),
				InitCommand=function(self) self:draworder(115):blend(Blend.Add):Center():zoomx(15*WideScreenDiff()):zoomtoheight(SCREEN_HEIGHT+SCREEN_HEIGHT/4/WideScreenDiff()) end,
				OnCommand=function(self) self:decelerate(0.9):zoomtoheight(0):diffusealpha(0.5) end
			},
			Def.Sprite {
				Texture = THEME:GetPathG("","redflare"),
				InitCommand=function(self) self:draworder(115):blend(Blend.Add):Center():zoomx(15*WideScreenDiff()):zoomtoheight(SCREEN_HEIGHT+SCREEN_HEIGHT/4/WideScreenDiff()) end,
				OnCommand=function(self) self:decelerate(0.9):zoomtoheight(0):diffusealpha(0.5) end
			},
			Def.Sprite {
				Texture = THEME:GetPathG("","_flare"),
				InitCommand=function(self) self:blend(Blend.Add):x(SCREEN_CENTER_X+10*WideScreenDiff()):CenterY():zoom(1.7*WideScreenDiff()) end,
				OnCommand=function(self) self:linear(1.6):rotationz(460):zoom(0) end
			}
		}
	},
	Def.ActorFrame{
		Condition=not MemoryCheck(),
		Def.Sprite {
			Texture = THEME:GetPathG("","lolhi "..(isFinal() and "final" or "normal")),
			InitCommand=function(self)
				if preload then
					self:Center():zoomx(SCREEN_WIDTH):zoomy(0):linear(0.5):zoomy(0.68*WideScreenDiff())
				else
					self:Center():zoomx(SCREEN_WIDTH):zoomy(0.68*WideScreenDiff())
				end
			end
		},
		Def.BitmapText {
			File = "_z 36px shadowx",
			Text="LOADING...",
			InitCommand=function(self)
				if preload then
					self:Center():zoom(0.7*WideScreenDiff()):cropright(1.3):faderight(0.1):sleep(0.25):linear(0.7):cropright(-0.3)
				else
					self:Center():zoom(0.7*WideScreenDiff())
				end
			end
		},
		Def.Sprite {
			Texture = THEME:GetPathG("","_disk "..(isFinal() and "final" or "normal")),
			InitCommand=function(self)
				if preload then
					self:x(SCREEN_CENTER_X-120*WideScreenDiff()):CenterY():zoom(WideScreenDiff()):rotationz(-460):linear(1.6):rotationz(0):linear(0.5):zoom(0):rotationz(360)
				else
					self:x(SCREEN_CENTER_X-120*WideScreenDiff()):CenterY():zoom(WideScreenDiff()):linear(0.5):zoom(0):rotationz(360)
				end
			end
		},
		Def.ActorFrame{
			Condition=preload,
			Def.Sprite {
				Texture = THEME:GetPathG("","blueflare"),
				InitCommand=function(self) self:draworder(115):blend(Blend.Add):Center():zoomx(15*WideScreenDiff()):zoomtoheight(SCREEN_HEIGHT+SCREEN_HEIGHT/4/WideScreenDiff()) end,
				OnCommand=function(self) self:decelerate(0.9):zoomtoheight(0):diffusealpha(0.5) end
			},
			Def.Sprite {
				Texture = THEME:GetPathG("","_flare"),
				InitCommand=function(self) self:blend(Blend.Add):x(SCREEN_CENTER_X-120*WideScreenDiff()):CenterY():zoom(0.5*WideScreenDiff()) end,
				OnCommand=function(self) self:linear(1.6):rotationz(460):zoom(0) end
			}
		}
	},
	Def.Actor{
		BeginCommand=function(self)
			if preload then self:sleep(1.6) end
			if SCREENMAN:GetTopScreen():HaveProfileToLoad() then self:sleep(1.5) else self:sleep(0.5) end
			self:queuecommand("Load")
		end,
		LoadCommand=function() SCREENMAN:GetTopScreen():Continue() end
	}
}