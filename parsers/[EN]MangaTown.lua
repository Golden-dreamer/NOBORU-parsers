MangaTown = Parser:new("MangaTown", "https://www.mangatown.com", "ENG", "MANGATOWNEN", 6)
local U = NoboruSupport or dofile("ux0:data/noboru/parsers/00_NoboruSupport.lua")

local function radioFilter(name, options)
	local tags, values = {}, {}
	for _, option in ipairs(options) do
		tags[#tags + 1] = option[1]
		values[option[1]] = option[2]
	end
	return { Name = name, Type = "radio", Tags = tags, Values = values }
end

local staticCompleted = { { "Show All", "" }, { "Yes", "1" }, { "No", "0" } }

MangaTown.Filters = {}

local function stringify(string)
	return string:gsub(
		"&#([^;]-);",
		function(a)
			local number = tonumber("0" .. a) or tonumber(a)
			return number and u8c(number) or "&#" .. a .. ";"
		end
	):gsub(
		"&(.-);",
		function(a)
			return HTML_entities and HTML_entities[a] and u8c(HTML_entities[a]) or "&" .. a .. ";"
		end
	)
end

local function downloadContent(link)
	local f = {}
	Threads.insertTask(
		f,
		{
			Type = "StringRequest",
			Link = link,
			Table = f,
			Index = "text"
		}
	)
	while Threads.check(f) do
		coroutine.yield(false)
	end
	return f.text or ""
end

-- Fetch the real genre/demographic lists from the advanced search page.
-- Genres: <select name="genres[NAME]">; demographic: <input name="demographic" value="...">.
-- Build a new Filters table and assign it only after successful parsing (atomic replace).
function MangaTown:prepareFilters()
	local html = U.request(self.Link .. "/advsearch.htm")
	local genres = { Name = "Genres", Type = "checkcross", Tags = {}, Values = {} }
	local seen = {}
	for name in html:gmatch('name="genres%[([^%"]+)%]"') do
		if not seen[name] then
			seen[name] = true
			genres.Tags[#genres.Tags + 1] = name
			genres.Values[name] = name
		end
	end
	assert(#genres.Tags > 0, "MangaTown: genres not found")
	local demographic = { Name = "Demographic", Type = "radio", Tags = {}, Values = {} }
	local dseen = {}
	for value, label in html:gmatch('<input name="demographic"[^>]-value="([^"]*)"[^>]->%s*([^<]-)%s*</label>') do
		label = U.text(label)
		if label ~= "" and not dseen[label] then
			dseen[label] = true
			demographic.Tags[#demographic.Tags + 1] = label
			demographic.Values[label] = value
		end
	end
	assert(#demographic.Tags > 0, "MangaTown: demographic not found")
	self.Filters = {
		{ Name = "Demographic", Type = "radio", Tags = demographic.Tags, Values = demographic.Values },
		{ Name = "Genres", Type = "checkcross", Tags = genres.Tags, Values = genres.Values },
		radioFilter("Completed Series", staticCompleted)
	}
end

local function filterValue(self, name, label)
	for _, f in ipairs(self.Filters or {}) do
		if f.Name == name then return (f.Values or {})[label] end
	end
	return nil
end

function MangaTown:getManga(link, dt)
	local content = downloadContent(link)
	dt.NoPages = true
	for Link, Name, ImageLink in content:gmatch('<a class="manga_cover" href="([^"]-)" title="([^>]-)">%s*<img src="([^"]-)"') do
		dt[#dt + 1] = CreateManga(stringify(Name), Link, {Link = ImageLink, Header1 = "Referer: https://www.mangatown.com"}, self.ID, self.Link .. Link)
		dt.NoPages = false
		coroutine.yield(false)
	end
end

function MangaTown:getPopularManga(page, dt)
	self:getManga(self.Link .. "/hot/" .. page .. ".htm", dt)
end

function MangaTown:getLatestManga(page, dt)
	self:getManga(self.Link .. "/new/" .. page .. ".htm", dt)
end

function MangaTown:searchManga(search, page, dt, tags)
	local query = "page=" .. page .. "&name=" .. search:gsub(" ", "+")
	if tags then
		local Genres = tags["Genres"]
		if Genres then
			for _, v in ipairs(Genres.include) do
				query = query .. "&" .. "genres%5B" .. v:gsub(" ", "+") .. "%5D=1"
			end
			for _, v in ipairs(Genres.exclude) do
				query = query .. "&" .. "genres%5B" .. v:gsub(" ", "+") .. "%5D=2"
			end
		end
		local Demographic = tags["Demographic"]
		local demo = Demographic and filterValue(self, "Demographic", Demographic)
		if demo and demo ~= "" then
			query =
				query ..
				"&" ..
				"demographic=" ..
				demo:gsub(
					"[^a-zA-Z]",
					function(a)
						return string.format("%%%x", string.byte(a))
					end
				)
		end
		local isCompleted = tags["Completed Series"]
		local done = isCompleted and filterValue(self, "Completed Series", isCompleted)
		if done and done ~= "" then
			query = query .. "&" .. "is_completed=" .. done
		end
	end
	self:getManga(self.Link .. "/search?" .. query, dt)
end

function MangaTown:getChapters(manga, dt)
	local content = downloadContent(self.Link .. manga.Link)
	local t = {}
	local description = (content:match('id="show"[^>]->(.-)<a') or "")
	dt.Description = stringify(description)
	for Link, Name, SubName in content:gmatch('href="([^"]-)" name=".-">%s*(.-)%s*</a>(.-)</li>') do
		SubName = SubName:gsub('<span class="time">(.-)</span>', ""):gsub("<[^>]->", ""):gsub(" +", " ")
		if SubName ~= " " and SubName ~= "" then
			Name = Name .. " -" .. SubName
		end
		t[#t + 1] = {
			Name = stringify(Name),
			Link = Link,
			Pages = {},
			Manga = manga
		}
	end
	for i = #t, 1, -1 do
		dt[#dt + 1] = t[i]
	end
end

function MangaTown:prepareChapter(chapter, dt)
	local count = downloadContent(self.Link .. chapter.Link .. "1.html"):match("total_pages = (.-);") or 0
	for i = 1, count do
		dt[i] = self.Link .. chapter.Link .. i .. ".html"
	end
end

function MangaTown:loadChapterPage(link, dt)
	local image = downloadContent(link):match('img src="(//[^"]+)"')
	if image then
		dt.Link = {Link = "https:" .. image, Header1 = "Referer: https://www.mangatown.com"}
	end
end