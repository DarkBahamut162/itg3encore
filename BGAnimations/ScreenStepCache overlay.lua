local checked = false
local updated = false
local cancel = false
local toBeCachedTotal = 0
local alreadyCachedTotal = 0
local unableToBeCachedTotal = 0
local cachedWrongVersionTotal = 0
local errorTotal = 0

local s = 5
local ss = 50
local ani = false

local cur = 0
local c,cs

local cacheStepTypes = {
	Dance = true,
	Pump = true,
	Smx = true,
	Bm = true,
	Pnm = true,
	Techno = true
}

local stepsToCache = {}
local types = ""
local totalTypes = {}
local cachedTypes = {}
local cachedTimes = {}

local currentCacheVersion = getCacheVersion()
local cacheIndex = 1
local checkIndex = 1
local startTime = 0
local songs

local InputHandler = function(event)
	if not event.PlayerNumber or not event.button then return false end

	if event.type == "InputEventType_FirstPress" then
		if event.GameButton == "MenuLeft" then
			if checked and not updated then
				cur = cur - 1
				if cur%2 == 0 then c.Cursor:queuecommand("Yes") else c.Cursor:queuecommand("No") end
				SOUND:PlayOnce(THEME:GetPathS('ScreenPrompt',"change"))
			end
		elseif event.GameButton == "MenuRight" then
			if checked and not updated then
				cur = cur + 1
				if cur%2 == 0 then c.Cursor:queuecommand("Yes") else c.Cursor:queuecommand("No") end
				SOUND:PlayOnce(THEME:GetPathS('ScreenPrompt',"change"))
			end
		elseif event.GameButton == "Back" or event.GameButton == "Select" then
			cancel = true
			SCREENMAN:GetTopScreen():Cancel()
		elseif event.GameButton == "Start" then
			if checked then
				if updated then
					SCREENMAN:GetTopScreen():StartTransitioningScreen("SM_GoToNextScreen")
					if isStepMania(20160400) then SCREENMAN:PlayStartSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"start")) end
				else
					if cur%2 == 1 then
						SCREENMAN:GetTopScreen():StartTransitioningScreen("SM_GoToNextScreen")
						if isStepMania(20160400) then SCREENMAN:PlayStartSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"start")) end
					else
						checked = false
						s,ss = 5,50
						cs.Seconds:playcommand("Update")
						cs.DeciSeconds:playcommand("Update")
						c.Cursor:diffusealpha(0)
						c.YES:diffusealpha(0)
						c.NO:diffusealpha(0)
						c.UpdateImminent:diffusealpha(1):sleep(ss/10):diffusealpha(0)
						c.Cache:sleep(ss/10):queuecommand("Updating")
					end
				end
			end
		end
	end
end

