local pages = {
  {"index", "About", "/"}, {"news", "News", "/news/"},
  {"publications", "Publications", "/publications/"},
  {"teaching", "Teaching", "/teaching/"}, {"talks", "Talks", "/talks/"},
  {"activities", "Activities", "/activities/"}, {"links", "Links", "/links/"}
}

local profiles = {
  "orcid", "dblp", "hal", "scholar", "github", "gitlab",
  "bitbucket", "mastodon", "bluesky", "linkedin"
}

local function collect(blocks, class, key)
  local entries, intro = {}, pandoc.Blocks({})
  for _, block in ipairs(blocks) do
    if block.t == "Div" and block.classes:includes(class) then
      local value = block.attributes[key] or ""
      local year, month, day = value:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
      if year then
        local date = os.time({year = tonumber(year), month = tonumber(month), day = tonumber(day)})
        if os.date("%Y-%m-%d", date) ~= value then year = nil end
      end
      if not year then error(class .. " requires a valid " .. key .. " in YYYY-MM-DD format") end
      entries[#entries + 1] = {block = block, date = value, year = year, order = #entries}
    else
      intro:insert(block)
    end
  end
  table.sort(entries, function(a, b)
    if a.date == b.date then return a.order < b.order end
    return a.date > b.date
  end)
  return entries, intro
end

local function date_label(date, label)
  return pandoc.Inlines({
    pandoc.RawInline("html", '<time class="entry-date" datetime="' .. date .. '">'),
    pandoc.Str(label or date),
    pandoc.RawInline("html", "</time>")
  })
end

local function by_year(entries, class, format)
  local groups, items, year = pandoc.Blocks({}), nil, nil
  local function finish_year()
    groups:insert(pandoc.Div({
      pandoc.Header(2, year, pandoc.Attr(class .. "-" .. year)),
      pandoc.BulletList(items)
    }, {class = class .. "-year"}))
  end
  for _, entry in ipairs(entries) do
    if entry.year ~= year then
      if items then finish_year() end
      year, items = entry.year, pandoc.List()
    end
    items:insert({format(entry)})
  end
  if items then finish_year() end
  return groups
end

local function render_news(blocks)
  local entries, intro = collect(blocks, "news-entry", "date")
  local used = {}
  local groups = by_year(entries, "news", function(entry)
    local block = entry.block
    local id = block.identifier
    if not id:match("^[a-z][a-z0-9-]*$") or used[id] then
      error("Each news entry needs a unique lowercase identifier: " .. id)
    end
    used[id] = true
    local date = entry.date
    local year, month, day = date:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
    local label = os.date("%d %B %Y", os.time({
      year = tonumber(year), month = tonumber(month), day = tonumber(day)
    })):gsub("^0", "")
    local lead = pandoc.Inlines({pandoc.Link(date_label(date, block.attributes.label or label), "#" .. id), pandoc.Str(":"), pandoc.Space()})
    local first = block.content[1]
    if first and first.t == "Header" then
      lead:insert(pandoc.Strong(first.content))
      block.content:remove(1)
      block.content:insert(1, pandoc.Para(lead))
    elseif first and (first.t == "Para" or first.t == "Plain") then
      lead:extend(first.content)
      first.content = lead
      block.content[1] = first
    else
      block.content:insert(1, pandoc.Para(lead))
    end
    block.attributes.date = nil
    block.attributes.label = nil
    return block
  end)
  intro:insert(pandoc.Div(groups, pandoc.Attr("news-entries")))
  return intro
end

local function render_teaching(blocks)
  local entries, intro = collect(blocks, "course", "date")
  for _, entry in ipairs(entries) do
    local block = entry.block
    local label = date_label(entry.date, block.attributes.label)
    block.attributes.date = nil
    block.attributes.label = nil
    local term = pandoc.Div({pandoc.Plain(label)}, {class = "teaching-term"})
    intro:insert(pandoc.Div({term, block}, {class = "teaching-row"}))
  end
  return intro
end

local function render_talks(blocks)
  local entries, intro = collect(blocks, "talk", "date")
  for _, entry in ipairs(entries) do
    local block = entry.block
    local month = tonumber(entry.date:sub(6, 7))
    local year = tonumber(entry.year)
    local label = os.date("%b %Y", os.time({
      year = year,
      month = month,
      day = 1
    }))
    local date = pandoc.Div(
      {pandoc.Plain(date_label(entry.date, label))},
      {class = "talk-date"}
    )
    block.attributes.date = nil
    block.attributes.label = nil
    intro:insert(pandoc.Div({date, block}, {class = "talk-row"}))
  end
  return intro
end

function Pandoc(doc)
  local meta = doc.meta
  local page = pandoc.utils.stringify(meta.page)
  local nav = pandoc.MetaList({})
  for _, item in ipairs(pages) do
    local active = item[1] == page
    nav:insert(pandoc.MetaMap({label = item[2], url = item[3], active = active}))
    if active then
      local name = pandoc.utils.stringify(meta.author or "")
      meta["page-heading"] = item[2]
      meta.title = name ~= "" and (item[2] .. " – " .. name) or item[2]
      if meta["site-url"] then
        meta["og-url"] = pandoc.utils.stringify(meta["site-url"]):gsub("/$", "") .. item[3]
      end
    end
  end
  meta.navigation = nav
  for _, key in ipairs(profiles) do
    if meta[key] and pandoc.utils.stringify(meta[key]) ~= "" then meta["has-profiles"] = true end
  end
  meta["show-profile"] = meta["has-profiles"]
  for _, key in ipairs({"author", "picture", "shortbio", "affiliation", "pronouns", "location", "email", "cv-url"}) do
    if meta[key] and pandoc.utils.stringify(meta[key]) ~= "" then meta["show-profile"] = true end
  end
  if page == "editing" then
    meta["page-heading"] = "Editing guide"
    meta.title = "Editing guide"
    if meta["site-url"] then
      meta["og-url"] = pandoc.utils.stringify(meta["site-url"]):gsub("/$", "") .. "/editing/"
    end
    if doc.blocks[1] and doc.blocks[1].t == "Header" and doc.blocks[1].level == 1 then
      doc.blocks:remove(1)
    end
  elseif page == "news" then
    meta["news-page"] = true
    doc.blocks = render_news(doc.blocks)
  elseif page == "teaching" then
    doc.blocks = render_teaching(doc.blocks)
  elseif page == "talks" then
    doc.blocks = render_talks(doc.blocks)
  end
  return doc
end

