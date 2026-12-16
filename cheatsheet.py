"""Generates cpp-cheatsheet.pdf. Edit the CONTENT below and run:
    python cheatsheet.py      (needs reportlab: pip install reportlab)
"""
from pathlib import Path

from reportlab.lib.colors import HexColor
from reportlab.lib.pagesizes import A4, landscape
from reportlab.lib.utils import simpleSplit
from reportlab.pdfgen import canvas

# Each column is a list of sections: (title, [(key, description), ...], note or None)
CONTENT = [
    [
        ("Files", [
            ("<Space> pf", "Find file by name (Telescope)"),
            ("<Space> pr", "Find file by regex on its path"),
            ("Ctrl-p", "Find file tracked by git"),
            ("<Space> ps", "Grep regex in project (asks for pattern)"),
            ("<Space> pv", "File tree (nvim-tree), at current file"),
            ("tree: Enter / -", "Open / move root up a folder"),
            ("tree: a / r / d", "New (end with / = folder) / rename / delete"),
            ("tree: /", "Close tree and fuzzy-search files"),
            ("tree: H / I / g?", "Toggle dotfiles / gitignored / list all keys"),
        ], "In Telescope: Ctrl-n / Ctrl-p move, Enter opens, Ctrl-v opens in a vertical split, "
           "Ctrl-c closes. Filters: ^start  end$  'exact  !exclude."),
        ("Recent files & buffers", [
            ("<Space> 1 ... 9", "Open Nth most recent file (1 = previous)"),
            ("Ctrl-e", "Recent files list, same numbers (fuzzy)"),
            ("Ctrl-^", "Previous file (built-in)"),
            ("<Space> q", "Close current file (tab); :q closes the window"),
            ("<Space> b", "Snipe: open buffers, press a letter to jump"),
            ("snipe: D / V / H", "Close buffer / open in vsplit / split"),
        ], "Top bar: current file, then recent files 1-5. Bottom bar: mode, git, "
           "errors, file, search count, line:col."),
        ("Code navigation (LSP / clangd)", [
            ("gd", "Go to definition"),
            ("Ctrl-o / Ctrl-i", "Jump back / forward"),
            ("K", "Docs / type under cursor"),
            ("<Space> vrr", "List all references"),
            ("gri", "Go to implementation"),
            ("<Space> po", "Search symbols in this file"),
            ("Ctrl-t", "Search symbols in project"),
            (":LspClangdSwitch...", "Toggle .h / .cpp (full: :LspClangdSwitchSourceHeader)"),
        ], None),
        ("Errors (diagnostics)", [
            ("]d / [d", "Next / previous error"),
            ("<Space> vd", "Show full error message"),
            ("<Space> vca", "Code action (quick fix, add include)"),
        ], None),
        ("Refactor & format", [
            ("<Space> vrn", "Rename symbol everywhere (LSP)"),
            ("<Space> s", "Replace word under cursor in file"),
            ("<Space> f", "Format file (uses .clang-format)"),
        ], None),
        ("Inlay hints", [
            ("<Space> vh", "Toggle inlay hints (param names, types)"),
        ], None),
    ],
    [
        ("Completion (insert mode)", [
            ("Tab / S-Tab", "Cycle suggestions (fills them in)"),
            ("Enter", "Accept; then Tab / S-Tab jump args"),
            ("Ctrl-Space", "Open suggestions (press twice in tmux)"),
            ("Esc", "Close suggestions, keep text"),
            ("Ctrl-h", "Show function parameters"),
            ("Ctrl-k", "Auto parameter popup on / off"),
        ], None),
        ("Build & run", [
            (":make", "Build; errors go to quickfix list"),
            (":copen / :cclose", "Open / close quickfix list"),
            ("Ctrl-k / Ctrl-j", "Next / previous build error"),
            (":!./build/app", "Run a program"),
            (":term", "Terminal in Neovim (Ctrl-\\ Ctrl-n exits)"),
        ], "CMake: run :set makeprg=cmake\\ --build\\ build once, then :make builds."),
        ("Editing", [
            ("Visual J / K", "Move selected lines down / up"),
            ("J", "Join next line (cursor stays)"),
            ("<Space> y / <Space> Y", "Copy to system clipboard"),
            ("Visual <Space> p", "Paste over selection, keep clipboard"),
            ("<Space> d", "Delete without touching clipboard"),
            ("u / Ctrl-r", "Undo / redo"),
            ("<Space> u", "Undo tree (history survives restarts)"),
            ("Ctrl-c", "Same as Esc in insert mode"),
        ], None),
        ("Search & moving", [
            ("/word then n / N", "Search, next / previous match"),
            ("*", "Search word under cursor"),
            ("Esc", "Clear highlight, close popups & messages"),
            ("Ctrl-d / Ctrl-u", "Half page down / up (centered)"),
            ("gg / G", "Top / bottom of file"),
            ("%", "Jump to matching bracket"),
            ("]} / [{", "End / start of current block"),
            ("][ / [[", "End / start of function ({ in column 0)"),
        ], None),
    ],
    [
        ("Windows", [
            ("Ctrl-w v / s", "Split vertical / horizontal"),
            ("Ctrl-w h j k l", "Move to window left/down/up/right"),
            ("Ctrl-w q", "Close window"),
        ], None),
        ("Git (fugitive)", [
            ("<Space> gs", "Git status window"),
            ("s / u / =", "Stage / unstage / show diff (in status)"),
            ("cc", "Commit (in status)"),
            (":Git push", "Any git command: :Git <cmd>"),
        ], None),
        ("Git changes (gitsigns)", [
            ("Click colored bar", "Show change in a popup"),
            ("]c / [c", "Next / previous change"),
            ("<Space> hp / hi", "Show change in popup / inline"),
            ("<Space> hs / hr", "Stage / undo change (Visual: lines)"),
            ("<Space> hb", "Who changed this line (blame)"),
            ("<Space> hd", "Side-by-side diff of the file"),
        ], None),
        ("Maintenance", [
            (":Lazy", "Plugins: U update, S sync, q close"),
            (":Mason", "Language servers (clangd, pyright, lua_ls)"),
            (":checkhealth vim.lsp", "Is clangd attached?"),
            (":TSUpdate", "Update treesitter parsers"),
            ("<Space> <Space>", "Reload current config file"),
            ("g< / :messages", "Last message / all messages"),
        ], None),
        ("clangd setup (once per project)", [
            ("CMake", "cmake -B build -DCMAKE_EXPORT_COMPILE_COMMANDS=ON", "mono"),
            ("", "ln -s build/compile_commands.json .", "mono"),
            ("Make", "bear -- make", "mono"),
        ], "Without compile_commands.json clangd can't find your headers and shows false errors."),
        ("Substitution", [
            (":s/old/new/g", "Replace all on current line"),
            (":%s/old/new/g", "Replace all in file"),
            (":%s/old/new/gc", "Same, confirm each (y/n/a/q)"),
            (":'<,'>s/old/new/g", "In visual selection (press : in Visual)"),
            (":%s/\\<old\\>/new/g", "Whole word only"),
            (":%s/old/new/gI", "Case-sensitive"),
            (":%s/old//g", "Delete all matches"),
            (":cdo s/old/new/g", "In every quickfix match (after grep)"),
        ], "& = whole match, \\1 = first \\( \\) group. Ctrl-r Ctrl-w inserts word under cursor."),
    ],
]

