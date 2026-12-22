# CSS in Blazor

The Blazor rules for the `css-design-system` skill. Read them with [SKILL.md](SKILL.md), which has the tokens, layers and methodology.

## File Locations

```
wwwroot/
└── css/                       ← Global styles: app.css, _tokens.css, _base.css, …

Components/
├── Layout/
│   ├── MainLayout.razor
│   └── MainLayout.razor.css   ← References tokens for app-level layout
├── Shared/
│   ├── NavMenu.razor
│   └── NavMenu.razor.css      ← Scoped component styles
└── Pages/
    ├── Home.razor
    └── Home.razor.css
```

## CSS Isolation

**Every component has a `.razor.css` file.** This is required, not optional. Every `.razor` file must have a corresponding `.razor.css` file with its scoped styles.

How isolation works:

1. Create `MyComponent.razor.css` alongside `MyComponent.razor`
2. At build time, Blazor rewrites selectors by appending a unique attribute `[b-{hash}]`
3. Styles in the `.razor.css` file only apply to elements rendered by that component
4. All scoped CSS is bundled into `{AssemblyName}.styles.css`

Scoping is automatic, so an element selector is enough:

```css
/* Button.razor.css */
button {
  padding: var(--space-xs) var(--space-md);
  border-radius: var(--radius-sm);
}
```

A token defined on `:root` is available in every `.razor.css` file, because custom properties cascade through the isolation boundary.

## `::deep` Is a Last Resort

`::deep` pierces isolation to style child component elements. It breaks encapsulation.

**Acceptable uses:**
- Styling third-party component internals that expose no other API
- Styling dynamically rendered HTML (e.g., Markdown output)

**Always prefer:** Passing CSS classes via parameters, using design tokens that cascade naturally, or restructuring the component hierarchy.

## Theme Switching

Set the `data-theme` attribute on `<html>` via JS interop:

```csharp
// In a Blazor component or service
await JSRuntime.InvokeVoidAsync("document.documentElement.setAttribute", "data-theme", "dark");
```

Store the user's preference in `localStorage` and apply it on page load to prevent flash of incorrect theme.

## Review Checklist

- [ ] Every Razor component has a `.razor.css` file, and its styles are there, not in global CSS
- [ ] `::deep` is used only where nothing else works

## References

- [Microsoft Learn — Blazor CSS Isolation](https://learn.microsoft.com/en-us/aspnet/core/blazor/components/css-isolation)
- [Clean CSS Architecture for Blazor](https://codingwithdavid.blogspot.com/2025/04/structuring-css-in-blazor-applications.html)
- [Styling Blazor Child Components (::deep)](https://jonathancrozier.com/blog/styling-blazor-child-components-with-css-isolation-what-you-really-need-to-know)
