# Game Hub — AI and GitHub integration roadmap

The published site is a static GitHub Pages app. It currently includes:
- A Three.js scene editor.
- A built-in prompt-to-scene helper for common objects and starter scenes.
- Local project naming and browser storage.
- JSON scene export.

## Important current limitations

The built-in assistant is a lightweight local scene builder, not a connected generative AI model. GitHub sign-in and cloud repository sync are shown as setup entry points but are not active yet. Do not enter GitHub passwords, personal access tokens, or API keys into the static page.

## Secure production architecture

To enable the full experience, deploy a small backend (for example, a Cloudflare Worker) and configure secrets there:
- GITHUB_CLIENT_ID and GITHUB_CLIENT_SECRET for GitHub OAuth.
- AI_PROVIDER_API_KEY for the selected AI provider.

The backend should:
1. Complete GitHub OAuth using a server-side authorization-code flow and secure, HttpOnly session cookies.
2. Create a private repository for each new game project after the user explicitly confirms.
3. Read and write project files through GitHub's API using the server-side user's OAuth session.
4. Call the AI provider server-side. The model should return a validated scene/project JSON format, not arbitrary executable code.
5. Validate file paths and generated data, limit request sizes, and require user confirmation before destructive file changes.
6. Never expose OAuth secrets, AI keys, or long-lived GitHub tokens in browser JavaScript or localStorage.

## Suggested project layout

    game-project/
      gamehub.project.json
      scenes/
        main.scene.json
      assets/
        README.md
      scripts/
        README.md

GitHub Pages alone cannot securely store OAuth client secrets or AI provider keys. The backend must be deployed and its public API URL configured in the frontend before cloud sign-in, cloud saves, or unrestricted AI generation can be enabled.