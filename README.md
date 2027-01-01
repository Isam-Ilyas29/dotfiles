# dotfiles

Windows 11 + WSL (Ubuntu 24.04): Alacritty, tmux, Kakoune, bash, komorebi, ctui. Laetus Black colours, PxPlus IBM VGA 8x16 font.
The repo root mirrors `~` in WSL, and `windows/` mirrors `C:\Users\<you>`. Every file is symlinked into place, so editing a config edits the repo.

## Install

On a fresh laptop, open PowerShell as administrator and run:

```powershell
irm https://raw.githubusercontent.com/Isam-Ilyas29/dotfiles/main/bootstrap.ps1 | iex
```

It installs the apps, clones the repo to `C:\Users\<you>\dotfiles` and links everything. WSL needs a restart the first time: after that, run the same line again to finish.
Run it again any time. Steps that are already done get skipped, and any file it replaces is moved to `~\.dotfiles-backup\` first.
For the WSL half only, run `bash bootstrap.sh` from the repo.

## Keys

### Windows (Win+F1 shows these on screen)

| Keys | Action |
|---|---|
| Alt+Space | Launcher |
| F12 | Dropdown terminal (tmux session `drop`) |
| Win+T | New terminal |
| Win+Esc | Lock screen (Win+L is now focus right) |
| Win+h/j/k/l, arrows | Focus left / down / up / right |
| Win+Shift+h/j/k/l | Move window |
| Win+Ctrl+h/j/k/l | Stack into the neighbour as tabs |
| Win+U, Win+[ / ] | Unstack, previous / next tab |
| Win+Tab, Win+Shift+Tab | Next / previous window |
| Win+Enter, Win+Shift+Enter | Make it the master window, focus the master window |
| Win+- / =, Win+Shift+- / = | Narrower / wider, shorter / taller |
| Win+drag, Win+Shift+drag | Move (drop on a window to swap), resize |
| Win+M | Monocle: one window fills the screen |
| Win+Shift+M | Windows' own maximize |
| Win+F, Win+Shift+F | Float / tile, focus floating ↔ tiled |
| Win+Shift+N, Win+Shift+I | Minimize, pin the window's slot |
| Win+Ctrl+M, Win+Ctrl+U | Force-tile, stop tiling this window |
| Win+Shift+C | Close |
| Win+Space, Win+Shift+Space | Next / previous layout |
| Win+Alt+v r h b c w g u s | Layout: vertical stack, right-main, horizontal stack, bsp, columns, rows, grid, ultrawide, scrolling |
| Win+X, Win+Shift+X | Mirror left ↔ right, top ↔ bottom |
| Win+Shift+T | Retile |
| Win+O, Win+Shift+P | Tiling off here, everywhere |
| Win+1-9 | Go to workspace |
| Win+Shift+1-9, Win+Ctrl+1-9 | Take window there, send it there |
| Win+\`, Win+Shift+\` | Last workspace, take window there |
| Win+Ctrl+Left / Right | Previous / next workspace |
| Win+PgUp / PgDn (+Shift) | Other monitor (take window) |
| Win+Shift+R | Reload komorebi and hotkeys |

Borders: blue = focused, orange = monocle, green = floating, magenta = stack, none = maximized or not tiled.

### tmux (prefix Ctrl+A)

| Keys | Action |
|---|---|
| prefix \| / - | Split side by side / top and bottom |
| prefix h j k l | Move between panes |
| prefix H J K L | Resize (repeat without the prefix) |
| prefix e | Kakoune left 70%, shell right |
| prefix c, prefix 1-9 | New window, go to window |
| prefix d | Detach (back with `ta main`) |
| prefix [ then v, y | Copy mode: select, copy to the Windows clipboard |
| prefix r | Reload config |
| Ctrl+A Ctrl+A | Send a real Ctrl+A |

### Kakoune (on top of the defaults)

| Keys | Action |
|---|---|
| Space f | Find a file (fzf popup) |
| Space / | Grep the project (ripgrep) |
| Space g | Git menu: s status, d / D diff / staged diff, a / A stage file / selected lines, u / U unstage lines / file, c commit, n / p next / previous change, b blame, l log |
| Space l | LSP menu |
| gd, gr, gy | Definition, references, type definition |
| y, Space p / P | Copy (to Windows too), paste from Windows after / before |
| Space m / n | make, next error |
| Space L / N | Lint (Verilator for .sv), next message |
| Tab | 4 spaces, next snippet placeholder |

`CMakeLists.txt` gets autocomplete (Ctrl+N) and coloured keywords. Saving a `.sv` file formats it with Verible. The cursor is white in normal mode and orange in insert mode.

### bash (fzf)

| Keys | Action |
|---|---|
| Ctrl+T | Pick a file, paste its path |
| Ctrl+R | Search history |
| Alt+C | Pick a folder and cd into it |

### ctui (calendar and to-do list)

`ctui` opens on the month, with the selected day's checklist beside it. Tasks live in `~/.local/share/ctui`, not in this repo.

| Keys | Action |
|---|---|
| h j k l | Move between days |
| [ / ], t | Previous / next month, today |
| a | Add a task to the selected day: `buy milk`, or `gym 6pm` with a time |
| J / K, x | Pick a task, tick it off |
| e, d, u | Edit, delete, undo |
| +, - | Move the task a day later / earlier |
| /, ?, q | Search, all keys, quit |

`#uni` puts a task in a list with its own colour (`#uni!` the first time). A range like `6-7pm` makes an event, which can't be ticked off.
`bootstrap.sh` builds it with `.config/ctui/ctui.patch`, which adds the framed month grid, a solid highlight in small windows and wrapped tasks in the day panel, keeps ticked tasks on their day, and makes `a` always use the selected day.

## Credits

Font: [PxPlus IBM VGA 8x16](https://int10h.org/oldschool-pc-fonts/) by VileR, CC BY-SA 4.0.
Colours: Laetus Black, adapted from 10F's VS Code theme Laetus.
Calendar: [ctui](https://github.com/andples/ctui) by andples, MIT.
