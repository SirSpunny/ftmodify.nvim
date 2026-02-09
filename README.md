# ftmodify.nvim

A flexible Neovim plugin for dynamic filetype modification based on context and conditions.

## 🎯 Motivation

Many file types cannot be correctly identified by their file extension alone. YAML files, for example, can be Helm templates, Ansible playbooks, or simple configuration files. `ftmodify.nvim` solves this problem by using context-aware rules to set the correct filetype.

## ✨ Features

- **Context-based filetype detection**: Analyzes project directory and file path
- **Flexible conditions**: Define custom conditions with pattern matching
- **Rule system**: Combine multiple conditions for precise filetype determination
- **Performance optimized**: Regex patterns are compiled and cached
- **Extensible**: Easy addition of custom conditions and rules

## Why ftmodify.nvim?

Important: This plugin does NOT add custom filetypes to Neovim. It modifies filetypes that have already been detected.
For adding custom filetypes, use Neovim's built-in vim.filetype.add() (see :help vim.filetype.add()), which is more performant and the recommended approach for initial filetype detection.

ftmodify.nvim is for easily extending on already detected filetypes with custom conditions, parent directory awareness and a readable configuration.

## 📦 Installation

### With [lazy.nvim](https://github.com/folke/lazy.nvim)

```lua
{
    "sirspunny/ftmodify.nvim",
    opts = {}
}
```

### With [packer.nvim](https://github.com/wbthomason/packer.nvim)

```lua
use {
    "sirspunny/ftmodify.nvim",
    config = function()
        require("ftmodify").setup()
    end,
}
```

### With [vim-plug](https://github.com/junegunn/vim-plug)

```vim
Plug 'sirspunny/ftmodify.nvim'
```

Then in your `init.lua`:

```lua
require("ftmodify").setup()
```

## 🚀 Usage

### Basic Setup

The default configuration is loaded automatically:

```lua
require("ftmodify").setup()
```

### Advanced Configuration

```lua
require("ftmodify").setup({
    conditions = {
        -- Add custom conditions
        ["custom_condition"] = function(pattern)
            -- Your logic here
            return true
        end,
    },
    rules = {
        -- Add custom rules
        ["^lua$"] = {
            ["lua.neovim"] = {
                { type = "match_in_path", pattern = [[nvim/]] },
            },
        },
    },
})
```

## 📋 Default Rules

The plugin includes pre-configured rules for common scenarios:

### Helm Templates

Detects Helm templates in YAML/TPL/GOTMPL files:

```
project/
├── Chart.yaml          # Helm chart definition
├── values.yaml         # Helm values
└── templates/
    └── deployment.yaml # → Filetype: helm
```

**Conditions:**
- `Chart.yaml` or `Chart.yml` in parent directory
- `values*.yaml` in parent directory
- Current path does NOT contain `values*.yaml`

### Helm Values

Detects Helm values files:

```
project/
├── Chart.yaml
└── values.yaml         # → Filetype: yaml.helm-values
```

**Conditions:**
- `Chart.yaml` in parent directory
- Path contains `values*.yaml`

### Ansible Playbooks

Detects Ansible YAML files:

```
project/
├── ansible.cfg         # Ansible configuration
├── playbook.yaml       # → Filetype: yaml.ansible
└── files/
    └── config.yaml     # Remains yaml (excluded)
```

**Conditions:**
- `ansible.cfg` in parent directory
- Path does NOT contain `files/`

## 🔧 Built-in Conditions

The plugin provides several built-in condition types:

### `match_in_parents`

Searches for a file matching the pattern in the current directory and all parent directories.

```lua
{ type = "match_in_parents", pattern = [[^Chart\.ya?ml$]] }
```

### `match_in_path`

Checks if the current file path matches the pattern.

```lua
{ type = "match_in_path", pattern = [[values.*\.ya?ml$]] }
```

### `lacks_match_in_path`

Inverse of `match_in_path` - returns true if the pattern does NOT match.

```lua
{ type = "lacks_match_in_path", pattern = [[files/]] }
```

### `shebang`

Checks if the first line of the file matches the pattern (useful for scripts).

```lua
{ type = "shebang", pattern = [[^#!/bin/bash]] }
```

## 🎨 Creating Custom Conditions

You can easily add your own conditions:

```lua
require("ftmodify").setup({
    conditions = {
        ["has_package_json"] = function(pattern)
            local current_dir = vim.fs.dirname(vim.api.nvim_buf_get_name(0))
            local package_json = current_dir .. "/package.json"
            return vim.fn.filereadable(package_json) == 1
        end,
        
        ["line_count"] = function(pattern)
            local line_count = vim.api.nvim_buf_line_count(0)
            local threshold = tonumber(pattern)
            return line_count > threshold
        end,
    },
})
```

## 📝 Creating Custom Rules

Rules map original filetypes to new filetypes based on conditions:

```lua
require("ftmodify").setup({
    rules = {
        -- Rule pattern matches original filetype
        ["^javascript$"] = {
            -- New filetype when conditions are met
            ["javascript.react"] = {
                { type = "match_in_path", pattern = [[\.jsx$]] },
                { type = "has_package_json" },
            },
        },
        
        ["^python$"] = {
            ["python.django"] = {
                { type = "match_in_parents", pattern = [[manage\.py$]] },
            },
        },
    },
})
```

## 🧩 How It Works

1. **FileType autocmd**: Triggers when Neovim sets a filetype
2. **Rule matching**: Checks if the current filetype matches any rule pattern
3. **Condition evaluation**: Evaluates all conditions for matching rules
4. **Filetype modification**: Sets the new filetype if all conditions pass

### Example Flow

```
File opened: ~/helm-chart/templates/deployment.yaml
├─ Initial filetype: yaml
├─ Match rule: ^(ya?ml|tpl|gotmpl)$
├─ Evaluate conditions for "helm":
│  ├─ match_in_parents: ^Chart\.ya?ml$ → ✓ (found Chart.yaml)
│  ├─ match_in_parents: ^values.*\.ya?ml$ → ✓ (found values.yaml)
│  └─ lacks_match_in_path: values.*\.ya?ml$ → ✓ (not a values file)
└─ Set filetype: helm
```

## ⚙️ Configuration Structure

### Conditions

Functions that return `true` or `false`, optionally accepting a regex pattern:

```lua
conditions = {
    ["condition_name"] = function(pattern)
        -- pattern is optional and contains the regex pattern string
        -- return true if condition is met, false otherwise
        return boolean
    end,
}
```

### Rules

Nested tables mapping original filetypes to new filetypes with conditions:

```lua
rules = {
    ["^original_filetype_pattern$"] = {
        ["new.filetype"] = {
            { type = "condition_name", pattern = "optional_pattern" },
            -- All conditions must pass (AND logic)
        },
    },
}
```

## 🤝 Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## 📄 License

AGPL v3 - see LICENSE file for details

## 📚 See Also

- [vim.filetype](https://neovim.io/doc/user/lua.html#vim.filetype) - Neovim's filetype detection
