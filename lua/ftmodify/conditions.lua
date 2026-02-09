local M = {}

---@class Condition
---@field type string The identifier of the condition
---@field pattern? string A regex pattern that will be passed as argument to the conditions function
---@field compiled_regex? vim.regex A compiled regex pattern that represents the pattern string

---@alias ConditionFunc fun(pattern?: string): boolean

--@type table<string, ConditionFunc>
local conditions_map = {
}

---Registers a new condition in the configuration module
---
---@param name string The unique identifier for the condition
---@param func ConditionFunc The logic that returns true/false based on a pattern
function M.register_condition(name, func)
    conditions_map[name] = func
end

---Registers multiple conditions in the configuration module
---
---The input table has to be a map where keys are strings and values are functions.
---@param conditions_list table<string, ConditionFunc> A table of { [id]: function } pairs.
function M.register_conditions(conditions_list)
    for name, func in pairs(conditions_list) do
        M.register_condition(name, func)
    end
end

---Evaluates a condition.
---A condition must be registered before by either `M.register_condition` or `M.register_conditions`
---
---@param condition Condition A condition object from the conditions_map
---@return boolean # Returns the boolean evaluation of the condition
function M.eval_condition(condition)
    local func = conditions_map[condition.type]

    print(vim.inspect(condition))

    if condition.pattern then
        local pattern = [[\v]] .. condition.pattern

        return func(pattern) == true
    end

    return func() == true
end

---Evalutes multiple conditions from an array-like table of conditions.
---All conditions must be registered before by either `M.register_condition` or `M.register_conditions`
---
---@param conditions Condition[] An array-like table of Condition objects
---@return boolean # True if all conditions pass, false otherwise
function M.eval_conditions(conditions)
    for _, condition in ipairs(conditions) do
        if not M.eval_condition(condition) then
            return false
        end
    end

    return true
end

return M
