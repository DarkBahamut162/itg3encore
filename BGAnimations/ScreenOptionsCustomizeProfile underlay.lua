local profile,master,profile_id,OF
local inputTypes = {"Keyboard Player","Pad Player","Controller Player"}
local isRemote = false
local token
local remoteProfile = ""
local remoteFolder = ""
local GS_
local state = ""
local code = ""
local url = ""
local checking = false
local showing = false

if getenv("EditUSBProfile") then
	GAMESTATE:LoadProfiles()
	master = getenv("EditUSBProfile")
	profile = PROFILEMAN:GetProfile(master)
	profile_id = nil
else
	if ThemePrefs.Get("EnableGrooveStats") or isOutFoxOnline() then GAMESTATE:LoadProfiles() end
	profile = GAMESTATE:GetEditLocalProfile()
	master = GAMESTATE:GetMasterPlayerNumber()
	profile_id = GAMESTATE:GetEditLocalProfileID()
end

local function checkSMY()
	STEPMANIAY:RefreshProfiles()
	local path = split("/",PROFILEMAN:LocalProfileIDToDir(profile_id))
	token = STEPMANIAY:GetProfileSessionToken(profile_id)
	local remote = FILEMAN:GetDirListing("/Save/StepManiaY/RemoteProfiles/",true,true)
	local current = path[#path-1]
	isRemote = false
	remoteFolder = ""
	for folder in ivalues(remote) do
		if FILEMAN:DoesFileExist(folder.."/kept.txt") then
			local kept = lua.ReadFile(folder.."/kept.txt")
			if kept == current then
				isRemote = true
				folder = split("/",folder)
				remoteFolder = folder[#folder]
				break
			end
		end
	end
end

local function updateCheck(profile_id)
	local state,code,url,err="","","",""
	if profile_id then
		for profile in ivalues(STEPMANIAY:GetProfiles()) do
			if profile.Id == profile_id then
				state = profile.State
				code = profile.Code
				url = profile.Url
				err = profile.Error
				remoteProfile = profile.DisplayName
			end
		end
	end
	return state,code,url,err
end

if ThemePrefs.Get("EnableGrooveStats") then
	local path
	if profile_id then
		path = "/Save/LocalProfiles/"..profile_id.."/GrooveStats.ini"
	else
		path = "@mc"..(master == PLAYER_1 and "1" or "2").."/"..PREFSMAN:GetPreference("MemoryCardProfileSubdir").."/GrooveStats.ini"
	end
	if path and FILEMAN:DoesFileExist(path) then
		local contents = IniFile.ReadFile(path)
		GS_ = {}
		for k,v in pairs(contents["GrooveStats"]) do
			if k == "ApiKey" then
				if string.len(v) ~= 64 then
					GS_.ApiKey = ""
				else
					GS_.ApiKey = v
				end
			elseif k == "Username" then
				GS_.Username = v
			elseif k == "IsPadPlayer" then
				if v == 1 then
					GS_.IsPadPlayer = true
				else
					GS_.IsPadPlayer = false
				end
			end
		end
	end
elseif isOutFoxOnline() then
	local path = PROFILEMAN:GetProfileDir("ProfileSlot_Player"..master:sub(-1)).."Type.ini"
	if FILEMAN:DoesFileExist(path) then
		OF = IniFile.ReadFile(path)
	end
elseif isStepManiaY() then
	checkSMY()
	state,code,url = updateCheck(profile_id)
end

local number_entry = new_numpad_entry{
	Name = "number_entry",
	InitCommand=function(self) self:diffusealpha(0):xy(_screen.cx,_screen.cy):zoom(WideScreenDiff_(16/10)) end,
	InvalidValueCommand=function(self) if isStepMania(20160400) then SCREENMAN:PlayInvalidSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"invalid")) end end,
	EntryDoneCommand=function(self) if isStepMania(20160400) then SCREENMAN:PlayStartSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"start")) end end,
	value_color = PlayerColor(master),
	cursor_draw = "first",
	cursor_color = PlayerDarkColor(master)
}

local function calc_list_pos(value,list)
	for i,entry in ipairs(list) do
		if entry.setting == value then return i end
	end
	return 1
end

local function item_value_to_text(item,value)
	if item.item_type == "bool" then
		if value then
			value = THEME:GetString("ScreenOptionsCustomizeProfile",item.true_text)
		else
			value = THEME:GetString("ScreenOptionsCustomizeProfile",item.false_text)
		end
	elseif item.item_type == "list" then
		local pos = calc_list_pos(value,item.list)
		return item.list[pos].display_name
	end
	return value
