HeavenManga = Parser:new("HeavenManga", "https://heavenmanga.com", "ESP", "HEAVENMANGAESP", 4)

local U = NoboruSupport

HeavenManga.NSFW = true

HeavenManga.Tags = {
	"Accion",
	"Adulto",
	"Artes Marciales",
	"Acontesimientos de la Vida",
	"Bakunyuu",
	"Gore",
	"Gender Bender",
	"Humor",
	"Harem",
	"Hentai",
	"Horror",
	"Historico",
	"Josei",
	"Loli",
	"Light",
	"Lucha Libre",
	"Manga",
	"Mecha",
	"Magia",
	"Manhwa",
	"Manhua",
	"Mature",
	"Misterio",
	"Mutantes",
	"Novela",
	"OneShot",
	"Psicologico",
	"Romance",
	"Recuentos de la vida",
	"Smut",
	"Shojo",
	"Shonen",
	"Seinen",
	"Shoujo",
	"Shounen",
	"Suspenso",
	"School Life",
	"SuperHeroes",
	"Supernatural",
	"Slice of Life",
	"Super Poderes",
	"Torneo",
	"Tragedia",
	"Transexual",
	"Vampiros",
	"Violencia",
	"Vida Pasadas",
	"Vida Cotidiana",
	"vida de escuela",
	"Webtoon",
	"Yaoi",
	"Yuri",
	"Sobrenatural",
	"hola",
	"Drama",
	"ecchi",
	"comedia",
	"Aventura",
	"Fantasia",
	"Demonios",
	"Superpoderes",
	"Deporte",
	"Ciencia Ficción",
	"Supervivencia",
	"Crimen",
	"Reencarnación",
	"Género Bender",
	"Apocalíptico",
	"Familia",
	"Militar",
	"Guerra",
	"Realidad",
	"Animación",
	"Musica"
}

