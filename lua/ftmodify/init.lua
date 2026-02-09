---@mod ftmodify Filetype Modifier Core
---@brief This neovim plugin module allows for dynamic filetype modification based on regex patterns and custom conditions.

local _c = require("ftmodify.conditions")

local M = {}

-- #### BEGIN: mute LSPs warnings
---@class vim.regex
---@field match_str fun(self: vim.regex, str: string): integer|nil
---@field match_line fun(self: vim.regex, bufnr: integer, line: integer): integer|nil

---@class ftmodify.Config
---@field conditions table<string, ConditionFunc> A set of condition functions
---@field rules table<string, table<string, Condition[]>> A set of rules

---@class ftmodify.CompiledRule
---@field compiled_regex vim.regex The compiled regex pattern for the original filetype
---@field new_types table<string, Condition[]> Mapping of new filetypes to their conditions
-- #### END: mute LSPs warnings

---@type ftmodify.Config
M.config = require("ftmodify.config")

---@type table<string, ftmodify.CompiledRule>
local compiled_rules = {}

---@type table<string, vim.regex>
local cached_regex = {}

---Compiles a Vim regex pattern with 'very magic' (\v) and caches it.
---
---@param pattern string The regex string to compile
---@return vim.regex
local function compile_regex(pattern)
    if not cached_regex[pattern] then
        cached_regex[pattern] = vim.regex([[\v]] .. pattern)
    end

    return cached_regex[pattern]
end

---Parses and compiles a set of rules into the internal `compiled_rules` store.
---
---Pre-compiles all regexes found in conditions and filetype definitions for performance.
---
---@param rules table<string, table<string, Condition[]>> The rules to register
---@raise string if rules is not a table or if a condition is malformed
function M.register_rules(rules)
    if type(rules) ~= "table" then
        error(string.format("Expected a table, got %s", type(rules)))
    end

    for pattern, filetypes in pairs(rules) do
        if not compiled_rules[pattern] then
            compiled_rules[pattern] = { compiled_regex = compile_regex(pattern), new_types = {} }
        end

        for new_type, conditions in pairs(filetypes) do
            for i, condition in ipairs(conditions) do
                if condition.type then
                    if condition.pattern then
                        conditions[i].compiled_regex = compile_regex(condition.pattern)
                    end
                else
                    error(string.format("Malformed condition for new type %s at index %d", new_type, i))
                end
            end
            compiled_rules[pattern].new_types[new_type] = conditions
        end
    end
end

---Registers a list of custom condition functions
---
---@param conditions Condition[]
---@see Condition
function M.register_conditions(conditions)
    _c.register_conditions(conditions)
end

function M.modify_filetype()
    for _pattern, compiled_rule in pairs(compiled_rules) do
        if (compiled_rule.compiled_regex:match_str(vim.bo.filetype)) then
            for new_type, conditions in pairs(compiled_rule.new_types) do
                if _c.eval_conditions(conditions) then
                    vim.bo.filetype = new_type
                    print("!!!set filetype to ", new_type)
                end
            end
        end
    end
end

---Setup function
---
---Registers an autocommand that maps a filetype to a new one based on custom conditions.
---
---@param opts ftmodify.Config
function M.setup(opts)
    M.config = vim.tbl_deep_extend("force", M.config, opts or {})

    local group = vim.api.nvim_create_augroup("Ftmodify", { clear = true })
    vim.api.nvim_create_autocmd({ "FileType" }, {
        group = group,
        callback = M.modify_filetype,
    })

    M.register_conditions(M.config.conditions)
    M.register_rules(M.config.rules)
end

return M
