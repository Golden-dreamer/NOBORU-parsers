if Settings.Version > 0.32 then
	MangaTR = Parser:new("MangaTR", "https://manga-tr.com", "TUR", "MANGATRTR", 1)

	-- The paginated catalogue works, but the chapter reader has not been verified.
	MangaTR.Disabled = true
	local U = NoboruSupport

	local notify = false

	local function stringify(string)
		if not u8c then
			if not notify then
				Notifications.push("Please update app, to see fixed titles")
				notify = true
			end
			return string
		end
		return string:gsub(
			"&#([^;]-);",
			function(a)
				local number = tonumber("0" .. a) or tonumber(a)
				return number and u8c(number) or "&#" .. a .. ";"
			end
		)
	end

	local function downloadContent(link)
		local file = {}
		Threads.insertTask(
			file,
			{
				Type = "StringRequest",
				Link = link,
				Table = file,
				Index = "string"
			}
		)
		while Threads.check(file) do
			coroutine.yield(false)
		end
		return file.string or ""
	end

	function MangaTR:getManga(link, dest_table)
		local content = downloadContent(link)
		for anchor, cover in content:gmatch('(<a%s+[^>]-class="media%-card__cover%-link"[^>]*>)(.-)</a>') do
			local href = U.attr(anchor, "href")
			local img = cover:match('<img%s+[^>]*>') or ""
			local image, name = U.attr(img, "src"), U.attr(img, "alt")
			if href and image and name then
				local manga = CreateManga(U.text(name), href, U.absolute(self.Link .. "/", image), self.ID, U.absolute(self.Link .. "/", href))
				if manga then dest_table[#dest_table + 1] = manga end
				coroutine.yield(false)
			end
		end
		local pager = content:match('<div class="pagination%-wrap">(.-)</div>') or ""
		dest_table.NoPages = #dest_table == 0 or not pager:match('>%s*›%s*</a>')
	end

	function MangaTR:getPopularManga(page, dest_table)
		self:getManga(self.Link .. "/manga-list-sayfala.html?sort=views&sort_type=DESC&page=" .. page, dest_table)
	end

	function MangaTR:getLatestManga(page, dest_table)
		self:getManga(self.Link .. "/manga-list-sayfala.html?sort=last_update&sort_type=DESC&page=" .. page, dest_table)
	end

	if not u8c then
		function MangaTR:searchManga(search, page, dest_table)
			Notifications.push("Parser don't support search feature")
			Notifications.push("Please update App")
		end
	end

	function MangaTR:getChapters(manga, dest_table)
		local content = downloadContent(self.Link .. "/" .. manga.Link)
		local fetch_link = content:match('(/cek/fetch_pages_manga%.php%?manga_cek=.-)"')
		local t = {}
		local page = 1
		while true do
			local file = {}
			Threads.insertTask(
				file,
				{
					Type = "StringRequest",
					Link = self.Link .. fetch_link,
					Table = file,
					Index = "string",
					PostData = "page=" .. page,
					HttpMethod = POST_METHOD,
					Header1 = "X-Requested-With:XMLHttpRequest"
				}
			)
			while Threads.check(file) do
				coroutine.yield(false)
			end
			page = page + 1
			content = file.string or ""
			local continue = true
			for Link, Name in content:gmatch('class="table%-bordered">.-href=\'(%S-)\'><b>(.-)<') do
				t[#t + 1] = {
					Name = stringify(Name),
					Link = Link,
					Pages = {},
					Manga = manga
				}
				continue = false
			end
			if continue then
				break
			end
		end
		for i = #t, 1, -1 do
			dest_table[#dest_table + 1] = t[i]
		end
	end

	function MangaTR:prepareChapter(chapter, dest_table)
		local content = downloadContent(self.Link .. "/" .. chapter.Link)
		content = content:match('class="label.-</select')
		if content then
			local t = dest_table
			for link in content:gmatch('value="(%S-)"[^>]->%d') do
				t[#t + 1] = link
			end
		end
	end

	function MangaTR:loadChapterPage(link, dest_table)
		local content = downloadContent(self.Link .. "/" .. link)
		local new_link = content:match("<img src='([^']-)' class='chapter%-img'>"):match("%S+") or ""
		if new_link:match("^http") then
			dest_table.Link = new_link
		else
			dest_table.Link = self.Link .. "/" .. new_link
		end
	end
end
