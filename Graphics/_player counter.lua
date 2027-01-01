local player = ...
assert(player,"[Graphics/_player scores] player required")
local function avatarCheck()
	if hasAvatar(player) then
		return true
	elseif hasSLAvatar(player) then
		return true
	else
		return false
	end
end

local pos = avatarCheck() and 134 or 86
return Def.BitmapText {
	File = "_v 26px bold shadow",
	InitCommand=function(self) self:zoom(1/3):x(player == PLAYER_1 and pos or -pos):y(109):maxwidth(200):halign(player == PLAYER_1 and 0 or 1):valign(0):vertspacing(-6) end,
	OnCommand=function(self) self:addx(player == PLAYER_1 and -SCREEN_WIDTH or SCREEN_WIDTH):decelerate(0.75):addx(player == PLAYER_2 and -SCREEN_WIDTH or SCREEN_WIDTH) end,
	OffCommand=function(self) self:accelerate(0.75):addx(player == PLAYER_1 and -SCREEN_WIDTH or SCREEN_WIDTH) end,
	BeginCommand=function(self)
		local list = player == PLAYER_1 and P1 or P2
		local songCount = 0
		local stepCount = 0
		local played = {}
		for i,_ in pairs(list) do
			if i > 0 and Master[i] then
				local check = Master[i]["Title"]
				if Master[i]["Subtitle"] then check = addToOutput(check,Master[i]["Subtitle"]," ") end
				if not FindInTable(check,played) then played[#played+1] = check songCount = songCount + 1 end
				stepCount = stepCount + 1
			end
		end
		local textSong=songCount==1 and "Song" or "Songs"
		local textStep=stepCount==1 and "Chart" or "Charts"
		self:settext(songCount.." "..textSong.."\n"..stepCount.." "..textStep)
	end
}