HeavenManga.Keys = {
	["Accion"] = "/genero/accion.html",
	["Adulto"] = "/genero/adulto.html",
	["Artes Marciales"] = "/genero/artes-marciales.html",
	["Acontesimientos de la Vida"] = "/genero/acontesimientos-de-la-vida.html",
	["Bakunyuu"] = "/genero/bakunyuu.html",
	["Gore"] = "/genero/gore.html",
	["Gender Bender"] = "/genero/gender-bender.html",
	["Humor"] = "/genero/humor.html",
	["Harem"] = "/genero/harem.html",
	["Hentai"] = "/genero/hentai.html",
	["Horror"] = "/genero/horror.html",
	["Historico"] = "/genero/historico.html",
	["Josei"] = "/genero/josei.html",
	["Loli"] = "/genero/loli.html",
	["Light"] = "/genero/light.html",
	["Lucha Libre"] = "/genero/lucha-libre.html",
	["Manga"] = "/genero/manga.html",
	["Mecha"] = "/genero/mecha.html",
	["Magia"] = "/genero/magia.html",
	["Manhwa"] = "/genero/manhwa.html",
	["Manhua"] = "/genero/manhua.html",
	["Mature"] = "/genero/mature.html",
	["Misterio"] = "/genero/misterio.html",
	["Mutantes"] = "/genero/mutantes.html",
	["Novela"] = "/genero/novela.html",
	["OneShot"] = "/genero/oneshot.html",
	["Psicologico"] = "/genero/psicologico.html",
	["Romance"] = "/genero/romance.html",
	["Recuentos de la vida"] = "/genero/recuentos-de-la-vida.html",
	["Smut"] = "/genero/smut.html",
	["Shojo"] = "/genero/shojo.html",
	["Shonen"] = "/genero/shonen.html",
	["Seinen"] = "/genero/seinen.html",
	["Shoujo"] = "/genero/shoujo.html",
	["Shounen"] = "/genero/shounen.html",
	["Suspenso"] = "/genero/suspenso.html",
	["School Life"] = "/genero/school-life.html",
	["SuperHeroes"] = "/genero/superheroes.html",
	["Supernatural"] = "/genero/supernatural.html",
	["Slice of Life"] = "/genero/slice-of-life.html",
	["Super Poderes"] = "/genero/super-poderes.html",
	["Torneo"] = "/genero/torneo.html",
	["Tragedia"] = "/genero/tragedia.html",
	["Transexual"] = "/genero/transexual.html",
	["Vampiros"] = "/genero/vampiros.html",
	["Violencia"] = "/genero/violencia.html",
	["Vida Pasadas"] = "/genero/vida-pasadas.html",
	["Vida Cotidiana"] = "/genero/vida%20-cotidiana.html",
	["vida de escuela"] = "/genero/vida-de-escuela.html",
	["Webtoon"] = "/genero/webtoon.html",
	["Yaoi"] = "/genero/yaoi.html",
	["Yuri"] = "/genero/yuri.html",
	["Sobrenatural"] = "/genero/sobrenatural.html",
	["hola"] = "/genero/hola.html",
	["Drama"] = "/genero/drama.html",
	["ecchi"] = "/genero/ecchi.html",
	["comedia"] = "/genero/comedia.html",
	["Aventura"] = "/genero/aventura.html",
	["Fantasia"] = "/genero/fantasia.html",
	["Demonios"] = "/genero/demonios.html",
	["Superpoderes"] = "/genero/superpoderes.html",
	["Deporte"] = "/genero/deporte.html",
	["Ciencia Ficción"] = "/genero/ciencia-ficcion.html",
	["Supervivencia"] = "/genero/supervivencia.html",
	["Crimen"] = "/genero/crimen.html",
	["Reencarnación"] = "/genero/reencarnacion.html",
	["Género Bender"] = "/genero/genero-bender.html",
	["Apocalíptico"] = "/genero/apocaliptico.html",
	["Familia"] = "/genero/familia.html",
	["Militar"] = "/genero/militar.html",
	["Guerra"] = "/genero/guerra.html",
	["Realidad"] = "/genero/realidad.html",
	["Animación"] = "/genero/animacion.html",
	["Musica"] = "/genero/musica.html"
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

function HeavenManga:getManga(post, dt)
	local content = downloadContent(post)
	dt.NoPages = true
	for Name, Link, ImageLink in content:gmatch('"manga%-name">[\n%s]+(.-)[\n%s]+</div>.-href=".-%.com(/[^"]-)".-src=\'([^\']-)\'') do
		dt[#dt + 1] = CreateManga(stringify(Name), Link, ImageLink, self.ID, self.Link .. Link)
		dt.NoPages = false
		coroutine.yield(false)
	end
end

function HeavenManga:getPopularManga(page, dt)
	self:getManga(self.Link .. "/top?page=" .. page, dt)
end

function HeavenManga:getTagManga(page, dt, tag)
	self:getManga(self.Link .. tostring(self.Keys[tag]) .. "?page=" .. page, dt)
end

function HeavenManga:searchManga(search, page, dt)
	local content = downloadContent(self.Link .. "/buscar?query=" .. search)
	dt.NoPages = true
	for ImageLink, Link, Name in content:gmatch('item__content">.-src=\'([^\']-)\'.-<a href=".-%.com(/[^"]-)">(.-)</a>') do
		dt[#dt + 1] = CreateManga(stringify(Name), Link, ImageLink, self.ID, self.Link .. Link, self.Link .. Link)
	end
end

function HeavenManga:getChapters(manga, dt)
	local t = {}
	local start, length = 0, 50
	local seen = {}
	repeat
		-- The title page uses server-side DataTables. Bound each response rather than downloading every row at once.
		local content = downloadContent({
			Link = self.Link .. manga.Link .. "?start=" .. start .. "&length=" .. length,
			Header1 = "X-Requested-With: XMLHttpRequest"
		})
		local ok, result = pcall(U.decodeJSON, content)
		if not ok or type(result.data) ~= "table" or #result.data == 0 then break end
		local previousCount = #t
		for _, row in ipairs(result.data) do
			if type(row.slug) == "string" and row.slug ~= "" and not seen[row.slug] then
				seen[row.slug] = true
				local label = type(row.number) == "string" and row.number:match("<i>%s*([^<]-)%s*</i>")
				t[#t + 1] = {Name = U.text(label or row.slug), Link = "/" .. row.slug, Pages = {}, Manga = manga}
			end
		end
		if #t == previousCount then break end
		start = start + #result.data
	until start >= (tonumber(result.recordsFiltered) or start)
	table.sort(
		t,
		function(a, b)
			local num1 = tonumber(a.Name:match("([0-9.,]*)$") or "")
			local num2 = tonumber(b.Name:match("([0-9.,]*)$") or "")
			if num1 ~= nil and num2 ~= nil and num1 ~= num2 then
				return num1 < num2
			end
			if (num1 ~= nil) ~= (num2 ~= nil) then return num1 ~= nil end
			return (a.Name < b.Name)
		end
	)
	for i = 1, #t do
		dt[#dt + 1] = t[i]
	end
end

function HeavenManga:prepareChapter(chapter, dt)
	local content = downloadContent(self.Link .. chapter.Manga.Link .. chapter.Link)
	local button = content:match('<a%s+[^>]-id="leer"[^>]*>')
	local href = button and U.attr(button, "href")
	if not href or href == "" then return end
	content = downloadContent(U.absolute(self.Link, href))
	for Link in content:gmatch('"imgURL"%s*:%s*"([^"]+)"') do
		dt[#dt + 1] = U.absolute(self.Link, Link)
	end
end

function HeavenManga:loadChapterPage(link, dt)
	dt.Link = link
end