end

local char_list = {}

do
	local all_chars = CHARMAN:GetAllCharacters()
	for char in ivalues(all_chars) do
		char_list[#char_list+1] = {
			setting = char:GetCharacterID(),
			display_name = char:GetDisplayName()
		}
	end
end

local menu_items = {
	{
		name = "profile",
		question = "Set new profile name",
		get = "GetDisplayName",
		set = "SetDisplayName",
		item_type = "string",
	},{
		name = "highscore",
		question = "Set new highscore name",
		get = "GetLastUsedHighScoreName",
		set = "SetLastUsedHighScoreName",
		item_type = "string",
	},{
		name = "weight",
		get = "GetWeightPounds",
		set = "SetWeightPounds",
		item_type = "number",
		auto_done = 100
	},{
		name = "voomax",
		get = "GetVoomax",
		set = "SetVoomax",
		item_type = "number",
		auto_done = 100
	},{
		name = "birth_year",
		get = "GetBirthYear",
		set = "SetBirthYear",
		item_type = "number",
		auto_done = 1000
	},{
		name = "calorie_calc",
		get = "GetIgnoreStepCountCalories",
		set = "SetIgnoreStepCountCalories",
		item_type = "bool",
		true_text = "use_heart",
		false_text = "use_steps"
	},{
		name = "gender",
		get = "GetIsMale",
		set = "SetIsMale",
		item_type = "bool",
		true_text = "male",
		false_text = "female"
	}
}
if #char_list > 0 then
	menu_items[#menu_items+1] = {
		name = "character",
		get = "GetCharacter",
		set = "SetCharacter",
		item_type = "list",
		list = char_list
	}
end
if isOutFox() and profile_id then
	menu_items[#menu_items+1] = {
		name = "avatimg_edit",
		item_type = "menu",
		get = function()
			local ProfileImage = LoadModule("Config.Load.lua")("AvatarImage","/Save/LocalProfiles/"..profile_id.."/OutFoxPrefs.ini")
			return ProfileImage and string.gsub(ProfileImage,"/Appearance/Avatars/","") or "default"
		end,
		screen_name = "ScreenAvatarImageSelection"
	}
end
if isStepManiaY() then
	menu_items[#menu_items+1] = {
		name = "sync",
		get = function()
			if code ~= "" then return "Waiting | "..code end
			return token and "Linked" or "Unlinked"
		end,
		item_type = "sync"
	}
end
menu_items[#menu_items+1] = {
	name = "exit",
	item_type = "exit"
}

local menu_pos = 1
local menu_start = (SCREEN_CENTER_Y-36)*WideScreenSemiDiff_(16/10)
local menu_x = 100*WideScreenDiff_(16/10)
local value_x = SCREEN_RIGHT-500*WideScreenDiff_(16/10)
local fader
local cursor_on_menu = "main"
local menu_item_actors = {}
local menu_values = {}
local list_pos = 0
local active_list = {}
local left_showing = false
local right_showing = false

local function fade_actor_to(actor,alf)
	actor:stoptweening():linear(0.2):diffusealpha(alf)
end

local function update_menu_cursor()
	MESSAGEMAN:Broadcast("UpdateCursor",{ind=menu_pos})
end

local function update_list_cursor()
	local valactor = menu_values[menu_pos]
	valactor:playcommand("Set",{active_list[list_pos].display_name})
	if list_pos > 1 then
		if not left_showing then
			valactor:playcommand("ShowLeft")
			left_showing = true
		end
	else
		if left_showing then
			valactor:playcommand("HideLeft")
			left_showing = false
		end
	end
	if list_pos < #active_list then
		if not right_showing then
			valactor:playcommand("ShowRight")
			right_showing = true
		end
	else
		if right_showing then
			valactor:playcommand("HideRight")
			right_showing = false
		end
	end
end

local function exit_screen(newscreen)
	if newscreen then
		SCREENMAN:GetTopScreen():SetNextScreenName(newscreen)
	else
		if profile_id then
			PROFILEMAN:SaveLocalProfile(profile_id)
		else
			GAMESTATE:SaveProfiles()
			SCREENMAN:GetTopScreen():SetNextScreenName("ScreenOptionsManageUSBProfiles")
		end
	end
	SCREENMAN:GetTopScreen():StartTransitioningScreen("SM_GoToNextScreen")
	if isStepMania(20160400) then SCREENMAN:PlayStartSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"start")) end
