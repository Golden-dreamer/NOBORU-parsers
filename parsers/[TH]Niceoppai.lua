NiceOppai = Parser:new("NiceOppai", "https://www.niceoppai.net", "THA", "NICEOPPAITHA", 2)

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

function NiceOppai:getManga(link, dt)
    local content = downloadContent(link)
    for cover in content:gmatch('<div class="cover">(.-)</div>') do
        local href = cover:match('href="([^"]+)"')
        local slug = href and href:match('^https?://[^/]+/([^/]+)/$')
        local image, name = cover:match('<img class="cover__img" src="([^"]+)" alt="([^"]*)"')
        if slug and image and name ~= "" then
            dt[#dt + 1] = CreateManga(stringify(name), slug, image:gsub(' ', '%%20'), self.ID, href)
            coroutine.yield(false)
        end
    end
    local pager = content:match('<ul class="pgg">(.-)</ul>') or ""
    dt.NoPages = #dt == 0 or not pager:find('>Next</a>', 1, true)
end

function NiceOppai:getAZManga(page, dt)
    self:getManga(self.Link .. "/manga_list/all/any/name-az/" .. page .. "/", dt)
end

function NiceOppai:getLatestManga(page, dt)
    self:getManga(self.Link .. "/manga_list/all/any/last-updated/" .. page .. "/", dt)
end

function NiceOppai:getPopularManga(page, dt)
    self:getManga(self.Link .. "/manga_list/all/any/most-popular/" .. page .. "/", dt)
end

function NiceOppai:searchManga(search, page, dt)
    self:getManga(self.Link .. "/manga_list/search/" .. search .. "/most-popular/" .. page .. "/", dt)
end

function NiceOppai:getChapters(manga, dt)
    local t = {}
    local seen = {}
    local k = 1
    while true do
        local content = downloadContent(self.Link .. "/" .. manga.Link .. "/chapter-list/" .. k .. "/")
        local previousCount = #t
        for href, row in content:gmatch('<a class="chrow" href="([^"]+)"[^>]*>(.-)</a>') do
            local slug = href:match('/([^/]+)/$')
            local number = row:match('<div class="chrow__n">%s*(.-)%s*</div>')
            local title = row:match('<div class="chrow__t">%s*(.-)%s*</div>') or ""
            if slug and number and not seen[slug] then
                seen[slug] = true
                t[#t + 1] = {
                    Name = stringify(number .. (title ~= "" and " " .. title or "")),
                    Link = slug,
                    Pages = {},
                    Manga = manga
                }
            end
        end
        local pager = content:match('<ul class="pgg">(.-)</ul>') or ""
        if #t == previousCount or not pager:find('>Next</a>', 1, true) then
            break
        end
        k = k + 1
    end
    for i = #t, 1, -1 do
        dt[#dt + 1] = t[i]
    end
end

function NiceOppai:prepareChapter(chapter, dt)
    local content = downloadContent(self.Link .. "/" .. chapter.Manga.Link .. "/" .. chapter.Link .. "/")
    for Link  in content:gmatch('<center><img rel="noreferrer" src="([^"]-)"') do
        dt[#dt + 1] = Link:gsub("\\/", "/")
    end
end

function NiceOppai:loadChapterPage(link, dt)
    dt.Link = link
end
