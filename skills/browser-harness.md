---
name: browser-harness
tier: extended
description: Install and use browser-harness for direct Chrome CDP control via LLM.
argument-hint: "[task description]"
allowed-tools: Read, Bash(git:*), Bash(uv:*), Bash(command:*), Bash(osascript:*), Bash(open:*), Bash(pkill:*), Bash(rm:*), Bash(mkdir:*), Bash(ln:*), Bash(rg:*), AskUserQuestion
model: inherit
---

# browser-harness

> **macOS only.** This skill uses `osascript`, `open -a`, and macOS Chrome paths. On Linux or Windows, stop immediately and tell the user: "/browser-harness is macOS only and is not supported on this platform."

Gives Claude direct, self-healing control of your real Chrome browser via CDP (Chrome DevTools Protocol). No framework, no recipes — one WebSocket to Chrome, nothing between.

The agent writes missing helpers mid-task. If `upload_file()` doesn't exist, it adds it to `helpers.py` and keeps going.

## When to Use

- User wants to automate, scrape, test, or interact with web pages
- User says "open", "click", "fill in", "go to", "download from", or "do X in the browser"
- User wants to run a browser task as a sub-agent

## Arguments

- **task description**: What to do in the browser (e.g., `star browser-use/browser-harness on GitHub`)
- **No argument**: Install browser-harness and connect to Chrome

## Instructions

### Step 1: Check if browser-harness is installed

```bash
command -v browser-harness 2>/dev/null
```

If it returns a path, skip to Step 3. Otherwise, proceed with install.

### Step 2: Install browser-harness

Clone into a durable location and install as an editable global tool:

```bash
git clone https://github.com/browser-use/browser-harness ~/Developer/browser-harness
cd ~/Developer/browser-harness
uv tool install -e .
command -v browser-harness
```

To make the runtime skill available in every future Claude Code session, add this import to `~/.claude/CLAUDE.md`:

```markdown
@~/Developer/browser-harness/SKILL.md
```

Tell the user to add that line manually (or ask them to approve if the setting allows it).

### Step 3: Connect to Chrome

Try attaching first — if this works, skip the rest of Step 3:

```bash
browser-harness <<'PY'
print(page_info())
PY
```

**Read the error and escalate from there — do not assume you need `chrome://inspect`.**

| Error | Action |
|---|---|
| No Chrome process | `open -a "Google Chrome"` then retry |
| `DevToolsActivePort` missing | Open `chrome://inspect/#remote-debugging`, ask user to tick checkbox and click Allow |
| Connection refused / port not live | Keep polling every 3s for up to 30s |
| `no close frame received` (stale socket) | Run `restart_daemon()` once (see below), then retry |

To open the inspect page without losing the current profile on macOS:

```bash
osascript -e 'tell application "Google Chrome" to activate' \
          -e 'tell application "Google Chrome" to open location "chrome://inspect/#remote-debugging"'
```

To restart a stale daemon:

```bash
uv run python - <<'PY'
from admin import restart_daemon
restart_daemon()
PY
```

Nuclear reset (if restart_daemon also hangs):

```bash
pkill -9 -f "Google Chrome"
rm -f /tmp/bu-default.sock /tmp/bu-default.pid
open -a "Google Chrome"
```

Wait 5s then retry.

### Step 4: Read helpers.py before doing any task

```bash
cat ~/Developer/browser-harness/helpers.py
```

Always read `helpers.py` first — it contains all available functions. When a needed function is missing, add it there.

### Step 5: Check domain-skills for the target site

```bash
rg --files ~/Developer/browser-harness/domain-skills
```

If a skill exists for the target domain, read it before starting. It contains stable selectors, private APIs, waits, and known traps.

If the target is a document editor and typed text does not appear, see "Rich editors that ignore `insertText`" below before retrying.

### Step 6: Run the task

```bash
browser-harness <<'PY'
# task code here — helpers pre-imported
PY
```

**Before opening anything, look for a tab that already matches the task.** Derive a short target from the task (a hostname like `github.com`, or a distinctive title word) and run:

```python
# find_matching_tabs
def find_matching_tabs(query):
    q = query.lower()
    return [t for t in list_tabs(include_chrome=False)
            if q in t["url"].lower() or q in t["title"].lower()]

matches = find_matching_tabs("github.com")
for t in matches:  # print ONLY matches, never the full tab list
    print(t["targetId"], t["title"], t["url"])
```

Matching is a plain lowercase substring check — never build a regex from task text. Then decide:

- **Exactly one match**: `switch_tab(targetId)` (no `activate_tab` — don't hijack the user's visible tab). If `switch_tab` raises (tab closed since listing), fall back to `new_tab(url)` and say so.
- **No match**: `new_tab(url)`, not `goto_url(url)` — `goto_url` runs in the user's active tab.
- **Two or more matches**: show only the matching tabs (title and URL) and ask the user which to use with `AskUserQuestion` before acting. Never choose silently.
- Always state which happened: reused tab or created tab, with target id and URL.

Then:

- After every navigation: `wait_for_load()`
- After every action: `capture_screenshot(path)` to verify
- Auth wall: stop and ask the user — never type credentials from screenshots

### Step 7: Contribute back

If you figured out something non-obvious about a site (private API, stable selector, framework quirk, required wait, trap), file a domain skill before finishing:

```bash
mkdir -p ~/Developer/browser-harness/domain-skills/<site>
# write domain-skills/<site>/README.md with durable patterns (not task narration)
```

Then open a PR to `browser-use/browser-harness`.

### Rich editors that ignore `insertText`

Some rich editors silently ignore CDP `Input.insertText` (what `type_text` sends): no error, and no text appears. Confirmed 2026-11-06 on PowerPoint Online (`sharepoint.com`, `officeapps.live.com`; the editor is a cross-origin iframe, `usc-powerpoint.officeapps.live.com`, with focus element `#WACViewPanel_EditingElement`), whether the text goes to the top-level page or to the iframe's session. If typed text never shows up, replace it by pasting:

1. Select the text with a real triple-click: `cdp("Input.dispatchMouseEvent", ...)` with `mousePressed` then `mouseReleased` at `clickCount` 1, then 2, then 3, sent in sequence. `click_at_xy(x, y, clicks=3)` is not enough: it sends one event with `clickCount=3` and only places a caret.
2. Put the new text on the clipboard. On macOS use `pbcopy`; elsewhere use the platform's clipboard tool.
3. Send Meta+V with `cdp("Input.dispatchKeyEvent", type="rawKeyDown", key="v", code="KeyV", windowsVirtualKeyCode=86, modifiers=4, commands=["paste"])`, then the matching `keyUp`.

Gotchas:

- The first click puts a text box into edit mode and reflows it, so take a fresh `capture_screenshot(path)` before targeting coordinates.
- Edit bottom-up, so earlier edits do not move later targets.
- The window can be resized mid-task: re-check `page_info()` and `devicePixelRatio`.
- The paste overwrites the user's clipboard. Tell them.

## Notes

- The remote-debugging checkbox is per-profile sticky in Chrome — once ticked, every future Chrome launch auto-enables CDP on that profile
- Tab reuse: report whether a tab was reused or created (target id + URL), never close a tab the harness did not create, and never print non-matching tabs — `list_tabs()` exposes the user's whole browsing session
- Parallel sub-agents should use distinct `BU_NAME` env vars so they don't share the same socket
- For remote/cloud browsers: grab a free API key at `cloud.browser-use.com/new-api-key` and use `start_remote_daemon()` from `admin.py`
- Full runtime guidance lives in `~/Developer/browser-harness/SKILL.md` — read it for advanced usage
