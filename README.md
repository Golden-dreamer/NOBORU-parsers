# NOBORU - Parsers
This repo is created to store parsers for NOBORU app on PS vita
## Supported Parsers: 
| Different | Russian | English | Japan | Spanish | Portuguese | French | Turkish | Italian | Vietnamese | Polish | German | Brazil | Indonesian | Korean | Thai | Arab |
| :---------------------------: | :------------------: | :-------------------: | :-----------: | :-------------------: | :--------------: | :-------------------: | :-------------: | :-----------------: | :-------------: | :---------------: | :-----------------------: | :------------------: | :---------: | :------: | :----------------: | :------: |
|  | Desu |  | InManga (?) |  |  |  |  |  | Phoenix Scans [CF] | ~~NineManga Deutschland~~ | ~~NineManga Brazil~~ |  |  | CartoonClub-TH [CF] |  |  |  |
|  | MangaHub (Русский) |  | ~~SenManga~~ |  |  |  | ~~MangaDenizi~~ | ~~NineManga Italy~~ | TruyenQQ [429] |  |  |  |  |  | NiceOppai |  |
|  | MangaOneLove |  |  |  |  |  | ~~MangaTR~~ |  |  |  |  |  |  |  | ~~Oremanga~~ |  |
|  | ~~MintManga~~ |  |  | ~~MangaDoor~~ |  |  |  |  |  |  |  |  |  |  |  |
| LoveHug (?) | ~~NineManga Россия~~ | ~~MangaNelo~~ |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| MangaDex (?) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
|  | ~~SelfManga~~ | ~~MangaPanda~~ |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
|  | Манга-Тян! (?) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
|  | МангаПоиск |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
|  |  | MangaTown (?) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
|  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
|  |  | ReadComicsOnline [CF] |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
|  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
|  |  | ~~ReadComicOnlineTo~~ |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| **NSFW** | **NSFW** | **NSFW** | **NSFW** | **NSFW** | **NSFW** | **NSFW** | **NSFW** | **NSFW** | **NSFW** | **NSFW** | **NSFW** | **NSFW** | **NSFW** | **NSFW** | **NSFW** | **NSFW** |
|  | ~~AllHentai~~ |  |  | HeavenManga (?) |  |  |  |  |  |  |  |  |  |  |  |  |
|| ~~HentaiRead~~ [CF] | Nude-Moon (поиск по тексту требует авторизации на сайте) |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
| HentaiRead.moe | ~~Хентай-Тян!~~ |  |  | ~~DoujinHentai~~ [parked] |  |  |  |  |  |  |  |  |  |  |  |  |  |
| nhentai | ~~Яой-Тян!~~ | MyHentaiGallery [CF] |  |  |  |  |  |  |  |  |  |  |  |  |  |  |
|  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |  |

Status is based on the 2026-12-15 desktop parser report, with targeted follow-up checks noted below. A successful sample does not certify every mode or PS Vita compatibility.

- Unmarked: a catalogue, chapter and sample image format were verified. A range response may confirm the format without confirming the full download. Desu's search was also verified separately on saved site responses (20 results for `one`).
- `(?)`: part of the reading flow worked, but at least one stage failed or remains unverified. **Strikethrough**: not working in the report; unavailable or parked domains are not repair targets.
- `[untested]`: the harness did not reproduce the NOBORU runtime. DoujinHentai passes Lua 5.3 syntax checks; its domain is now parked (Sedo "domain for sale", NS ns2.tldparked.com), so the site was not validated and the parser is disabled.
- `[429]`: rate limited in the report. `[CF]`: Cloudflare challenge.

Connection timeouts are treated as unavailable for maintenance. HTTP 200 alone does not count: the configured Manga1000 address returned unrelated content, and the LoveHug address returned a differently branded catalogue. Manga1000 removed: manga1000.com now serves an unrelated account-selling shop with no traces of the original manga site. MangaEden and PervEden removed: www.mangaeden.com redirects to a casino page, www.perveden.com redirects to a domain parking service (parklogic).

Follow-up checks:

- MangaTown and InManga now produce valid image URLs. Their CDN responses began with JPEG bytes but timed out before the images finished downloading. NiceOppai's catalogue, chapter pagination and page URLs were verified; a range request confirmed JPEG bytes, not a full download.
- HeavenManga's search, chapter list and page URLs were verified; a range request confirmed JPEG bytes. Popular and genre listings were not restored. MangaOneLove's catalogue, filters, chapter list and full sample JPEG were verified after the BOM and reader fixes.
- SenManga's popular catalogue, chapters and page URLs were verified; a range request confirmed WebP. Search, genre filtering and latest updates were not restored. MangaTR's catalogue pagination was repaired, but the parser remains disabled because its reader is not verified.
- MangaDex's current API returned JSON (catalogue and tags verified; the legacy parser remains unavailable). Nude-Moon's catalogue, tags, chapter list, page URLs and a sample JPEG were verified on live responses (2026-12-23); the reading flow works. Note: the site requires login for text search (`/search?stext=` returns a login error page without a session); tag-based search (`/tags/`) works without login.
- NineHentai removed: domain 9hentai.to is parked ("coming soon"), .ru/.com are for sale, .net server does not respond. ReadComicOnlineTo removed: readcomiconline.li resolves to an Akamai edge that never completes the TLS handshake (TCP connects, handshake times out on all attempts), and Wayback shows the site degraded from June 2026 (404/503) to an unrelated redirect by October 2026. Komikid removed: komikid.com redirects to an unrelated Magic.ly link-in-bio page with no traces of the original manga site. Manga1000 removed: manga1000.com now serves an unrelated account-selling shop (no traces of the original manga site). TruyenQQ no longer crashes on an empty response; the live catalogue is still unavailable. The observed AllHentai and SelfManga redirects did not lead to usable catalogue responses. MangaEden and PervEden removed: www.mangaeden.com redirects to an unrelated casino page (no traces of the original manga site), www.perveden.com redirects to router.parklogic.com (domain parking).

