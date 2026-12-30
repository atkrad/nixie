# Neovim leader keymaps

Leader is `Space`. In insert mode, `Alt-Space` exits insert and opens the leader menu. Bindings are defined in `home-manager/modules/neovim/lua/doom/keymaps/`. Press `Space` and wait for which-key, or use the tables below.

## Root (`Space`)

| Key | Action |
| ----- | -------- |
| `;` | Eval expression |
| `:` | Commands (Telescope) |
| `.` | Find file |
| `,` | Switch buffer |
| `` ` `` | Switch to last buffer |
| `'` | Resume last search |
| `*` | Search symbol in project |
| `/` | Search project |
| `Space` | Find file in project |
| `Enter` | Jump to mark |
| `x` | Toggle scratch buffer |
| `b` | Buffer menu |
| `c` | Code menu |
| `d` | Debugger menu |
| `f` | File menu |
| `g` | Git menu |
| `h` | Help menu |
| `o` | Open menu |
| `p` | Project menu |
| `q` | Quit and session menu |
| `s` | Search menu |
| `t` | Toggle menu |
| `w` | Window menu |
| `Tab` | Session menu |

## Buffer (`Space b`)

| Key | Action |
| ----- | -------- |
| `[` | Previous buffer |
| `]` | Next buffer |
| `b` | Switch buffer |
| `d` | Close buffer |
| `K` | Close all buffers |
| `l` | Switch to last buffer |
| `N` | New empty buffer |
| `O` | Close other buffers |
| `r` | Revert buffer |
| `R` | Rename buffer |
| `s` | Save buffer |
| `S` | Save all buffers |
| `x` | Open scratch buffer |
| `X` | Switch to scratch buffer |
| `y` | Yank buffer |
| `z` | Hide buffer |
| `Z` | Close hidden buffers |

## Code (`Space c`)

| Key | Action |
| ----- | -------- |
| `c` | Compile (`make`) |
| `C` | Recompile (`make clean`, then `make`) |
| `d` | Go to definition |
| `D` | References |
| `f` | Format buffer |
| `i` | Implementations |
| `k` | Documentation |
| `t` | Type definition |
| `w` | Trim trailing whitespace |
| `x` | Diagnostics |
| `a` | Code action |
| `l` | LSP info |
| `r` | Rename |
| `S` | Document symbols |
| `j` | Workspace symbols |
| `J` | All workspace symbols |

## Debugger (`Space d`)

| Key | Action |
| ----- | -------- |
| `d` | Debug test |
| `c` | Continue |
| `n` | Step over |
| `s` | Step into |
| `o` | Step out |
| `i` | Debug UI |
| `R` | Debug REPL |
| `e` | Conditional breakpoint |
| `b` | Toggle breakpoint |
| `B` | Clear breakpoints |
| `x` | Evaluate expression |
| `D` | Terminate session |

## File (`Space f`)

| Key | Action |
| ----- | -------- |
| `d` | File tree |
| `D` | Delete file |
| `f` | Find file |
| `F` | Find file (here) |
| `p` | Find file in config |
| `r` | Recent files |
| `s` | Save file |
| `S` | Save file as |
| `y` | Yank file path |
| `Y` | Yank project-relative path |

## Git (`Space g`)

| Key | Action |
| ----- | -------- |
| `R` | Revert file |
| `r` | Revert hunk |
| `s` | Stage hunk |
| `]` | Next hunk |
| `[` | Previous hunk |
| `b` | Switch branch |
| `g` | Git status |
| `G` | Git status (here) |
| `B` | Git blame |
| `F` | Git fetch |
| `L` | Git log |
| `S` | Stage file |
| `U` | Unstage file |
| `f f` | Git files |
| `f c` | Git commits |
| `c c` | Commit |
| `c b` | Branch |

## Help (`Space h`)

| Key | Action |
| ----- | -------- |
| `W` | Man pages |
| `a` | Search help |
| `F` | Highlights |
| `t` | Colorscheme |
| `v` | Options |
| `k` | Keymaps |
| `m` | Filetype |
| `i` | Help |
| `d b` | Check health |
| `d c` | Open config |
| `d v` | Version |
| `r r` | Reload config |
| `r t` | Reload colorscheme |

## Open (`Space o`)

| Key | Action |
| ----- | -------- |
| `f` | New tab |
| `p` | Project sidebar |
| `P` | Reveal file in tree |
| `t` | Toggle terminal (float) |
| `T` | Open terminal (split) |

## Project (`Space p`)

| Key | Action |
| ----- | -------- |
| `.` | Browse project |
| `b` | Project buffers |
| `f` | Find file in project |
| `k` | Close other buffers |
| `p` | Switch project |
| `r` | Recent project files |
| `s` | Save all files |
| `x` | Toggle scratch buffer |
| `X` | Switch to scratch buffer |

## Quit and session (`Space q`)

| Key | Action |
| ----- | -------- |
| `f` | Close window |
| `F` | Close all buffers |
| `q` | Quit |
| `Q` | Quit without saving |
| `s` | Save session |
| `l` | Restore last session |
| `L` | Restore session (pick) |
| `r` | Reload config |

## Search (`Space s`)

| Key | Action |
| ----- | -------- |
| `b` | Search buffer |
| `B` | Search open buffers |
| `d` | Search directory |
| `D` | Search other directory |
| `i` | Document symbols |
| `I` | Workspace symbols (all) |
| `j` | Jumplist |
| `m` | Marks |
| `p` | Search project |
| `P` | Search other project |
| `S` | Search word under cursor |

## Toggle (`Space t`)

| Key | Action |
| ----- | -------- |
| `c` | Color column |
| `d` | Git blame (line) |
| `I` | Expand tab |
| `l` | Line numbers |
| `r` | Read-only |
| `s` | Spell check |
| `w` | Line wrap |

## Window (`Space w`)

| Key | Action |
| ----- | -------- |
| `h` `j` `k` `l` | Focus left, down, up, right |
| `w` | Other window |
| `W` | Previous window |
| `v` | Split vertical |
| `s` | Split horizontal |
| `o` | Close other windows |
| `c` | Close window |
| `q` | Quit window |
| `=` | Balance windows |
| `m` | Maximize |
| `H` `J` `K` `L` | Move window left, down, up, right |
| `r` | Rotate windows |
| `-` `+` `_` | Decrease, increase, max height |
| `<` `>` `\|` | Decrease, increase, max width |

## Session (`Space Tab`)

| Key | Action |
| ----- | -------- |
| `.` | Switch session |
| `` ` `` | Restore last session |

## Other Neovim keys

| Key | Action |
| ----- | -------- |
| `gd` | Go to definition |
| `K` | Hover documentation |
| `Tab` / `Shift-Tab` | Next / previous buffer |
| `gb` | Pick buffer |
| `gD` | Pick buffer to close |