# Page 2: navigation outside Neovim (shell, tmux, desktop)
NAVIGATION = [
    [
        ("Shell: fuzzy finding (fzf)", [
            ("Ctrl-R", "Search command history; Enter puts it on the prompt"),
            ("Ctrl-T", "Search file names, paste the path (e.g. nvim + Ctrl-T)"),
            ("Alt-C", "Search folders and cd into one"),
            ("Alt-G / rgf [text]", "Live search inside files (regex, smart case)"),
            ("**<Tab>", "Fuzzy completion: nvim **<Tab>, cd **<Tab>, kill **<Tab>"),
        ], "Files come from fd: dotfiles included, .git and gitignored files skipped. "
           "Config: ~/.config/zsh/fzf.zsh"),
        ("Inside an fzf list", [
            ("Ctrl-J / Ctrl-K", "Move down / up (arrows work too)"),
            ("Enter", "Pick"),
            ("Tab / S-Tab", "Mark several items"),
            ("Ctrl-/", "Toggle preview (Ctrl-T list)"),
            ("Esc / Ctrl-C", "Cancel"),
        ], None),
        ("rgf (search inside files)", [
            ("Enter", "Open match in nvim at that line"),
            ("Ctrl-O", "Open in nvim, then return to the list"),
        ], None),
    ],
    [
        ("fzf search syntax", [
            ("abc", "Fuzzy match"),
            ("'abc", "Exact match"),
            ("^abc", "Starts with abc"),
            ("abc$", "Ends with abc"),
            ("!abc", "Exclude matches containing abc"),
            ("abc | xyz", "abc or xyz"),
            ("foo bar", "Space = all terms must match"),
        ], "Same filters work in Neovim's Telescope pickers (fzf-native sorter)."),
        ("Desktop (GNOME)", [
            ("Super 1 / 2 / 3 / 4", "kitty+tmux / Chromium / Claude / Papers"),
            ("Super+Left / Right", "Tile window to left / right half"),
            ("Super+Up / Down", "Maximize / restore window"),
            ("Alt+`", "Next window of the same app"),
        ], "Super+number focuses the app, or launches it if closed. Order = dock order."),
    ],
    [
        ("tmux (prefix = Ctrl-Space)", [
            ("Alt+W / A / S / D", "Move to pane up / left / down / right"),
            ("Alt+Left / Right", "Previous / next window"),
            ("Alt+N", "New window (same folder)"),
            ("Alt+- / Alt+|", "Split down / right"),
            ("prefix 1-9", "Go to window number"),
            ("prefix f", "Zoom pane (toggle fullscreen)"),
            ("prefix F", "Find window by name or content"),
            ("prefix w", "Pick window from a list"),
            ("Ctrl-Space twice", "Send Ctrl-Space to the app"),
        ], None),
        ("tmux: scroll & copy", [
            ("PgUp / PgDn", "Scroll (shell: enters copy mode; apps scroll themselves)"),
            ("Alt+V", "Enter copy mode"),
            ("v / Ctrl-v", "Start selection / block selection"),
            ("y", "Copy to clipboard and exit"),
            ("/ ?  then n / N", "Search down / up, next / previous"),
            ("q / Esc", "Exit copy mode"),
            ("Shift+drag", "Select with kitty (works in Claude Code)"),
            ("Alt+O", "Copy last command's output (shell)"),
        ], None),
    ],
]

