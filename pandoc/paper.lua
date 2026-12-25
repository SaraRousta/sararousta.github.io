local function plain(value)
  if value == nil then return "" end
  if type(value) == "number" or type(value) == "string" then return tostring(value) end
  local target
  if pandoc.utils.type(value) == "Inlines" and #value == 1 and value[1].t == "Link" then
    target = value[1].target
  end
  return target or pandoc.utils.stringify(value)
end

local function inlines(value)
  if type(value) == "table" and pandoc.utils.type(value) == "Inlines" then return value end
  return pandoc.Inlines(plain(value))
end

local function paragraph(blocks, value)
  if plain(value) ~= "" then blocks:insert(pandoc.Para(inlines(value))) end
end

local function paper(data)
  local title, url = inlines(data.title), plain(data.url)
  if #title == 0 then error("Publication entries require a title") end
  local blocks = pandoc.Blocks({pandoc.Header(3, url ~= "" and {pandoc.Link(title, url)} or title)})

  local awards = data.awards or {}
  if type(awards) ~= "table" or pandoc.utils.type(awards) == "Inlines" then awards = {awards} end
  for _, award in ipairs(awards) do paragraph(blocks, award) end

  paragraph(blocks, data.authors)

  local venue, year, status = plain(data.venue or data.institution), plain(data.year), plain(data.status)
  local details = venue
  if year ~= "" then details = venue == "" and year or (venue .. " (" .. year .. ")") end
  if status ~= "" then details = details == "" and status or (details .. " · " .. status) end
  if details ~= "" then
    blocks:insert(pandoc.Div({pandoc.Para(inlines(details))}, {class = "publication-venue"}))
  end

  local links = pandoc.Inlines({})
  for _, file in ipairs(data.files or {}) do
    local label, src = plain(file.text), plain(file.src)
    if label ~= "" and src ~= "" then
      if #links > 0 then links:extend(pandoc.Inlines(" · ")) end
      links:insert(pandoc.Link(label, src))
    end
  end
  if #links > 0 then blocks:insert(pandoc.Div({pandoc.Para(links)}, {class = "publication-links"})) end
  return pandoc.Div(blocks, {class = "paper"})
end

function CodeBlock(block)
  local single = block.classes:includes("paper")
  if not single and not block.classes:includes("papers") then return end
  local data
  if block.classes:includes("yaml") then
    local meta = pandoc.read("---\n" .. block.text .. "\n---", "markdown").meta
    data = single and meta or meta.papers
  elseif block.classes:includes("json") then
    local source = block.text
    if single and not source:match("^%s*{") then source = "{" .. source .. "}" end
    if not single and not source:match("^%s*%[") then source = "[" .. source .. "]" end
    data = pandoc.json.decode(source)
  else
    return
  end
  if single then return paper(data) end
  local publications = pandoc.Blocks({})
  for _, entry in ipairs(data) do publications:insert(paper(entry)) end
  return publications
end