end

local update = true

local function input(event)
	local pn = event.PlayerNumber
	if not pn then return false end
	if event.type == "InputEventType_Release" then return false end
	local button = event.GameButton
	if cursor_on_menu == "main" then
		if button == "Start" then
			local item= menu_items[menu_pos]
			if item.item_type == "bool" then
				local value = not profile[item.get](profile)
				menu_values[menu_pos]:playcommand("Set",{item_value_to_text(item,value)})
				profile[item.set](profile,value)
				MESSAGEMAN:Broadcast("Change")
			elseif item.item_type == "number" then
				update = false
				if isOutFoxV() or not isOutFox() then
					SCREENMAN:AddNewScreenToTop("ScreenTextEntry")
					local question = {
						Question = "Insert new value for "..string.gsub(" "..item.name,"%W%l",string.upper):sub(2),
						MaxInputLength = string.len(""..item.auto_done),
						InitialAnswer = profile[item.get](profile) == 0 and "" or profile[item.get](profile),
						OnOK = function(answer)
							if answer == "" then answer = "0" end
							profile[item.set](profile,answer)
							menu_values[menu_pos]:playcommand("Set",{item_value_to_text(item,answer)})
							update = true
						end,
						ValidateAppend = function(answer,append)
							return not ((answer == "" or answer == "0") and append == "0") and tonumber(append) ~= nil
						end,
						OnCancel = function()
							update = true
							if isStepMania(20160400) then SCREENMAN:PlayInvalidSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"invalid")) end
						end,
						FormatAnswerForDisplay = function(answer)
							return answer == "" and 0 or tonumber(answer)
						end
					}
					SCREENMAN:GetTopScreen():Load(question)
				else
					fade_actor_to(fader,0.8)
					fade_actor_to(number_entry.container,1)
					number_entry.value = profile[item.get](profile)
					number_entry.value_actor:playcommand("Set",{number_entry.value})
					number_entry.auto_done_value = item.auto_done
					number_entry.max_value = item.max
					number_entry:update_cursor(number_entry.cursor_start)
					number_entry.prompt_actor:playcommand("Set",{THEME:GetString("ScreenOptionsCustomizeProfile",item.name)})
					cursor_on_menu = "numpad"
				end
				if isStepMania(20160400) then SCREENMAN:PlayStartSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"start")) end
			elseif item.item_type == "string" then
				update = false
				SCREENMAN:AddNewScreenToTop("ScreenTextEntry")
				local question = {
					Question = item.question,
					MaxInputLength = 255,
					InitialAnswer = profile[item.get](profile),
					OnOK = function(answer)
						profile[item.set](profile,answer)
						if item.name == "profile" then MESSAGEMAN:Broadcast("ChangeProfile") end
						menu_values[menu_pos]:playcommand("Set",{item_value_to_text(item,answer)})
						update = true
					end,
					OnCancel = function()
						update = true
						if isStepMania(20160400) then SCREENMAN:PlayInvalidSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"invalid")) end
					end
				}
				SCREENMAN:GetTopScreen():Load(question)
				if isStepMania(20160400) then SCREENMAN:PlayStartSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"start")) end
			elseif item.item_type == "list" then
				cursor_on_menu = "list"
				active_list = menu_items[menu_pos].list
				list_pos = calc_list_pos(profile[menu_items[menu_pos].get](profile),active_list)
				update_list_cursor()
			elseif item.item_type == "menu" then
				exit_screen(item.screen_name)
			elseif item.item_type == "sync" then
				if not checking then
					if token and token ~= "" then
						STEPMANIAY:SignOutProfile(profile_id)
					else
						STEPMANIAY:StartProfileLink(profile_id)
					end
					checkSMY()
					checking = true
				end
			elseif item.item_type == "exit" then
				exit_screen()
			end
		elseif button == "Back" then
			exit_screen()
		else
			if button == "MenuLeft" or button == "MenuUp" then
				if menu_pos > 1 then
					menu_pos = menu_pos - 1
					update_menu_cursor()
					MESSAGEMAN:Broadcast("Next")
				else
					if isStepMania(20160400) then SCREENMAN:PlayInvalidSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"invalid")) end
				end
			elseif button == "MenuRight" or button == "MenuDown" then
				if menu_pos < #menu_items then
					menu_pos = menu_pos + 1
					update_menu_cursor()
					MESSAGEMAN:Broadcast("Next")
				else
					if isStepMania(20160400) then SCREENMAN:PlayInvalidSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"invalid")) end
				end
			end
		end
	elseif cursor_on_menu == "numpad" then
		local done= number_entry:handle_input(button)
		if done or button == "Back" then
			local item= menu_items[menu_pos]
			if button ~= "Back" then
				profile[item.set](profile,number_entry.value)
				menu_values[menu_pos]:playcommand("Set",{item_value_to_text(item,number_entry.value)})
			else
				update = true
				if isStepMania(20160400) then SCREENMAN:PlayCancelSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"Cancel")) end
			end
			fade_actor_to(fader,0)
			fade_actor_to(number_entry.container,0)
			cursor_on_menu = "main"
		elseif button == "Start" then
			update = true
			MESSAGEMAN:Broadcast("Change")
		elseif button == "MenuLeft" or button == "MenuUp" or button == "MenuRight" or button == "MenuDown" then
			MESSAGEMAN:Broadcast("Next")
		end
	elseif cursor_on_menu == "list" then
		if button == "MenuLeft" or button == "MenuUp" then
			if list_pos > 1 then list_pos = list_pos - 1 end
			update_list_cursor()
			menu_values[menu_pos]:playcommand("PressLeft")
		elseif button == "MenuRight" or button == "MenuDown" then
			if list_pos < #active_list then list_pos = list_pos + 1 end
			update_list_cursor()
			menu_values[menu_pos]:playcommand("PressRight")
		elseif button == "Start" or button == "Back" then
			if button ~= "Back" then
				profile[menu_items[menu_pos].set](profile,active_list[list_pos].setting)
			end
			local valactor = menu_values[menu_pos]
			left_showing = false
			right_showing = false
			valactor:playcommand("HideLeft")
			valactor:playcommand("HideRight")
			cursor_on_menu = "main"
		end
	end
