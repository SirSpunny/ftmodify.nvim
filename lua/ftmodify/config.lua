return {
    conditions_map = {
        ["match_in_parents"] = function(pattern)
            local current_dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))

            while current_dir do
                for name in vim.fs.dir(current_dir) do
                    if vim.fn.match(name, pattern) ~= -1 then
                        return true
                    end
                end

                local parent = vim.fs.dirname(current_dir)

                if parent == current_dir or not parent then
                    break
                end
                current_dir = parent
            end

            return false
        end,
        ["match_in_path"] = function(pattern)
            local path = vim.api.nvim_buf_get_name(0)

            return vim.fn.match(path, pattern) ~= -1
        end,
        ["lacks_match_in_path"] = function(pattern)
            local path = vim.api.nvim_buf_get_name(0)

            return vim.fn.match(path, pattern) == -1
        end,
        ["shebang"] = function(pattern)
            local first_line = vim.api.nvim_buf_get_lines(0, 0, 1, false)[1]

            return vim.fn.match(first_line, pattern) ~= -1
        end,
    },
    rules_map = {
        ["^(ya?ml|tpl|gotmpl)$"] = {
            ["helm"] = {
                { type = "match_in_parents",    pattern = [[^Chart\.ya?ml$]] },
                { type = "match_in_parents",    pattern = [[^values.*\.ya?ml$]] },
                { type = "lacks_match_in_path", pattern = [[values.*\.ya?ml$]] },
            },
        },

        ["^ya?ml$"] = {
            ["yaml.helm-values"] = {
                { type = "match_in_parents", pattern = [[^Chart\.ya?ml$]] },
                { type = "match_in_path",    pattern = [[values.*\.ya?ml$]] },
            },
            ["yaml.ansible"] = {
                { type = "match_in_parents",    pattern = [[ansible\.cfg$]] },
                { type = "lacks_match_in_path", pattern = [[files/]] },
            },
        }
    },
}
