local function GetSimfileString(steps)
	local filename = steps:GetFilename()
	if not filename or filename == "" then return end

	local filetype = filename:match("[^.]+$"):lower()
	if filetype:sub(2,2) ~= "m" then return end

	local f = RageFileUtil.CreateRageFile()
	local contents

	if f:Open(filename, 1) then
		contents = f:Read()
		f:Close()
	end

	f:destroy()

	return contents, filetype
end

function splitByChunk(text, chunkSize)
	local s = {}
	for i=1, #text, chunkSize do
		s[#s+1] = text:sub(i,i+chunkSize - 1)
	end
	return s
end

function BMSParser(steps)
	local simfileString,filetype = GetSimfileString( steps )
	if simfileString then
		simfileString = simfileString:gsub('[\r\t\f\v ]+', '')
		local currentMeasure = -1
		local beatData = {}
		local actualBeatData = {}
		local holds = {}
		local lastHold = 0
		local scratch = 0
		local foot = 0
		local timing = {}
		local allRows = simfileString:gmatch("#(%w+):([%w]+)\n")
		local _allRows = simfileString:gmatch("#(%w+):([%w.]+)\n")
		local chords = {}
		for _measure,_rows in _allRows do
			if _measure:match("^%d%d%d%d%d$") then
				currentMeasure = math.floor(_measure/100)
				if timing[currentMeasure] then else timing[currentMeasure] = 1 end
				if tonumber(_measure) % 100 == 2 then
					timing[currentMeasure] = tonumber(_rows)
				end
			end
		end
		local actualBeat = 0
		local previousMeasure = 0
		for measure,rows in allRows do
			if measure:match("^%d%d%d%d%d$") then
				currentMeasure = math.floor(measure/100)
				if previousMeasure < currentMeasure then
					actualBeat = actualBeat + 4*(timing[currentMeasure-1] or 1)
					previousMeasure = currentMeasure
				end
				if tonumber(measure) % 100 > 10 and tonumber(measure) % 10 ~= 0 and tonumber(measure) % 100 < 30 then
					local currentRow = -1
					rows = splitByChunk(rows,2)
					for row in ivalues(rows) do
						currentRow = currentRow + 1
						if row ~= "00" then
							local beat = actualBeat+(currentRow/#rows*4)*(timing[currentMeasure] or 1)
							if actualBeatData[beat] then actualBeatData[beat][#actualBeatData[beat]+1] = tonumber(measure) % 100 else actualBeatData[beat] = {tonumber(measure) % 100} end
							beatData[beat] = (beatData[beat] or 0) + 1
							if tonumber(measure) % 10 == 6 and filetype ~= "pms" then
								scratch = scratch + 1
							elseif tonumber(measure) % 10 == 7 and filetype ~= "pms" then
								foot = foot + 1
							else
								chords[beat] = (chords[beat] or 0) + 1
							end
						end
					end
				end
				if tonumber(measure) % 100 > 50 and tonumber(measure) % 10 ~= 0 and tonumber(measure) % 100 < 70 then
					local currentRow = -1
					rows = splitByChunk(rows,2)
					for row in ivalues(rows) do
						currentRow = currentRow + 1
						if row ~= "00" then
							local beat = actualBeat+(currentRow/#rows*4)*(timing[currentMeasure] or 1)
							if actualBeatData[beat] then actualBeatData[beat][#actualBeatData[beat]+1] = tonumber(measure) % 100 else actualBeatData[beat] = {tonumber(measure) % 100} end
							local index = FindInTable(tonumber(measure) % 100, holds)
							if index then
								table.remove(holds, index)
								lastHold = beat
							else
								table.insert(holds, tonumber(measure) % 100)
								beatData[beat] = (beatData[beat] or 0) + 1
								if filetype ~= "pms" then
									if tonumber(measure) % 10 == 6 then
										scratch = scratch + 1
									elseif tonumber(measure) % 10 == 7 then
										foot = foot + 1
									else
										chords[beat] = (chords[beat] or 0) + 1
									end
								end
							end
						end
					end
				end
			end
		end
		return beatData, lastHold, scratch, foot, actualBeatData, chords
	end
end