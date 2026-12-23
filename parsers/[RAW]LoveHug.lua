--[[
	LOVEHUG (lovehug.net) — RAW manga catalogue.

	Catalog: /manga-list.html?listType=pagination&page=N&...&sort=views|last_update|name&sort_type=ASC|DESC
	Card:    cover in style="background-image: url('...')", title in <div class="thumb_attr series-title"><a href="manga-<slug>.html" title="...">
	Pager:   numbered links "pagination&page=N"; the largest N is the last page.

	Genres:  mega-menu on every page -> dynamic Filters via prepareFilters().
	         620 items: <a class="dropdown-item genres-item" href=".../manga-list-genre-<slug>.html">Name</a>
	         Site semantics: genre=a,b,c = AND (intersection); ungenre=x,y = exclusion.
	         Maps onto checkcross: include -> genre=, exclude -> ungenre=.

	Chapters: the manga page's #list-chapter div is empty; chapters load via AJAX:
	          GET /app/manga/controllers/cont.Listchapter.php?slug=<slug>
	          slug = manga page name minus "manga-" prefix and ".html" suffix.
	          List is newest-first; reversed here to release order.

	Chapter page: lazy images <img class="chapter-img" ... data-src="https://ihlv1.xyz/...">
	          (data-src may contain trailing newlines — strip them).
]]
LoveHug = Parser:new("LoveHug", "https://lovehug.net", "RAW", "LOVEHUGRAW", 5)

local U = NoboruSupport or dofile("ux0:data/noboru/parsers/00_NoboruSupport.lua")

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

-- Genres start empty: prepareFilters() fills them from the live mega-menu.
LoveHug.Filters = { { Name = "Genres", Type = "checkcross", Tags = {}, Values = {} } }

local function mangaListLink(page, genre, ungenre, sort, sort_type)
	return string.format(
		"%s/manga-list.html?listType=pagination&page=%d&artist=&author=&group=&m_status=&name=&genre=%s&ungenre=%s&magazine=&sort=%s&sort_type=%s",
		"https://lovehug.net", page, genre or "", ungenre or "", sort or "views", sort_type or "DESC"
	)
end

local function searchLink(page, query)
	return string.format(
		"%s/manga-list.html?listType=pagination&page=%d&artist=&author=&group=&m_status=&name=%s&genre=&ungenre=&magazine=&sort=views&sort_type=DESC",
		"https://lovehug.net", page, U.encode(query)
	)
end

-- Largest page number in the numbered pager; nil when there is no pager.
local function lastPage(content)
	local last
	for n in content:gmatch("pagination&page=(%d+)") do
		n = tonumber(n)
		if not last or n > last then last = n end
	end
	return last
end

-- Parse the genre mega-menu into {slug, name} pairs, deduplicated by slug.
-- U.text already decodes entities and trims, so no extra stringify here.
local function parseGenres(content)
	local genres, seen = {}, {}
	for slug, name in content:gmatch('genres%-item" href="[^"]-manga%-list%-genre%-(.-)%.html"[^>]->([^<]-)</a>') do
		if slug:match("^[%w%-]+$") and not seen[slug] then
			seen[slug] = true
			genres[#genres + 1] = { slug = slug, name = U.text(name) }
		end
	end
	return genres
end

-- Dynamic genres: fetch the mega-menu from the catalog page and build a new
-- Filters table, assigned only after successful parsing (atomic replace).
function LoveHug:prepareFilters()
	local genres = parseGenres(U.request(mangaListLink(1, nil, nil, "views", "DESC")))
	assert(#genres > 0, "LoveHug: genre menu not found")
	local tags, values = {}, {}
	for _, g in ipairs(genres) do
		tags[#tags + 1] = g.name
		values[g.name] = g.slug
	end
	self.Filters = {
		{
			Name = "Genres",
			Type = "checkcross",
			Tags = tags,
			Values = values,
			Search = function(query)
				local all = parseGenres(U.request(mangaListLink(1, nil, nil, "views", "DESC")))
				return U.options(all, query)
			end
		}
	}
end

function LoveHug:getManga(link, dt)
	local content = U.request(link)
	local last = lastPage(content)
	dt.NoPages = not last or last <= 1
	for ImageLink, Link, Name in content:gmatch("background%-image: url%('([^']-)'%).-class=\"thumb_attr series%-title\">%s*<a href=\"(.-)\"[^>]->([^<]-)<") do
		dt[#dt + 1] = CreateManga(stringify(Name), Link, U.image(ImageLink, self.Link .. "/manga-list.html"), self.ID, self.Link .. "/" .. Link)
		coroutine.yield(false)
	end
end

function LoveHug:getPopularManga(page, dt)
	self:getManga(mangaListLink(page, nil, nil, "views", "DESC"), dt)
end

function LoveHug:getLatestManga(page, dt)
	self:getManga(mangaListLink(page, nil, nil, "last_update", "DESC"), dt)
end

function LoveHug:getAZManga(page, dt)
	self:getManga(mangaListLink(page, nil, nil, "name", "DESC"), dt)
end

-- Genre selection: include -> genre=a,b,c (site treats comma as AND),
-- exclude -> ungenre=x,y. Values are slugs from Filters.Values.
function LoveHug:searchManga(search, page, dt, tags)
	local genre, ungenre = "", ""
	if tags then
		local genres = tags["Genres"]
		if genres then
			local values = (self.Filters and self.Filters[1] and self.Filters[1].Values) or {}
			local inc, exc = {}, {}
			for _, v in ipairs(genres.include or {}) do inc[#inc + 1] = values[v] or v end
			for _, v in ipairs(genres.exclude or {}) do exc[#exc + 1] = values[v] or v end
			genre = table.concat(inc, ",")
			ungenre = table.concat(exc, ",")
		end
	end
	if search and search ~= "" then
		self:getManga(searchLink(page, search), dt)
	else
		self:getManga(mangaListLink(page, genre, ungenre, "views", "DESC"), dt)
	end
end

-- Chapters load via AJAX (the page's #list-chapter div is empty).
function LoveHug:getChapters(manga, dt)
	local slug = manga.Link:match("^manga%-(.+)%.[^/]*$") or manga.Link
	local content = U.request(string.format("%s/app/manga/controllers/cont.Listchapter.php?slug=%s", self.Link, slug))
	local t = {}
	for Link, Name in content:gmatch('<a href="(.-)" title="[^>]->[^<]-<li>%s*<div class="chapter%-name text%-truncate">([^<]-)</div>') do
		t[#t + 1] = { Name = stringify(Name), Link = Link, Pages = {}, Manga = manga }
	end
	assert(#t > 0, "LoveHug: chapters not found")
	-- The AJAX list is newest-first; reverse to release order (1st .. nth).
	for i = #t, 1, -1 do
		dt[#dt + 1] = t[i]
	end
end

-- Lazy images: data-src="https://ihlv1.xyz/..." (may contain trailing newlines).
function LoveHug:prepareChapter(chapter, dt)
	local content = U.request(self.Link .. "/" .. chapter.Link)
	for Link in content:gmatch('<img class="chapter%-img".-data%-src="([^"]-)"') do
		Link = Link:gsub("[\r\n]", ""):gsub("^%s+", ""):gsub("%s+$", "")
		if Link ~= "" then
			dt[#dt + 1] = U.image(Link, self.Link .. "/" .. chapter.Link)
		end
	end
end

function LoveHug:loadChapterPage(link, dt)
	dt.Link = link
end