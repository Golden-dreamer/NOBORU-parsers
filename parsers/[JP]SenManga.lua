SenManga = Parser:new("SenManga", "https://raw.senmanga.com", "JAP", "SENGMANGAJAP", 4)

-- Disabled: site became a JS SPA (raw.senmanga.com serves a 648-byte shell, no catalogue HTML);
-- parser needs JS support. Site is semi-working: /api/search ignores the query (same result for
-- any term), genre filter is ignored by the server, several order codes return HTTP 500.
SenManga.Disabled = true

local U = NoboruSupport

SenManga.Filters = {
	{
		Name = "Status",
		Type = "radio",
		Tags = {
			"All",
			"Ongoing",
			"Completed"
		},
		Default = "All"
	},
	{
		Name = "Type",
		Type = "radio",
		Tags = {
			"All",
			"Manga",
			"Manhwa",
			"Manhua",
			"Novel"
		},
		Default = "All"
	},
	{
		Name = "Order by",
		Type = "radio",
		Tags = {
			"A-Z",
			"Z-A",
			"Latest Update",
			"Latest Added",
			"Popular"
		}
	},
	{
		Name = "Genre",
		Type = "check",
		Tags = {
			"Action",
			"Adult",
			"Adventure",
			"Comedy",
			"Cooking",
			"Drama",
			"Ecchi",
			"Fantasy",
			"Gender Bender",
			"Harem",
			"Historical",
			"Horror",
			"Josei",
			"Light Novel",
			"Magazine",
			"Martial Arts",
			"Mature",
			"Music",
			"Mystery",
			"Psychological",
			"Romance",
			"School Life",
			"Sci-Fi",
			"Seinen",
			"Shoujo",
			"Shoujo Ai",
			"Shounen",
			"Shounen Ai",
			"Slice of Life",
			"Smut",
			"Sports",
			"Supernatural",
			"Tragedy",
			"Webtoons",
			"Yaoi",
			"Yuri"
		}
	}
}

SenManga.Orders = {
	["A-Z"] = "titleasc",
	["Z-A"] = "titlereverse",
	["Latest Update"] = "update",
	["Latest Added"] = "latest",
	["Popular"] = "popular",
}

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

function SenManga:getManga(link, dt, page, search)
	local content = downloadContent(link)
	local class = search and "series" or "border%-light"
	dt.NoPages = true
	for Link, ImageLink, Name in content:gmatch('class="item">.-href="[^"]-/([^/"]-)">.-src="([^"]-)".-series%-title">(.-)</div>') do
		dt[#dt + 1] = CreateManga(stringify(Name), Link, ImageLink:gsub("%%", "%%%%"), self.ID, self.Link.."/"..Link)
		coroutine.yield(false)
		dt.NoPages = false
	end
end

function SenManga:getPopularManga(page, dt)
	local result = U.requestJSON(self.Link .. "/api/directory?order=popular&page=" .. page)
	assert(type(result.series) == "table", "SenManga: directory API returned no series list")
	for _, item in ipairs(result.series) do
		if item.slug and item.title and item.cover then
			dt[#dt + 1] = CreateManga(item.title, item.slug, U.absolute(self.Link, item.cover), self.ID, self.Link .. "/manga/" .. item.slug)
			coroutine.yield(false)
		end
	end
	dt.NoPages = #dt == 0 or page >= (tonumber(result.totalPages) or page)
end

function SenManga:getLatestManga(page, dt)
	self:getManga(self.Link .. "/directory/last_update?page=" .. page, dt, page)
end

function SenManga:searchManga(search, page, dt, tags)
	local include = ""
	local status = ""
	local order = ""
	local type = ""
	if tags then
		order = self.Orders[tags["Order by"]] or ""
		for _, v in ipairs(tags["Genre"] or {}) do
			include = include .. "&genre%%5B%%5D=" .. v:gsub(" ", "+")
		end
		status = tags["Status"] ~= "All" and tags["Status"] or ""
		type = tags["Type"] ~= "All" and tags["Type"] or ""
	end
	self:getManga(self.Link .. "/search?s=" .. search .. "&author=&artist=" .. include .. "&status=" .. status .. "&released=&type="..type.."&page=" .. page .. "&order=" .. order, dt, page, true)
end

function SenManga:getChapters(manga, dt)
	local result = U.requestJSON(self.Link .. "/api/manga/" .. U.encode(manga.Link))
	assert(type(result.chapterList) == "table", "SenManga: API returned no chapter list")
	dt.Description = U.text(result.description)
	for i = #result.chapterList, 1, -1 do
		local item = result.chapterList[i]
		dt[#dt + 1] = {
			Name = item.title,
			Link = item.url,
			Pages = {},
			Manga = manga
		}
	end
end

function SenManga:prepareChapter(chapter, dt)
	local result = U.requestJSON(self.Link .. "/api/read/" .. U.encode(chapter.Manga.Link) .. "/" .. U.encode(chapter.Link))
	assert(type(result.pages) == "table", "SenManga: reader API returned no page list")
	for _, url in ipairs(result.pages) do
		dt[#dt + 1] = U.absolute(self.Link, url)
	end
end

function SenManga:loadChapterPage(link, dt)
	dt.Link = link
end