end
local delta = 0
local mouseEnabled = ThemePrefs.Get("MouseEnabled")
local args = {
	Def.Actor{
		OnCommand=function()
			MESSAGEMAN:Broadcast("UpdateCursor",{ind=1})
			SCREENMAN:GetTopScreen():AddInputCallback(input)
		end,
		MouseWheelUpMessageCommand=function()
			if mouseEnabled and GetTimeSinceStart() - delta > 1/60 and update then
				delta = GetTimeSinceStart()
				if menu_pos > 1 then
					menu_pos = menu_pos - 1
					update_menu_cursor()
					MESSAGEMAN:Broadcast("Next")
				else
					if isStepMania(20160400) then SCREENMAN:PlayInvalidSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"invalid")) end
				end
			end
		end,
		MouseWheelDownMessageCommand=function()
			if mouseEnabled and GetTimeSinceStart() - delta > 1/60 and update then
				delta = GetTimeSinceStart()
				if menu_pos < #menu_items then
					menu_pos = menu_pos + 1
					update_menu_cursor()
					MESSAGEMAN:Broadcast("Next")
				else
					if isStepMania(20160400) then SCREENMAN:PlayInvalidSound() else SOUND:PlayOnce(THEME:GetPathS('Common',"invalid")) end
				end
			end
		end,
		OffCommand=function() SCREENMAN:GetTopScreen():RemoveInputCallback(input) end
	}
}

local itemspacing = 56/2

