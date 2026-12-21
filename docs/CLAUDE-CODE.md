# Claude Code on this setup

You need a Claude account. Untested on this machine.

1. Install (pick one):

       npm config set prefix ~/.local && npm install -g @anthropic-ai/claude-code

   or the official installer from the Claude Code documentation, if you prefer it.
2. Make links open in Firefox, so sign-in works:

       xdg-settings set default-web-browser firefox.desktop
3. In a terminal (Super+Return) run `claude`. It prints a sign-in link or opens a browser window. Finish signing in there.
4. Super+Shift+C now opens Claude Code in its own terminal window. Super+C opens claude.ai.

If `claude` is not found, `~/.local/bin` is not on your PATH. Log out and back in (the install script adds it).
