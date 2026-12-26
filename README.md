# rex.nvim

Use **Ctrl+h / Ctrl+j / Ctrl+k / Ctrl+l** to move between [Rex](https://www.superlogical.com/rex) panes and
Neovim windows as if they were one grid.

The project has two parts:

| Part | File | What it does |
| --- | --- | --- |
| Neovim plugin | `lua/rex/init.lua` | Moves between Neovim windows. At the edge of Neovim's layout, it runs `rex focus <direction>`. |
| Rex config | `rex/nvim_nav.lua` | Binds Ctrl+hjkl in Rex. If the focused pane runs Neovim, the key goes to Neovim. Otherwise Rex moves focus. |

## How it works

```
Ctrl+h pressed
   │
   ▼
Rex: is the focused pane's foreground program `nvim`?
   ├── no  → Rex moves focus left
   └── yes → the key goes to Neovim
                │
                ▼
             Neovim: is there a window to the left?
                ├── yes → `wincmd h`
                └── no  → runs `rex focus left`
```

`rex focus` moves focus directly, without going through Rex's key bindings, so the key never bounces back to
Neovim. Both sides stop at the edge; nothing wraps around.

## Requirements

- Rex with a Lua config (`~/.config/rex/init.lua`). The `rex` command must be on Neovim's `$PATH`, which it is
  when Neovim runs inside a Rex pane.
- Neovim 0.10 or later.

## Installation

### 1. Neovim plugin

With `vim.pack`:

```lua
vim.pack.add({ "https://github.com/haphamdev/rex.nvim" })
require("rex").setup()
```

With any other plugin manager, install the repo and call `require("rex").setup()`.

### 2. Rex config

Link `rex/nvim_nav.lua` from the installed plugin into Rex's config folder. With `vim.pack`, the plugin lives in
Neovim's data folder:

```sh
ln -s ~/.local/share/nvim/site/pack/core/opt/rex.nvim/rex/nvim_nav.lua ~/.config/rex/nvim_nav.lua
```

With another plugin manager, use the folder it installed the plugin to. A link (rather than a copy) keeps the Rex
side up to date whenever the plugin updates.

Then add this line to `~/.config/rex/init.lua`, and remove any other Ctrl+h/j/k/l bindings there:

```lua
require("nvim_nav")
```

Reload Rex's config:

```sh
rex config reload
```

If you uninstall the plugin, remove the `require` line too. Otherwise Rex fails to load its config.

#### Optional: create the link automatically with vim.pack

`vim.pack` fires a `PackChanged` event after it installs a plugin. Add this to your Neovim config **before**
`vim.pack.add()` to create the link on install. You still add the `require` line yourself.

```lua
vim.api.nvim_create_autocmd("PackChanged", {
  callback = function(ev)
    if ev.data.spec.name ~= "rex.nvim" or ev.data.kind ~= "install" then
      return
    end
    local target = vim.fs.normalize("~/.config/rex/nvim_nav.lua")
    if not vim.uv.fs_lstat(target) then
      vim.uv.fs_symlink(ev.data.path .. "/rex/nvim_nav.lua", target)
    end
  end,
})
```

## Usage

`setup()` maps Ctrl+h/j/k/l in **normal mode**. In insert mode and in `:terminal` buffers the keys work as usual.

To map the keys yourself, skip `setup()` and call `navigate`:

```lua
vim.keymap.set("n", "<C-h>", function() require("rex").navigate("left") end)
```

Directions are `left`, `down`, `up` and `right`. Outside Rex (when `$REX_BLOCK` isn't set), the plugin only moves
between Neovim windows and never calls `rex`.

## Caveats

- In a Rex pane that isn't running Neovim, Rex takes Ctrl+hjkl. Shells lose Ctrl+l (clear screen), for example.
- Rex detects Neovim by the foreground program's name. Neovim run over `ssh`, inside `tmux` or through a wrapper
  script isn't detected, so Rex handles the key in that pane.
- Floating Neovim windows aren't treated specially; the edge check follows `wincmd`.

## Repository layout

```
.
├── README.md
├── lua/rex/init.lua    -- Neovim plugin: setup(), navigate(), edge check, `rex focus`
└── rex/nvim_nav.lua    -- link into ~/.config/rex/: Ctrl+hjkl bindings for Rex
```