for i,item in ipairs(menu_items) do
	local item_y = menu_start + ((i-1) * itemspacing)
	local menuitemnew
	if item.get then
		local value_text = type(item.get) == "string" and item_value_to_text(item,profile[item.get](profile)) or item.get()
		local value_args = {
			Name = "value_" .. item.name,
			InitCommand=function(self)
				menu_values[i] = self
				self:x(value_x):diffusealpha(0):linear(0.2):diffusealpha(1)
			end,
			OffCommand=function(self) self:linear(0.2):diffusealpha(0) end,
			Def.BitmapText{
				Name = "val",
				Font = "Common Normal",
				Text = value_text,
				InitCommand=function(self) self:diffuse(Color.White):zoom(0.75*WideScreenDiff_(16/10)):horizalign(left) end,
				SetCommand=function(self,param) self:settext(param[1]) end
			}
		}
		if item.item_type == "sync" then
				value_args.StepManiaYChangedMessageCommand = function(self)
				self:GetChild("val"):playcommand("Set", {item.get()})
			end
		end
		if item.item_type == "list" then
			value_args[#value_args+1] = Def.ActorMultiVertex{
				InitCommand= function(self)
					self:SetVertices{
						{{-5,0,0},Color.White},
						{{0,-10,0},Color.White},
						{{0,10,0},Color.White}
					}:SetDrawState{Mode = "DrawMode_Triangles"}:x(-8):visible(false):playcommand("Set",{value_text})
				end,
				ShowLeftCommand=function(self) self:visible(true) end,
				HideLeftCommand=function(self) self:visible(false) end,
				PressLeftCommand=function(self) self:stoptweening():linear(0.2):zoom(2):linear(0.2):zoom(1) end
			}
			value_args[#value_args+1] = Def.ActorMultiVertex{
				InitCommand=function(self)
					self:SetVertices{
						{{5,0,0},Color.White},
						{{0,-10,0},Color.White},
						{{0,10,0},Color.White}
					}:SetDrawState{Mode = "DrawMode_Triangles"}:visible(false)
				end,
				SetCommand=function(self)
					local valw = self:GetParent():GetChild("val"):GetWidth()
					self:x(valw+8)
				end,
				ShowRightCommand=function(self) self:visible(true) end,
				HideRightCommand=function(self) self:visible(false) end,
				PressRightCommand=function(self) self:stoptweening():linear(0.2):zoom(2):linear(0.2):zoom(1) end
			}
		end
		menuitemnew = Def.ActorFrame(value_args)
	end

	args[#args+1] = Def.ActorFrame{
		InitCommand=function(self) self:y(item_y) end,
		UpdateCursorMessageCommand=function(self) self:stoptweening():smooth(0.2):y(menu_pos > 8 and item_y-(itemspacing*(menu_pos-8)) or item_y) end,
		Def.Quad{
			OnCommand=function(self) self:x(0):halign(0):zoomto(SCREEN_WIDTH,itemspacing-2):diffusealpha(0):linear(0.2):diffuse(color("#00000076")) end,
			OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
		},
		Def.ActorFrame{
			InitCommand=function(self) self:diffusealpha(0) end,
			OffCommand=function(self) self:linear(0.2):diffusealpha(0) end,
			UpdateCursorMessageCommand=function(self,param) self:stoptweening():linear(0.16):diffusealpha(param.ind == i and 1 or 0) end,
			Def.Quad {
				InitCommand=function(self)
					self:x(0):faderight(0.5):zoomto(SCREEN_WIDTH,2):halign(0):vertalign(top):y(-itemspacing/2):diffuse(PlayerColor(master)):diffuseleftedge(ColorLightTone(PlayerColor(master)))
				end
			},
			Def.Quad {
				InitCommand=function(self)
					self:x(0):faderight(0.5):zoomto(SCREEN_WIDTH,2):halign(0):vertalign(bottom):y(itemspacing/2):diffuse(ColorLightTone(PlayerColor(master))):diffuseleftedge(PlayerColor(master))
				end
			}
		},

		Def.BitmapText{
			Name = "menu_" .. item.name,
			Font = "Common Normal",
			Text = THEME:GetString("ScreenOptionsCustomizeProfile",item.name),
			InitCommand=function(self)
				menu_item_actors[i] = self
				self:x(value_x-16):diffuse(Color.White):horizalign(right):zoom(0.75*WideScreenDiff_(16/10)):diffusealpha(0):linear(0.2):diffusealpha(1)
			end,
			UpdateCursorMessageCommand=function(self,param) self:stoptweening():linear(0.16):diffusealpha(param.ind == i and 1 or 0.6) end,
			OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
		},
		menuitemnew
	}
end

local avatar = false
if (isOutFox() and profile_id) then avatar = LoadModule("Config.Load.lua")("AvatarImage","/Save/LocalProfiles/"..profile_id.."/OutFoxPrefs.ini") or false end
if not avatar then
	if profile_id then
		local path = ActorUtil.ResolvePath("/Save/LocalProfiles/"..profile_id.."/avatar",1,true) or ActorUtil.ResolvePath("/Save/LocalProfiles/"..profile_id.."/profile picture",1,true)
		if path and ActorUtil.GetFileType(path) == "FileType_Bitmap" then avatar = path end
	end
