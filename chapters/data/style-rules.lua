-- repo-only: the columns below fit this site's R style rules.
-- {{< style-rules STATUS >}} prints the rules in chapters/data/style-rules.csv
-- that have that status, one row each:
--   default: a linter that lms::default_linters() runs checks the rule
--   opt-in:  a linter that only default_linters(nested_calls = TRUE) runs does
--   none:    no linter in lms checks the rule
-- The other columns are the rule, the section that states it, the link to that
-- section, and the linter. The rule and the linter are Markdown.
-- lms/tests/testthat/test-style-rules-table.R compares the file with the
-- linters that lms turns on.

local data_path = "chapters/data/style-rules.csv"

-- Every row of the file, as a table from column name to text.
local function read_rules()
  local path = pandoc.path.join({ quarto.project.directory, data_path })
  local file = assert(io.open(path, "r"), "Cannot open " .. path)
  local text = file:read("a")
  file:close()
  local tbl = pandoc.utils.to_simple_table(pandoc.read(text, "csv").blocks[1])
  local names = tbl.headers:map(pandoc.utils.stringify)
  return tbl.rows:map(function(row)
    local rule = {}
    for i, cell in ipairs(row) do
      rule[names[i]] = pandoc.utils.stringify(cell)
    end
    return rule
  end)
end

local function markdown(text)
  return pandoc.read(text, "markdown").blocks
end

return {
  ["style-rules"] = function(args)
    local status = pandoc.utils.stringify(args[1])
    local rules = pandoc.List(read_rules()):filter(function(rule)
      return rule.status == status
    end)
    assert(#rules > 0, data_path .. " has no rule with status " .. status)

    local headers = { markdown("Rule"), markdown("Section") }
    local widths = { 0.6, 0.4 }
    local has_linter = status ~= "none"
    if has_linter then
      table.insert(headers, markdown("Linter"))
      widths = { 0.35, 0.24, 0.41 }
    end
    local rows = rules:map(function(rule)
      local section = pandoc.Link(rule.section, rule.link)
      local row = { markdown(rule.rule), { pandoc.Plain(section) } }
      if has_linter then
        table.insert(row, markdown(rule.linter))
      end
      return row
    end)

    local aligns = pandoc.List(headers):map(function()
      return pandoc.AlignLeft
    end)
    return pandoc.utils.from_simple_table(
      pandoc.SimpleTable({}, aligns, widths, headers, rows)
    )
  end,
}
