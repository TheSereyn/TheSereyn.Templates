## Blazor

- The UI talks to the core through the API (WebAssembly) or through application services (Server). Share only contract records with the WebAssembly client, never core business types.
- Put reusable components in RCLs and keep JavaScript interop to a minimum.
- Styles use design tokens, CUBE CSS and CSS isolation (the `css-design-system` skill).