## Requirements
  For better experience better to update SSL certificates see [iTLS-enso by SKGleba](https://github.com/SKGleba/iTLS-Enso)
  
  *be careful before installing*

## Cloudflare challenges
The report encountered challenges on HentaiRead (not HentaiRead.moe), MyHentaiGallery, Phoenix Scans, ReadComicsOnline, and CartoonClub-TH. These requests returned a challenge page instead of catalogue data; changing HTML selectors cannot fix that. No workaround is bundled.

## Manual Installation
  Throw `*.lua` file to `ux0:data/noboru/parsers/` and launch app

## Creating parsers
  Edit `parsers/*.lua` directly. Keep useful comments and formatting; this is the only parser directory. Publish the changes to `master`, then update catalogues in NOBORU. Parser-only edits do not require a new VPK.

  For understanding how to create parser you can check `parsers/[JP]SenManga.lua`, there all functions described and you can see how it all works.

## Tables
  ```Lua
  ---@param Name string
  ---@param Link string
  ---@param ImageLink string|table
  ---@param ParserID string
  ---@param RawLink string
  ---@return Manga table
  ---This function gives Manga table(see info about Manga table below)
  function CreateManga(Name, Link, ImageLink, ParserID, RawLink)

  Manga = {
	Name,      -- string Manga name
	Link,      -- string Link to the manga format isn't important (variable for parser)
	ImageLink, -- string or request table for the cover image
	ParserID,  -- string Parser's Unique key (used in saves)
	RawLink,   -- string Link for App (not important)
	Data       -- table to store manga data (for parser or other) 
  }
  
  Chapter = {
	Name,       -- string Chapter name
	Link,       -- var Link to the chapter format isn't important (variable for parser)
	Pages = {}, -- table (don't touch)
	Manga       -- table to Manga
  }
  ```
## Parser structure
  ```Lua
  ---@param name string
  ---@param link string
  ---@param language string
  ---@param uniqueID string
  ---@param version number
  ---@return Parser
  ---Creates parser
  function Parser:new(name, link, language, uniqueID, version)
  
  ---@param page integer
  ---@param dest_table table
  ---Adds popular manga(see Manga Table) to `dest_table`
  ---If page was last sets dest_table.NoPages to `true`
  function Parser:getPopularManga(page, dest_table)
  
  ---@param page integer
  ---@param dest_table table
  ---Adds latest manga(see Manga Table) to `dest_table`
  ---If page was last sets dest_table.NoPages to `true`
  function Parser:getLatestManga(page, dest_table)
  
  ---@param page integer
  ---@param dest_table table
  ---Adds manga(see Manga Table) in alphabet order to `dest_table`
  ---If page was last sets dest_table.NoPages to `true`
  function Parser:getAZManga(page, dest_table)

  ---@param page integer
  ---@param dest_table table
  ---@param letter string
  ---Adds manga(see Manga Table) started with selected `letter` to `dest_table`
  ---If page was last sets dest_table.NoPages to `true`
  ---ParserVar.Letters should be initialized
  ---example: MangaDoor.Letters = {"#", "A", "B", "C", "D", "E", "F", "G", "H", "I", "J", "K", "L", "M", "N", "O", "P", "Q", "R", "S", "T", "U", "V", "W", "X", "Y", "Z"}
  function Parser:getLetterManga(page, dest_table, letter)

  ---@param page integer
  ---@param dest_table table
  ---@param tag string
  ---Adds manga(see Manga Table) in alphabet order to `dest_table`
  ---If page was last sets dest_table.NoPages to `true`
  ---ParserVar.Tags should be initialized
  ---example: MangaDoor.Tags = {"Acción", "Aventura", "Comedia", "Drama", "Ecchi", "Fantasía", "Gender Bender", "Harem", "Histórico", "Horror", "Josei", "Artes Marciales", "Maduro", "Mecha", "Misterio", "One Shot", "Psicológico", "Romance", "Escolar", "Ciencia Ficción", "Seinen", "Shoujo", "Shoujo Ai", "Shounen", "Shounen Ai", "Recuentos de la vida", "Deportes", "Supernatural", "Tragedia", "Yaoi", "Yuri", "Demonios", "Juegos", "Policial", "Militar", "Thriller", "Autos", "Música", "Vampiros", "Magia", "Samurai", "Boys love", "Hentai"}
  function Parser:getTagManga(page, dest_table, tag)

  ---@param search string
  ---@param page integer
  ---@param dest_table table
  ---@param filter? table
  ---Adds searched manga(see Manga Table) with `search` string to `dest_table`
  ---If page was last sets dest_table.NoPages to `true`
  ---For `filter` example search for `checkcross` in `parsers/[DF]MangaDex2.lua` file
  function Parser:searchManga(search, page, dest_table, filter)
  
  ---@param manga table
  ---@param dest_table table
  ---Adds chapters(see Chapter Table) to dest_table in relese order (from 1st chapter to nth)
  function Parser:getChapters(manga, dest_table)
  
  ---@param chapter table
  ---@param dest_table table
  ---Adds links to all pages to dest_table
  function Parser:prepareChapter(chapter, dest_table)
  
  ---@param link string
  ---@param dest_table table
  ---Resolves `link` to an image URL (or request table) and saves it in dest_table.Link
  function Parser:loadChapterPage(link, dest_table)
 
  ```

## Fork runtime extensions

Return the original image URL and any request headers the site needs. NOBORU decodes the response bytes, not the URL suffix. JPEG, PNG, BMP and GIF are supported; static WebP also works with a WebP-capable build, with no change to the parser interface.

The existing parser methods above still apply. Keep the single readable version of each parser in `parsers/`. The app downloads these same Lua files directly from `parsers/` on `master`; no minification, compilation or copy to another directory is needed. Preserve parser IDs and increment the parser version when changing its behavior.

### Dynamic filters and large option lists

An optional `Parser:prepareFilters()` runs in a parser coroutine before catalogue loading. The app caches successful preparation for 30 minutes per session. Fetch dictionaries here, not while the parser file is being loaded. Build a new `Filters` table and assign it only after successful parsing; do not mutate the old filter/tag arrays in place.

A filter has `Name`, `Type` (`check`, `checkcross`, or `radio`), `Tags` (display names), and optional `Default`. `searchManga(search, page, dest_table, filter)` receives selections both by filter name and by position: arrays for checkboxes, `{include={}, exclude={}}` for checkcross, and a name for radio buttons.

For a large or remotely searched dictionary:

```lua
{
    Name = "Authors",
    Type = "check",
    Tags = {},
    Values = {},
    Search = function(query)
        return { { Name = "Display name", Value = "site-id-or-slug" } }
    end
}
```

`Search` is a plain function, not a method; it may yield and use the shared request helpers. Return up to 101 matches: the panel shows at most 100 new options, with the extra match indicating that the query should be refined. Already selected options and their `Values[name]` are retained. Read those values when building the site's actual query; do not assume that different sites share a tag-search syntax. Radio filters can use `EmptyOption` for a neutral choice. Option searches match the beginning of the name, ignoring ASCII and Russian letter case. Active options remain above the search row regardless of the query; recently disabled options follow them so they can be restored. Selecting an active radio option clears it when the filter defines `EmptyOption`.

All expanded filters have an in-list search row. Local filtering retains original option indexes. For large dictionaries, `NoboruSupport.termOptions(content, query)` scans a JSON `terms` array of `{name, slug, ...}` records without materializing the whole dictionary as Lua tables.

### Random and shared helpers

Optional `Parser:getRandomManga(page, dest_table)` enables the Random mode. Return ordinary manga entries and set `dest_table.NoPages=true` when there is no next page. Re-selecting Random requests a new result. If the first Random request returns exactly one entry, the app collects up to 24 distinct entries using fresh page-1 calls. Collection stops after 36 calls, five consecutive duplicate-only responses, an empty response or an error. Partial results remain visible and automatic pagination is disabled for that collection. A parser may lower the target with `RandomBatchSize`. Multi-entry Random responses retain their original pagination; other catalogue modes are unaffected.

`00_NoboruSupport.lua` provides `request`, `requestJSON`, `decodeJSON`, text/URL helpers and the option-search helpers. Requests accept a URL or a task link table with headers, cookies and POST data. Returned page/image links can also be tables such as `{Link=url, Header1="Referer: ..."}`. Attribute names passed to `U.attr` are Lua patterns: escape hyphens, e.g. `data%-src`.

Use Lua 5.3 for syntax checks. Respect the shared helpers' URL/POST length limits. The shared JSON decoder accepts a leading UTF-8 BOM and trailing NUL bytes, and uses byte offsets despite NOBORU's UTF-8 `string.sub` override.

`U.image(url, referer)` returns a request for the original URL with the parser's Referer. No image conversion service is required. Install a [WebP-capable NOBORU build](https://github.com/Golden-dreamer/NOBORU/releases) before refreshing catalogs that serve WebP. Older engines cannot display those images; AVIF and animated WebP are not supported. Check the response bytes: a `.jpg` URL can still serve WebP, gzip or HTML.