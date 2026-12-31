-- repo-only: the languages and topics below are this site's.
-- {{< coverage >}} prints chapters/data/coverage.csv, which says what each
-- topic offers in each language, as a table with one row per topic.
-- The file has one row per page and language, and a topic can have several pages.
-- A cell links to each page that covers the topic in that language, and prints
-- "Not yet" when there is none. The status describes the page in its row:
--   examples: the page has a code block in that language
--   guidance: the page covers the language, with no code block in it
-- The render stops when a status and its page's code blocks disagree, and when
-- a page in the file has a code block in a language that it has no row for.
-- So the table cannot miss the first example that someone adds to a listed page.

local data_path = "chapters/data/coverage.csv"
local languages = { "R", "Python", "Julia" }
local labels = { examples = "Examples", guidance = "Guidance" }

local function read_file(path)
  local file = assert(io.open(path, "r"), "Cannot open " .. path)
  local text = file:read("a")
  file:close()
  return text
end

local function project_file(path)
  return pandoc.path.join({ quarto.project.directory, path })
end

-- Every row of the file, as a table from column name to text.
local function read_coverage()
  local blocks = pandoc.read(read_file(project_file(data_path)), "csv").blocks
  local tbl = pandoc.utils.to_simple_table(blocks[1])
  local names = tbl.headers:map(pandoc.utils.stringify)
  return tbl.rows:map(function(row)
    local entry = {}
    for i, cell in ipairs(row) do
      entry[names[i]] = pandoc.utils.stringify(cell)
    end
    return entry
  end)
end

-- A page's source, with each file that it includes put in place.
-- As in Quarto, an include that starts with a slash counts from the project's
-- top folder, and any other counts from the folder of the page itself, even
-- inside an included file.
local function read_page(page)
  local folder = pandoc.path.directory(page)
  local function read_source(path)
    local text = read_file(project_file(path)):gsub(
      "{{<%s*include%s+(%S+)%s*>}}",
      function(name)
        if name:sub(1, 1) == "/" then
          return read_source(name:sub(2))
        end
        return read_source(pandoc.path.join({ folder, name }))
      end
    )
    return text
  end
  return read_source(page)
end

local function has_example(text, language)
  return ("\n" .. text:lower()):find("\n%s*```+%s*{?%.?" .. language:lower() .. "[%s,}]") ~= nil
end

local function check_status(entry)
  assert(labels[entry.status], data_path .. " has an unknown status: " .. entry.status)
  local found = has_example(read_page(entry.page), entry.language)
  assert(
    found == (entry.status == "examples"),
    string.format(
      "%s says '%s' for %s on %s, but the page has %s code block in that language",
      data_path, entry.status, entry.language, entry.page, found and "a" or "no"
    )
  )
end

-- Stops when a listed page has a code block in a language with no row for it.
local function check_missing_rows(entries)
  local listed = {}
  for _, entry in ipairs(entries) do
    listed[entry.page .. " " .. entry.language] = true
  end
  for _, entry in ipairs(entries) do
    local text = read_page(entry.page)
    for _, language in ipairs(languages) do
      assert(
        listed[entry.page .. " " .. language] or not has_example(text, language),
        string.format(
          "%s has a %s code block, but %s has no %s row for that page",
          entry.page, language, data_path, language
        )
      )
    end
  end
end

-- One cell: a link for each entry of that topic and language.
local function cell(entries)
  if #entries == 0 then
    return { pandoc.Plain("Not yet") }
  end
  local inlines = pandoc.List()
  for i, entry in ipairs(entries) do
    if i > 1 then
      inlines:extend({ pandoc.Str(","), pandoc.Space() })
    end
    inlines:insert(pandoc.Link(labels[entry.status], entry.page))
  end
  return { pandoc.Plain(inlines) }
end

return {
  ["coverage"] = function()
    local entries = read_coverage()
    entries:map(check_status)
    check_missing_rows(entries)

    local topics = pandoc.List()
    for _, entry in ipairs(entries) do
      if not topics:includes(entry.topic) then
        topics:insert(entry.topic)
      end
    end

    local headers = { { pandoc.Plain("Topic") } }
    for _, language in ipairs(languages) do
      table.insert(headers, { pandoc.Plain(language) })
    end
    local rows = topics:map(function(topic)
      local row = { { pandoc.Plain(topic) } }
      for _, language in ipairs(languages) do
        table.insert(row, cell(entries:filter(function(entry)
          return entry.topic == topic and entry.language == language
        end)))
      end
      return row
    end)
    local aligns = pandoc.List(headers):map(function()
      return pandoc.AlignLeft
    end)
    return pandoc.utils.from_simple_table(
      pandoc.SimpleTable({}, aligns, { 0.34, 0.22, 0.22, 0.22 }, headers, rows)
    )
  end,
}