PAGES = [
    ("Neovim C++ cheatsheet", "<Space> = leader key", CONTENT),
    ("Navigation", "shell, tmux & desktop", NAVIGATION),
]

PAGE_W, PAGE_H = landscape(A4)
MARGIN = 16
GUTTER = 14
COL_W = (PAGE_W - 2 * MARGIN - 2 * GUTTER) / 3
KEY_W = 118
FS = 7.2
LEAD = 8.4
PAD = 2.1
ACCENT = HexColor("#2b6a8f")
KEY_BG = HexColor("#efede8")
GREY = HexColor("#666666")
INK = HexColor("#111111")


def draw_column(c, x, y, sections):
    desc_w = COL_W - KEY_W - 8
    for title, rows, note in sections:
        y -= 13
        c.setFont("Helvetica-Bold", 9.5)
        c.setFillColor(ACCENT)
        c.drawString(x, y, title)
        y -= 4
        for row in rows:
            key, desc = row[0], row[1]
            mono = len(row) > 2
            font = "Courier" if mono else "Helvetica"
            lines = simpleSplit(desc, font, FS, desc_w)
            klines = simpleSplit(key, "Courier-Bold", FS, KEY_W - 6) or [""]
            n = max(len(lines), len(klines))
            h = n * LEAD + 2 * PAD - 1.5
            c.setFillColor(KEY_BG)
            c.rect(x, y - h, KEY_W, h, stroke=0, fill=1)
            c.setFillColor(INK)
            ty = y - PAD - FS + 1
            c.setFont("Courier-Bold", FS)
            for i, kl in enumerate(klines):
                c.drawString(x + 3, ty - i * LEAD, kl)
            c.setFont(font, FS)
            for i, dl in enumerate(lines):
                c.drawString(x + KEY_W + 6, ty - i * LEAD, dl)
            y -= h + 1.2
        if note:
            c.setFont("Helvetica-Oblique", 6.6)
            c.setFillColor(GREY)
            for nl in simpleSplit(note, "Helvetica-Oblique", 6.6, COL_W):
                y -= 8
                c.drawString(x, y, nl)
        y -= 3
    return y


def main():
    out = Path(__file__).with_name("cpp-cheatsheet.pdf")
    c = canvas.Canvas(str(out), pagesize=(PAGE_W, PAGE_H))
    c.setTitle("Neovim C++ cheatsheet")
    top = PAGE_H - MARGIN
    for n, (title, subtitle, columns) in enumerate(PAGES, start=1):
        c.setFont("Helvetica-Bold", 15)
        c.setFillColor(INK)
        c.drawString(MARGIN, top - 12, title)
        c.setFont("Helvetica", 7)
        c.setFillColor(GREY)
        c.drawRightString(PAGE_W - MARGIN, top - 10, f"{subtitle}   |   page {n}")
        lowest = PAGE_H
        for i, col in enumerate(columns):
            x = MARGIN + i * (COL_W + GUTTER)
            lowest = min(lowest, draw_column(c, x, top - 18, col))
        if lowest < MARGIN:
            raise SystemExit(f"page {n} overflows by {MARGIN - lowest:.0f}pt")
        c.showPage()
    c.save()
    print(f"wrote {out}")

if __name__ == "__main__":
    main()
