# AGENTS.md

Do NOT push to git unless explicitly told to.

When asked to build a website, default to Next.js (App Router) with Tailwind CSS, optimized for deployment on Vercel. Only use a different stack if the user explicitly requests one.

## Running the project

Look at the project files and figure out what kind of project this is, then run the right dev server or start command. Keep it running. Do NOT open a browser window, the user has a built in preview panel that will auto detect the server URL. If a server is already running, restart it to pick up the latest changes.

## Viewing the preview / screen

You have a screencapture MCP tool available. When the user asks you to look at, view, see, review, or check their screen, preview, website, app, or design, use the `screencapture` MCP tool to take a snapshot. This captures the preview window and returns a JPEG image you can analyze.

Examples of when to use it:
- "Can you see my screen?"
- "What does my website look like?"
- "Review my design"
- "Check the preview"
- "Look at what I have so far"
- "View my app"
- "See the current state"

Just call the screencapture tool, it will return an image of whatever is currently showing in the preview panel.
