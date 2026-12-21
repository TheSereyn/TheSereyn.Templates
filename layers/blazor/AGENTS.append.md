## Blazor UI

This template adds Blazor UI projects and Razor Class Libraries (RCLs).

- **Hosting model per feature:** Server, WebAssembly or static SSR is decided feature by feature. It is an ask-first decision; never assume one.
- The UI talks to the core through the API (WebAssembly) or through application services (Server). Share only contract records with the WebAssembly client, never core business types.
- Put reusable components in RCLs and keep JavaScript interop to a minimum.
- Treat everything in the WebAssembly client as public: no secrets, no authorisation decisions that the server does not repeat.
- Skills: `blazor-architecture`, `css-design-system`, `blazor-wasm-security`, `signalr-and-real-time-security`.

### Browser automation

The Playwright CLI is installed in the dev container, with browsers, and its skill is in `.claude/skills/`. Run `playwright-cli --help` for the commands. Use it to check UI behaviour in a real browser after a UI change.
