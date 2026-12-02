# Neovim keybindings for VS Code users

`Space` is your leader key. `Space p f` means press those keys in sequence. `Ctrl+p` means hold Ctrl and press p. Use Normal mode (`Esc`) unless a shortcut specifies another mode. Capital letters matter.

## Open files and switch editors

| What you want to do | Your mapping |
| --- | --- |
| Quick Open by filename | `Space p f` opens Telescope’s file finder. `Ctrl+p` searches files listed by Git in the current repo. |
| Search across files as you type | `Space p g` opens Telescope’s live grep. |
| Search across files for a specific string | `Space p s` prompts for a string. `Space p w s` searches the word under the cursor. `Space p W s` uses the whole whitespace-delimited token. |
| Open from the Explorer | `Enter` expands or collapses a folder, or opens a file and closes the Explorer. |
| Save and return to the Explorer | `Space q` saves the file, closes its split, and focuses netrw. With netrw focused, it acts on the editor to the right. Use `:Lexplore` to toggle the Explorer. |
| Find an open editor | `Space p b` searches your buffers. A buffer is the closest equivalent to an open editor. |
| Cycle through buffers | `Tab` or `Space b n` for next. `Shift+Tab` or `Space b p` for previous. |
| Close the current buffer | `Space b d` |
| Split the editor | `Space s v` for side by side. `Space s h` for stacked. |
| Manage splits | `Space s x` closes the current split. `Space s e` makes splits equal in size. Use the built-in `Ctrl+w` followed by `h`, `j`, `k`, or `l` to focus the split left, down, up, or right. |

### Keep your working files within reach with Harpoon

| What you want to do | Your mapping |
| --- | --- |
| Add the current file to your Harpoon list | `Space a` |
| Open the Harpoon menu | `Space h` |
| Jump straight to slots 1 through 4 | `Space 1`, `Space 2`, `Space 3`, `Space 4` |
| Replace slots 1 through 4 with the current file | `Space !`, `Space @`, `Space #`, `Space $` |

## Navigate code and diagnostics

The symbol and diagnostic bindings in this table are set when a language server attaches to the buffer. Symbol actions depend on the server’s capabilities.

| VS Code action or intent | Your mapping |
| --- | --- |
| Go to Definition | `gd` |
| Find All References | `gr` or `Space v f r` |
| Go to Symbol in Workspace | `Space v w s` |
| Show Hover | `K` |
| Show parameter hints while typing | `Ctrl+h` in Insert mode |
| Rename Symbol | `Space v r n` |
| Quick Fix or Code Action | `Space c a` |
| Show the diagnostic under the cursor | `Space v d` |
| Go to the next or previous problem | `]d` next, `[d` previous |

| What you want to do | Your mapping |
| --- | --- |
| Go Back or Go Forward after a jump | `Ctrl+[` goes back and `Ctrl+]` goes forward. `Backspace` also goes back in buffers with an attached language server. The built-in `Ctrl+o` goes back if your terminal sends `Ctrl+[` as `Esc`. |
| Scroll half a page and center the view | `Ctrl+d` down, `Ctrl+u` up |
| Find the next or previous match and center it | Start with `/pattern` and `Enter`. Use `n` to repeat in the same direction or `N` to reverse direction. |
| Step through project search results or other quickfix entries | `Ctrl+k` next, `Ctrl+j` previous. Open the list with `:copen`. `Enter` on an entry jumps to it and closes the quickfix window. |
| Step through the current window’s location list | `Space k` next, `Space j` previous. Open the list with `:lopen`. |

## Plugin shortcuts that are already available

These are built-in plugin keys and commands. Press `Enter` after typing a `:` command.

### Telescope picker

| Inside the picker | What it does |
| --- | --- |
| `↑` / `↓`, then `Enter` | Move through results and open the highlighted item. |
| `Ctrl+v` / `Ctrl+x` / `Ctrl+t` | Open the result in a vertical split, horizontal split, or a new Neovim tab page. |
| `Ctrl+q` | Send all current matches to quickfix. From there, `Ctrl+k` and `Ctrl+j` step through them. |
| `Tab`, then `Alt+q` | Use `Tab` on each result you want to keep, then send just those selected results to quickfix. |
| `Ctrl+/` in the prompt | Show the picker’s available mappings. |
| `Ctrl+c` in the prompt | Close the picker. |

### Problems panel and Outline with Trouble

| Command or key | What it does |
| --- | --- |
| `:Trouble diagnostics toggle` | Toggle the workspace Problems panel. |
| `:Trouble symbols toggle focus=true` | Open and focus an Outline of the current file’s symbols. Requires language-server support. |
| `Enter` / `o` | Inside Trouble, jump to the item. `o` also closes the panel. |
| `za` / `q` / `?` | Inside Trouble, toggle the fold under the cursor, close the panel, or show its key help. |

Your `Space t t` mapping closes an open Trouble view. With no view open, it reports `No mode specified`. While a view is open, your mappings use `[t` for **next** and `]t` for **previous**.

### Comments, Git, and tests

| Plugin | What to use |
| --- | --- |
| Comment.nvim | `gcc` toggles the current line, like Toggle Line Comment. Select lines in Visual mode and press `gc` to toggle them together. `gbc` toggles a block-style comment on the current line where the filetype supports it. |
| Todo Comments | `:TodoTelescope` finds `TODO`, `FIXME`, and other recognized tags across the project. `:TodoQuickFix` opens them as a list you can step through. |
| Fugitive | Your `Space g s` opens Git status, like Source Control. In the status buffer, `s` stages, `u` unstages, `=` toggles the inline diff, and `g?` opens help. |
| Gitsigns | Your `]c` and `[c` jump to the next and previous Git change in a tracked file. `Space g p` previews the change under the cursor. |
| Neotest | Your `Space t c` runs the nearest test. `:Neotest summary` opens the test tree for a supported project. In the tree, `Enter` expands a node, `i` jumps to its source, `o` shows output, and `r` runs the selected test or group. |

## A few editing shortcuts you already have

| VS Code action or intent | Your mapping |
| --- | --- |
| Format Document | `Space f` |
| Move selected lines up or down | Select with `V`, then use `K` to move up or `J` to move down. |
| Replace all occurrences of the current word in this file | `Space s` pre-fills a substitution command. Edit the replacement text and press `Enter` to apply it. |
| Browse undo history | `Space u` opens Undotree. |