return Def.ActorFrame{
	InitCommand=function(self) c = self:GetChildren() end,
	OnCommand=function() SCREENMAN:GetTopScreen():AddInputCallback(InputHandler) end,
	OffCommand=function() SCREENMAN:GetTopScreen():RemoveInputCallback(InputHandler) end,
	Def.BitmapText {
		File = "_z 36px shadowx",
		Name="Loaded",
		Text="",
		InitCommand=function(self) self:x(SCREEN_LEFT+25*WideScreenDiff()*WideScreenDiff()):y(isFinal() and SCREEN_BOTTOM-74*WideScreenDiff() or SCREEN_BOTTOM-66*WideScreenDiff()):shadowlength(2):horizalign(left):vertalign(bottom):vertspacing(-9):maxwidth(SCREEN_WIDTH/3*2/WideScreenDiff()):zoom(0.333*WideScreenDiff()) end,
		OnCommand=function(self) self:diffusealpha(0):sleep(0.5):linear(0.5):diffusealpha(0.75) end,
	},
	Def.BitmapText {
		File = "_z 36px shadowx",
		Name="Cached",
		Text="",
		InitCommand=function(self) self:x(SCREEN_LEFT+25*WideScreenDiff()*WideScreenDiff()+SCREEN_WIDTH/3*1/WideScreenDiff()):y(isFinal() and SCREEN_BOTTOM-74*WideScreenDiff() or SCREEN_BOTTOM-66*WideScreenDiff()):shadowlength(2):horizalign(right):vertalign(bottom):vertspacing(-9):maxwidth(SCREEN_WIDTH/3*2/WideScreenDiff()):zoom(0.333*WideScreenDiff()) end,
		OnCommand=function(self) self:diffusealpha(0):sleep(0.5):linear(0.5):diffusealpha(0.75) end,
	},
	Def.BitmapText {
		File = "_z 36px shadowx",
		Name="CheckTime",
		Text="",
		InitCommand=function(self) self:x(SCREEN_LEFT+25*WideScreenDiff()*WideScreenDiff()+SCREEN_WIDTH/6*1/WideScreenDiff()):y(isFinal() and SCREEN_BOTTOM-74*WideScreenDiff() or SCREEN_BOTTOM-66*WideScreenDiff()):shadowlength(2):vertalign(bottom):vertspacing(-9):maxwidth(SCREEN_WIDTH/WideScreenDiff()):zoom(0.333*WideScreenDiff()):diffusealpha(0) end,
	},
	Def.BitmapText {
		File = "_z 36px shadowx",
		Name="CacheTime",
		Text="",
		InitCommand=function(self) self:x(SCREEN_LEFT+25*WideScreenDiff()*WideScreenDiff()+SCREEN_WIDTH/6*1/WideScreenDiff()):y(isFinal() and SCREEN_BOTTOM-74*WideScreenDiff() or SCREEN_BOTTOM-66*WideScreenDiff()):shadowlength(2):vertalign(bottom):vertspacing(-9):maxwidth(SCREEN_WIDTH/WideScreenDiff()):zoom(0.333*WideScreenDiff()):diffusealpha(0) end,
	},
	Def.BitmapText {
		File = "_z 36px shadowx",
		Name="TBC",
		InitCommand=function(self) self:x(SCREEN_LEFT+25*WideScreenDiff()*WideScreenDiff()):y(isFinal() and SCREEN_BOTTOM-66*WideScreenDiff() or SCREEN_BOTTOM-58*WideScreenDiff()):shadowlength(2):horizalign(left):maxwidth(SCREEN_WIDTH/3*2/WideScreenDiff()):zoom(0.5*WideScreenDiff()) end,
		OnCommand=function(self) self:diffusealpha(0):sleep(0.5):linear(0.5):diffusealpha(1):playcommand("Check") end,
		CheckCommand=function(self)
			if not songs then songs = SONGMAN:GetAllSongs() end
			for curSong=1,#songs do
				local steps = songs[curSong]:GetAllSteps()
				for curStep=1,#steps do
					if steps[curStep] then
						local stepType = split("_",steps[curStep]:GetStepsType())[2]
						if cacheStepTypes[stepType] then
							if not totalTypes[stepType] then types = addToOutput(types,stepType,",") end
							totalTypes[stepType] = (totalTypes[stepType] or 0) + 1
						end
					end
				end
				steps = nil
			end
			local output = ""
			local total = 0
			types = split(",",types)
			table.sort(types)
			for i=1,#types do
				total = total + totalTypes[types[i]]
				output = addToOutput(output,types[i].." "..totalTypes[types[i]],"\n")
			end
			totalTypes["TOTAL"] = total
			self:GetParent():GetChild("Loaded"):settext(output.."\n\n".."TOTAL "..total)
			songs = nil
			self:decelerate(0.5):cropleft(0):cropright(0):settext("To be cached: "..total.." Steps")
		end
	},
	Def.BitmapText {
		File = "_z 36px shadowx",
		Name="IBC",
		InitCommand=function(self) self:x(SCREEN_LEFT+25*WideScreenDiff()*WideScreenDiff()):y(isFinal() and SCREEN_BOTTOM-50*WideScreenDiff() or SCREEN_BOTTOM-42*WideScreenDiff()):shadowlength(2):horizalign(left):maxwidth(SCREEN_WIDTH/3*2/WideScreenDiff()):zoom(0.5*WideScreenDiff()) end,
		OnCommand=function(self) self:diffusealpha(0):sleep(0.5):linear(0.5):diffusealpha(1):playcommand("Check") end,
		CheckCommand=function(self)
			if FILEMAN.FlushDirCache then FILEMAN:FlushDirCache("/Cache/Steps/") end
			local files = FILEMAN:GetDirListing("/Cache/Steps/")
			self:decelerate(0.5):cropleft(0):cropright(0):settext("In the cache: "..#files.." files")
			files = nil
		end
	},
	Def.ActorFrame{
		Name="Timer",
		InitCommand=function(self) self:x(SCREEN_LEFT+86*WideScreenDiff()):y(SCREEN_TOP+35*WideScreenDiff()):zoom(WideScreenDiff()) cs = self:GetChildren() end,
		OnCommand=function(self) self:draworder(101):addy(-100):decelerate(0.8):addy(100) end,
		OffCommand=function(self) self:accelerate(0.7):addy(-200) end,
		Def.BitmapText {
			File = "_z numbers",
			Name="Seconds",
			Text=s..".",
			InitCommand=function(self) self:stoptweening():shadowlength(0):zoom(1.1):x(2):horizalign(right) end,
			OnCommand=function(self) self:sleep(0.5):queuecommand("Update") end,
			UpdateCommand=function(self)
				if s > 0 then
					s = s - 1
					if not cancel then
						if s <= 4 then
							if not ani then
								ani = true
								self:GetParent():diffuseshift():effectperiod(0.5):effectcolor1(color("1,0,0,1")):effectcolor2(color("1,0,0,0"))
							end
							self:GetParent():zoom(1.3*WideScreenDiff()):linear(0.2):zoom(1*WideScreenDiff())
							SOUND:PlayOnce(THEME:GetPathS('MenuTimer',"tick"))
						end
						self:settext(s.."."):sleep(1):queuecommand("Update")
					end
				else
					ani = false
					self:GetParent():stoptweening():stopeffect()
				end
			end
		},
		Def.BitmapText {
			File = "_z numbers",
			Name="DeciSeconds",
			Text=ss%10,
			InitCommand=function(self) self:stoptweening():shadowlength(0):zoom(0.85):x(1):y(2):halign(0) end,
			OnCommand=function(self) self:sleep(0.5):queuecommand("Update") end,
			UpdateCommand=function(self)
				if s > 0 or ss > 0 then
					if not cancel then
						ss = ss - 1
						self:settext((ss%10)):sleep(0.1):queuecommand("Update")
					end
				end
			end
		}
	},
	Def.BitmapText {
		File = "_z 36px shadowx",
		Name="Cache",
		Text="The StepCache will be checked in 5 seconds.\nThis might take a little while...",
		InitCommand=function(self) self:Center():zoom(0.6*WideScreenDiff()):shadowlength(2):cropleft(0.5):cropright(0.5):maxwidth(SCREEN_WIDTH/0.7/WideScreenDiff()) end,
		OnCommand=function(self) self:decelerate(0.5):cropleft(0):cropright(0):sleep(s-0.1):queuecommand("Checking") end,
		CheckingCommand=function(self) self:settext("Checking StepCache..."):sleep(0.1):queuecommand("Check") end,
		UpdatingCommand=function(self) self:settext("Updating StepCache..."):sleep(0.1):queuecommand("Update") end,
		CheckCommand=function(self)
			if cancel then self:queuecommand("Checked") return end

			if not songs then songs = SONGMAN:GetAllSongs() end
			if not songs or #songs == 0 then checked = true self:queuecommand("Checked") return end

			startTime = GetTimeSinceStart()

			self:queuecommand("CheckBatch")
		end,
		CheckBatchCommand=function(self)
			if cancel then self:queuecommand("Checked") return end
			if not songs then songs = SONGMAN:GetAllSongs() end

			local totalSongs = #songs
			local frameStart = GetTimeSinceStart()
			local frameBudget = 0.01
			local useQuickload = ThemePrefs.Get("UseStepCacheQuickload") and stepCache ~= nil
			local allowAutogen = isEtterna("0.55")

			while checkIndex <= totalSongs do
				local song = songs[checkIndex]
				if song then
					local steps = song:GetAllSteps()
					for curStep = 1,#steps do
						local step = steps[curStep]
						if step and not (not isEtterna("0.55") and step:IsAutogen()) then
							local stepType = split("_",step:GetStepsType())[2]
							if cacheStepTypes[stepType] then
								local filename = split("/",step:GetFilename())
								if #filename >= 4 then
									local cacheFile = getStepCacheFile(step)
									local quickEntry = useQuickload and stepCache[cacheFile:sub(7)]
									local version
									if quickEntry then
										version = quickEntry["Version"]
									elseif FILEMAN:DoesFileExist(cacheFile) then
										version = LoadModule("Config.Load.lua")("Version",cacheFile)
									end

									if not quickEntry and not FILEMAN:DoesFileExist(cacheFile) then
										stepsToCache[#stepsToCache + 1] = step
										toBeCachedTotal = toBeCachedTotal + 1
									elseif version == "0" then
										unableToBeCachedTotal = unableToBeCachedTotal + 1
									elseif not version or version ~= currentCacheVersion then
										stepsToCache[#stepsToCache + 1] = step
										alreadyCachedTotal = alreadyCachedTotal + 1
										cachedWrongVersionTotal = cachedWrongVersionTotal + 1
									else
										alreadyCachedTotal = alreadyCachedTotal + 1
									end
								else
									errorTotal = errorTotal + 1
								end
							end
						end
					end
				end

				checkIndex = checkIndex + 1

				if (GetTimeSinceStart() - frameStart) >= frameBudget then break end
			end

			local processed = checkIndex - 1
			local elapsed = GetTimeSinceStart() - startTime
			local percent = math.floor(processed / totalSongs * 100)
			local eta = processed > 0 and math.max(0,math.floor((totalSongs - processed) * (elapsed / processed) + 0.5)) or 0

			self:settext(string.format("Checking StepCache...\n\n%d%%\n(%d/%d)\n\n%d seconds left",percent,processed,totalSongs,eta))

			if checkIndex > totalSongs then
				local totalLoaded = totalTypes["TOTAL"] or 0
				local msPerStep = totalLoaded > 0 and (elapsed / totalLoaded * 1000) or 0
				self:GetParent():GetChild("CheckTime"):settext(string.format("CHECK TIME %0.3f s (%0.3f ms)",elapsed,msPerStep)):addy(-(#types + 2) * 10):diffusealpha(0.75)

				checked = true
				songs = nil
				if toBeCachedTotal == 0 and cachedWrongVersionTotal == 0 then updated = true end
				self:queuecommand("Checked")
			else
				self:sleep(1/60):queuecommand("CheckBatch")
			end
		end,
		CheckedCommand=function(self)
			local typ = ""

			if toBeCachedTotal > 0 and cachedWrongVersionTotal == 0 then
				typ = "cache"
			elseif toBeCachedTotal == 0 and cachedWrongVersionTotal > 0 then
				typ = "update"
			elseif toBeCachedTotal > 0 and cachedWrongVersionTotal > 0 then
				typ = "cache and update"
			else
				updated = true
			end

			if not updated then
				local add = "Would you like to\n"..typ.."\nthe remaining steps?"
				self:GetParent():GetChild("Cursor"):queuecommand("Yes"):diffusealpha(1)
				self:GetParent():GetChild("YES"):diffusealpha(1)
				self:GetParent():GetChild("NO"):diffusealpha(1)
				self:settext("There are "..toBeCachedTotal.." steps needing to be cached...\n"..
				"There are "..alreadyCachedTotal.." steps already cached...\n"..
				"There are "..cachedWrongVersionTotal.." steps on outdated versions...\n\n"..add.."\n\n\n\n\n")
			else
				self:GetParent():GetChild("Cursor"):diffusealpha(1)
				self:GetParent():GetChild("OK"):diffusealpha(1)
				if cancel then
					self:settext("The check has been aborted!")
				else
					self:settext("The StepCache is up-to-date!")
				end
			end
		end,
		UpdateCommand=function(self)
			if cancel or not stepsToCache or #stepsToCache == 0 then updated = true self:queuecommand("Updated") return end
			setenv("cacheing",true)
			startTime = GetTimeSinceStart()
			checkIndex = 1
			self:settext("Updating StepCache...\n\n0%\n(0/"..#stepsToCache..")"):queuecommand("CacheBatch")
		end,
		CacheBatchCommand=function(self)
			if cancel then self:queuecommand("Updated") return end

			local totalSongs = #stepsToCache
			local frameStart = GetTimeSinceStart()
			local frameBudget = 0.01
			local useQuickload = ThemePrefs.Get("UseStepCacheQuickload") and stepCache ~= nil
			local allowAutogen = isEtterna("0.55")

			while checkIndex <= totalSongs do
				local step = stepsToCache[checkIndex]
				if step then
					cacheTime = GetTimeSinceStart()
					local filePath = step:GetFilename():lower()
					local checkSM  = filePath:sub(-2):sub(1,1) == 's'	-- [S]M & S[S]C
					local checkEDIT = filePath:sub(-1):sub(1,1) == 't'	-- EDI[T]
					local checkDWI = filePath:sub(-2):sub(1,1) == 'w'	-- D[W]I
					--local checkBMS = filePath:sub(-3):sub(2,2) == 'm'	-- B[M]S & B[M]E & B[M]L & P[M]S
					local checkPMS = filePath:sub(-3) == 'pms'
					local temp = nil

					if not isOutFox(20200400) or ((checkSM or checkEDIT or checkPMS) and isOutFoxV()) then
						if checkSM or checkEDIT then
							temp = cacheStepSM(nil,step)
						elseif checkDWI then
							temp = cacheStepDWI(nil,step)
						else
							temp = cacheStepBMS(nil,step)
						end
					else
						temp = cacheStep(nil,step)
					end
					if ThemePrefs.Get("UseStepCacheQuickload") then
						if not addedToStepCache then addedToStepCache = true end
						local cacheFile = getStepCacheFile(step)
						stepCache[cacheFile] = temp
					end
					local stepType = split("_",step:GetStepsType())[2]
					cachedTime = GetTimeSinceStart()-cacheTime
					cachedTimes[stepType] = (cachedTimes[stepType] or 0) + cachedTime
					cachedTypes[stepType] = (cachedTypes[stepType] or 0) + 1
					cachedTypes["TOTAL"] = (cachedTypes["TOTAL"] or 0) + 1
				end

				checkIndex = checkIndex + 1

				if (GetTimeSinceStart() - frameStart) >= frameBudget then break end
			end

			local processed = checkIndex - 1
			local elapsed = GetTimeSinceStart() - startTime
			local percent = math.floor(processed / totalSongs * 100)
			local eta = processed > 0 and math.max(0,math.floor((totalSongs - processed) * (elapsed / processed) + 0.5)) or 0

			self:settext(string.format("Updating StepCache...\n\n%d%%\n(%d/%d)\n\n%d seconds left...",percent,processed,totalSongs,eta))

			if checkIndex > totalSongs then
				local totalLoaded = cachedTypes["TOTAL"] or 0
				local msPerStep = totalLoaded > 0 and (elapsed / totalLoaded * 1000) or 0
				self:GetParent():GetChild("CacheTime"):settext(string.format("CACHE TIME %0.3f s (%0.3f ms)",elapsed,msPerStep)):addy(-(#types + 3) * 10):diffusealpha(0.75)

				setenv("cacheing",false)
				stepsToCache = nil
				self:queuecommand("FinishUpdate")
			else
				self:sleep(1/60):queuecommand("CacheBatch")
			end
		end,
		FinishUpdateCommand=function(self)
			local output = ""
			local total = 0
			for i=1,#types do
				total = total + (cachedTimes[types[i]] or 0)
				output = addToOutput(output,(cachedTypes[types[i]] or 0).." ("..string.format("%0.3f",cachedTimes[types[i]] or 0).." s)","\n")
			end
			self:GetParent():GetChild("Cached"):settext(output.."\n\n"..cachedTypes["TOTAL"].." ("..string.format("%0.3f",total).." s)")
			checked = true
			updated = true
			self:queuecommand("Updated")
		end,
		UpdatedCommand=function(self)
			if FILEMAN.FlushDirCache then FILEMAN:FlushDirCache("/Cache/Steps/") end
			self:GetParent():GetChild("Cursor"):queuecommand("Ok"):diffusealpha(1)
			self:GetParent():GetChild("OK"):diffusealpha(1)
			if cancel then
				self:settext("The StepCache has been aborted!")
			else
				self:settext("The StepCache has been updated!")
			end
		end
	},
	Def.Sprite {
		Texture = THEME:GetPathG("ScreenPrompt","Cursor"),
		Name="Cursor",
		InitCommand=function(self) self:CenterX():y(SCREEN_CENTER_Y+SCREEN_CENTER_Y/3):zoom(WideScreenDiff()):diffusealpha(0) end,
		YesCommand=function(self) self:x(SCREEN_CENTER_X-SCREEN_CENTER_X/3) end,
		NoCommand=function(self) self:x(SCREEN_CENTER_X+SCREEN_CENTER_X/3) end,
		OkCommand=function(self) self:CenterX() end,
	},
	Def.BitmapText {
		File = "_r bold 30px",
		Name="OK",
		Text="OK",
		InitCommand=function(self) self:CenterX():y(SCREEN_CENTER_Y+SCREEN_CENTER_Y/3):zoom(WideScreenDiff()):diffusealpha(0) end,
	},
	Def.BitmapText {
		File = "_r bold 30px",
		Name="YES",
		Text="Yes",
		InitCommand=function(self) self:x(SCREEN_CENTER_X-SCREEN_CENTER_X/3):y(SCREEN_CENTER_Y+SCREEN_CENTER_Y/3):zoom(WideScreenDiff()):diffusealpha(0) end,
	},
	Def.BitmapText {
		File = "_r bold 30px",
		Name="NO",
		Text="No",
		InitCommand=function(self) self:x(SCREEN_CENTER_X+SCREEN_CENTER_X/3):y(SCREEN_CENTER_Y+SCREEN_CENTER_Y/3):zoom(WideScreenDiff()):diffusealpha(0) end,
	},
	Def.BitmapText {
		File = "_z 36px shadowx",
		Name="UpdateImminent",
		Text="Update imminent...",
		InitCommand=function(self) self:CenterX():y(SCREEN_CENTER_Y+SCREEN_CENTER_Y/3):zoom(0.6*WideScreenDiff()):diffusealpha(0) end,
	},
}