end

local AvI = avatar
local ProfileImage = AvI and AvI or THEME:GetPathG("UserProfile","generic icon")

args[#args+1] = Def.ActorFrame{
    Name = "InfoFrame",
	InitCommand=function(self) self:zoom(WideScreenDiff_(16/10)):addy(-6):queuecommand("Tick") end,
	TickCommand=function(self)
		if checking or state == "waiting" then
			local err = ""
			state,code,url,err = updateCheck(profile_id)
			if state == "waiting" and not showing then
				showing = true
				GAMESTATE:ApplyGameCommand("urlnoexit,"..url)
			elseif state == "signed_in" or state == "signed_out" then
				checking,showing,code,url = false,false,"",""
				checkSMY()
			elseif state == "failed" then
				checking,showing,state,code,url = false,false,"","",""
				SCREENMAN:SystemMessage(err ~= "" and err or "The sign-in didn't work.")
			end
			MESSAGEMAN:Broadcast("StepManiaYChanged")
		end
		self:sleep(0.5):queuecommand("Tick")
	end,
    OnCommand=function(self) self:diffusealpha(0):addy(-20):decelerate(0.2):addy(20):diffusealpha(1) end,
    OffCommand=function(self) self:accelerate(0.2):addy(-20):diffusealpha(0) end,
	Def.Quad{
		OnCommand=function(self) self:xy(0,136):halign(0):zoomto(SCREEN_WIDTH/WideScreenDiff_(16/10),itemspacing*4):diffusealpha(0):linear(0.2):diffuse(color("#00000076")) end,
		OffCommand=function(self) self:linear(0.2):diffusealpha(0) end
	},
    Def.Sprite{
		Condition=avatar and avatar ~= "",
        InitCommand=function(self) self:Load(ProfileImage) end,
        OnCommand=function(self) self:xy(38,136):halign(0):setsize(96,96) end
    },
	Def.BitmapText{
		Font = "Common Normal",
		Text = (profile_id and "" or "USB ").."Profile: "..profile:GetDisplayName(),
		OnCommand=function(self) self:xy((avatar and profile_id) and 150 or 50,100):halign(0):shadowlength(3) end,
		ChangeProfileMessageCommand=function(self) self:settext((profile_id and "" or "USB ").."Profile: "..profile:GetDisplayName()) end
	},
	Def.BitmapText{
		Font = "Common Normal",
		Text = "GUID: "..profile:GetGUID(),
		OnCommand=function(self) self:xy((avatar and profile_id) and 150 or 50,136):halign(0):shadowlength(3) end
	},
	Def.BitmapText{
		Font = "Common Normal",
		Text = Screen.String("TotalTime").. ": "..SecondsToHHMMSS(profile:GetTotalGameplaySeconds()),
		OnCommand=function(self) self:xy((avatar and profile_id) and 150 or 50,172):halign(0):shadowlength(3) end
	},
	Def.ActorFrame{
		Condition=ThemePrefs.Get("EnableGrooveStats") and GS_,
		Def.Sprite{
			InitCommand=function(self) self:Load(THEME:GetPathG("GS","OG")) end,
			OnCommand=function(self) self:xy(SCREEN_WIDTH-50,136):blend(Blend.Add):halign(1):setsize(128,128) end
		},
		Def.BitmapText{
			Font = "Common Normal",
			Text = GS_ and GS_.Username or "--empty--",
			OnCommand=function(self) self:xy(SCREEN_WIDTH-50,100):halign(1):shadowlength(3):diffuse(color("#37AAB6")) end
		},
		Def.BitmapText{
			Font = "Common Normal",
			Text = (GS_ and GS_.IsPadPlayer) and "Pad Player" or "Keyboard Player",
			OnCommand=function(self) self:xy(SCREEN_WIDTH-50,136):halign(1):shadowlength(3):diffuse(color("#37AAB6")) end
		},
		Def.BitmapText{
			Font = "Common Normal",
			Text = (GS_ and GS_.ApiKey ~= "") and GS_.ApiKey:sub(1,6).."..."..GS_.ApiKey:sub(-6) or "--empty--",
			OnCommand=function(self) self:xy(SCREEN_WIDTH-50,172):halign(1):shadowlength(3):diffuse(color("#37AAB6")) end
		}
	},
	Def.ActorFrame{
		Condition=isOutFoxOnline(),
		Def.Sprite{
			InitCommand=function(self) self:Load(THEME:GetPathG("OF","Online")):visible(profile_id ~= nil) end,
			OnCommand=function(self) self:xy(SCREEN_WIDTH-50,136):blend(Blend.Add):halign(1):setsize(128,128) end
		},
		Def.BitmapText{
			Font = "Common Normal",
			Text = (OF and OF.Online and OF.Online.InputType) and inputTypes[OF.Online.InputType+1] or "",
			OnCommand=function(self) self:xy(SCREEN_WIDTH-50,100):halign(1):shadowlength(3):diffuse(color("#AACCFF")) end
		},
		Def.BitmapText{
			Font = "Common Normal",
			Text = (OF and OF.Online and OF.Online.Registered) and "Registered" or "Not Registered",
			OnCommand=function(self) self:xy(SCREEN_WIDTH-50,(OF and OF.Online and OF.Online.InputType) and 136 or 118):halign(1):shadowlength(3):diffuse(color("#AACCFF")) end
		},
		Def.BitmapText{
			Font = "Common Normal",
			Text = (OF and OF.Online and OF.Online.Token ~= "") and OF.Online.Token:sub(1,6).."..."..OF.Online.Token:sub(-6) or "--empty--",
			OnCommand=function(self) self:xy(SCREEN_WIDTH-50,(OF and OF.Online and OF.Online.InputType) and 172 or 154):halign(1):shadowlength(3):diffuse(color("#AACCFF")) end
		}
	},
	Def.ActorFrame{
		Condition=isStepManiaY(),
		Def.Sprite{
			Texture = THEME:GetPathG("SMY","Online"),
			InitCommand=function(self)
				if isRemote then
					self:diffuseleftedge(Alpha(color("#00FFFF"),token and 1 or 0.5)):diffuserightedge(Alpha(color("#FF00FF"),token and 1 or 0.5))
				else
					self:diffuse(color("#FF0000"))
				end
			end,
			OnCommand=function(self) self:xy(SCREEN_WIDTH-30,136):blend(Blend.Add):halign(1):setsize(128,128) end,
			StepManiaYChangedMessageCommand=function(self) self:queuecommand("Init"):queuecommand("On") end
		},
		Def.BitmapText{
			Font = "Common Normal",
			InitCommand=function(self) self:settext(isRemote and "Remote "..(token and "& Linked" or "& Unlinked").." As" or "Local") end,
			OnCommand=function(self) self:xy(SCREEN_WIDTH-50,isRemote and 118 or 136):halign(1):shadowlength(3):diffuse(isRemote and Alpha(color("#00FFFF"),token and 1 or 0.5) or color("#FF0000")) end,
			StepManiaYChangedMessageCommand=function(self) self:queuecommand("Init"):queuecommand("On") end
		},
		Def.BitmapText{
			Font = "Common Normal",
			InitCommand=function(self) self:settext(isRemote and (remoteProfile ~= "" and remoteProfile or remoteFolder) or "") end,
			OnCommand=function(self) self:xy(SCREEN_WIDTH-50,154):halign(1):shadowlength(3):diffuse(Alpha(color("#FF00FF"),token and 1 or 0.5)) end,
			StepManiaYChangedMessageCommand=function(self) self:queuecommand("Init"):queuecommand("On") end
		}
	}
}

args[#args+1]= Def.Quad{
	Name = "fader",
	InitCommand=function(self)
		fader = self
		self:setsize(SCREEN_WIDTH,SCREEN_HEIGHT):Center():diffuse(Color.Black):diffusealpha(0)
	end
}

args[#args+1] = Def.Sound{
	File = THEME:GetPathS("ScreenOptions","change"),
	IsAction = true,
	ChangeMessageCommand=function(self) self:play() end
}

args[#args+1] = Def.Sound{
	File = THEME:GetPathS("ScreenOptions","next"),
	IsAction = true,
	NextMessageCommand=function(self) self:play() end
}

args[#args+1] = loadfile(THEME:GetPathB("ScreenWithMenuElements","underlay/_sides"))()
args[#args+1] = loadfile(THEME:GetPathB("ScreenWithMenuElements","underlay/_base"))()
args[#args+1] = loadfile(THEME:GetPathB("ScreenWithMenuElements","underlay/_expandtop"))()
args[#args+1] = number_entry:create_actors()

return Def.ActorFrame(args)
