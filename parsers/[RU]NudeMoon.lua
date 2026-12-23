NudeMoon = Parser:new("Nude-Moon", "https://g.nude-moon.fun", "RUS", "NUDEMOONRU", 8)
local U=NoboruSupport or dofile("ux0:data/noboru/parsers/00_NoboruSupport.lua")

NudeMoon.NSFW = true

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
	return U.request({Link=link,Header1="Referer: https://www.google.com/",Header2="Accept-Encoding: identity"})
end

-- Динамические теги: словарь тянется с /tags/ (чекбоксы value=слаг, текст=имя).
function NudeMoon:prepareFilters()
	local content = downloadContent(self.Link .. "/tags/")
	local genres = { Name = "Жанр", Type = "check", Tags = {}, Values = {} }
	local seen = {}
	for value, disp in content:gmatch("<input type='checkbox' name='tags%d+' value='([^']*)'><div class=\"checkbox__text\">(.-)</div>") do
		value = value:gsub("%s+$", "")
		disp = disp:gsub("<span class=['\"]small2['\"]>.-</span>", ""):gsub("^%s+", ""):gsub("%s+$", "")
		if disp ~= "" and not seen[disp] then
			seen[disp] = true
			genres.Tags[#genres.Tags + 1] = disp
			genres.Values[disp] = value
		end
	end
	assert(#genres.Tags > 0, "NudeMoon: genres not found")
	self.Filters = { genres }
end

function NudeMoon:getManga(link, dt, filter)
	local content = downloadContent(link)
	dt.NoPages = true
	local regex = '<td colspan.-<a[^>]-href="(.-)".-title%s*=%s*"(.-)".-src="(.-)"'
	if filter then
		regex = regex .. ".-tag%-links(.-)</span>"
	end
	for Link, Name, ImageLink, Tags in content:gmatch(regex) do
		local add = true
		if filter then
			local tags = {}
			for tag in Tags:gmatch("/tag/.->(.-)</a>") do
				tags[#tags + 1] = AnsiToUtf8(tag)
			end
			for k, v in pairs(filter[1]) do
				local found = false
				for _, tag in ipairs(tags) do
					if tag:lower() == v:lower() then
						found = true
						break
					end
				end
				if not found then
					add = false
					break
				end
			end
		end
		if add then
			dt[#dt + 1] = CreateManga(stringify(AnsiToUtf8(Name)), Link, ImageLink:find("^https") and ImageLink or (self.Link .. ImageLink), self.ID, self.Link .. Link)
		end
		dt.NoPages = false
		if add then
			coroutine.yield(false)
		end
	end
end

function NudeMoon:getLatestManga(page, dt)
	self:getManga(self.Link .. "/all_manga?rowstart=" .. ((page - 1) * 30), dt)
end

function NudeMoon:getPopularManga(page, dt)
	self:getManga(self.Link .. "/all_manga?views&rowstart=" .. ((page - 1) * 30), dt)
end

function NudeMoon:searchManga(data, page, dt, tags)
	-- Текстовый поиск (/search?stext=) на сайте требует авторизации:
	-- без логина сайт отдаёт страницу login_err.png вместо результатов.
	-- Теговый поиск (/tags/) работает без авторизации.
	local stext = {}
	if data == "" and tags and #tags > 0 and #tags[1] > 0 then
		local search = ""
		local values = self.Filters[1].Values
		for k, v in pairs(tags[1]) do
			search =
				search ..
				values[v]:gsub(" ", "_"):gsub(
					".",
					function(a)
						return "%" .. string.format("%x", string.byte(a))
					end
				) ..
					"_"
		end
		self:getManga(self.Link .. "/tags/" .. search .. "&rowstart=" .. ((page - 1) * 30), dt)
	else
		for c in it_utf8(data) do
			if utf8ascii[c] then
				stext[#stext + 1] = utf8ascii[c]
			else
				stext[#stext + 1] = c
			end
		end
		stext = table.concat(stext)
		self:getManga(self.Link .. "/search?stext=" .. stext .. "&rowstart=" .. ((page - 1) * 30), dt, tags)
	end
end

function NudeMoon:getChapters(manga, dt)
	local content = downloadContent(self.Link .. manga.Link)
	local link = content:match('"(/vse_glavy/[^"]-)"')
	if link then
		local t = {}
		self:getManga(self.Link .. link, t)
		for i = #t, 1, -1 do
			local m = t[i]
			dt[#dt + 1] = {
				Name = stringify(m.Name),
				Link = m.Link:gsub("^(/%d*)", "%1-online"),
				Pages = {},
				Manga = manga
			}
		end
	else
		dt[#dt + 1] = {
			Name = stringify(manga.Name),
			Link = manga.Link:gsub("^(/%d*)", "%1-online"),
			Pages = {},
			Manga = manga
		}
	end
end

function NudeMoon:prepareChapter(chapter, dt)
	local content = downloadContent(self.Link .. chapter.Link .. "?page=1")
	for link in content:gmatch("images%[%d-%].src = '(.-)';") do
		if link:find("^https") then
			dt[#dt + 1] = link
		else
			dt[#dt + 1] = self.Link .. link
		end
	end
end

function NudeMoon:loadChapterPage(link, dt)
	dt.Link = link
end
