-- repo-only: the field names and list layout below fit this site's resource
-- lists; the other notes sites keep further reading in each page.
-- {{< resources KEY >}} prints one list of learning resources from
-- chapters/data/resources.yml, which says what each field holds.
-- Pandoc reads the file as a metadata block, so names, notes and
-- descriptions can hold any Markdown.

local data_path = "chapters/data/resources.yml"
local resources

local function read_resources()
  local path = pandoc.path.join({ quarto.project.directory, data_path })
  local file = assert(io.open(path, "r"), "Cannot open " .. path)
  local text = file:read("a")
  file:close()
  return {
    lists = pandoc.read("---\n" .. text .. "\n---\n", "markdown").meta,
    text = text,
  }
end

-- The address of a resource. Reading it as Markdown could change a character,
-- so stop unless the result is what the file says.
local function address(item, text)
  local url = pandoc.utils.stringify(item.url)
  assert(
    text:find("url: " .. url .. "\n", 1, true),
    "Put quotes or escapes in " .. data_path .. " around the address " .. url
  )
  return url
end

local function heading(item, text)
  local name = pandoc.Inlines(item.name)
  local line = pandoc.Inlines({})
  if item.url then
    line:insert(pandoc.Link(name, address(item, text)))
  else
    line:extend(name)
  end
  if item.cite then
    local key = pandoc.utils.stringify(item.cite)
    line:insert(pandoc.Space())
    line:insert(pandoc.Cite(
      { pandoc.Str("[@" .. key .. "]") },
      { pandoc.Citation(key, "NormalCitation") }
    ))
  end
  if item.note then
    line:extend({ pandoc.Space(), pandoc.Str("(") })
    line:extend(item.note)
    line:insert(pandoc.Str(")"))
  end
  return line
end

local function bullet(item, text)
  local line = heading(item, text)
  if not item.about then
    return { pandoc.Plain(line) }
  end
  line:extend({ pandoc.Space(), pandoc.Str("-"), pandoc.Space() })
  -- The first paragraph joins the name, and a nested list follows it.
  local blocks = pandoc.Blocks(item.about)
  line:extend(blocks[1].content)
  blocks[1] = pandoc.Plain(line)
  return blocks
end

return {
  ["resources"] = function(args)
    resources = resources or read_resources()
    local key = pandoc.utils.stringify(args[1])
    local list = assert(
      resources.lists[key],
      data_path .. " has no list named " .. key
    )
    local bullets = {}
    for _, item in ipairs(list.items) do
      table.insert(bullets, bullet(item, resources.text))
    end
    return pandoc.BulletList(bullets)
  end,
}
