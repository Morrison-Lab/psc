-- repo-only: the languages and topics below are this site's.
-- {{< coverage >}} prints chapters/data/coverage.csv, which says what each
-- topic offers in each language, as a table with one row per topic.
-- Each cell links to one page, and its status describes that page.
-- The file has one row per topic and language; a pair with no row prints
-- "Not yet". The status is one of these:
--   examples: the page has a code block in that language
--   guidance: the page covers the language, with no code block in it
-- The render stops when a status and its page's code blocks disagree, and when
-- a page in the file has a code block in a language that its topic has no row
-- for. So a cell cannot still say "Not yet" after someone adds an example.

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

-- `rows` holds the topic's row for each language that has one.
local function check_missing_rows(entry, rows)
  local text = read_page(entry.page)
  for _, language in ipairs(languages) do
    assert(
      rows[language] or not has_example(text, language),
      string.format(
        "%s has a %s code block, but %s has no %s row for '%s'",
        entry.page, language, data_path, language, entry.topic
      )
    )
  end
end

local function cell(entry)
  if not entry then
    return { pandoc.Plain("Not yet") }
  end
  return { pandoc.Plain(pandoc.Link(labels[entry.status], entry.page)) }
end

return {
  ["coverage"] = function()
    local topics, entries = pandoc.List(), {}
    for _, entry in ipairs(read_coverage()) do
      check_status(entry)
      if not entries[entry.topic] then
        topics:insert(entry.topic)
        entries[entry.topic] = {}
      end
      entries[entry.topic][entry.language] = entry
    end
    for _, rows in pairs(entries) do
      for _, entry in pairs(rows) do
        check_missing_rows(entry, rows)
      end
    end

    local headers = { { pandoc.Plain("Topic") } }
    for _, language in ipairs(languages) do
      table.insert(headers, { pandoc.Plain(language) })
    end
    local rows = topics:map(function(topic)
      local row = { { pandoc.Plain(topic) } }
      for _, language in ipairs(languages) do
        table.insert(row, cell(entries[topic][language]))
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
