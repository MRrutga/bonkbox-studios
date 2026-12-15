# StudioForge

StudioForge is a GitHub Pages website for preparing game build requests. The current website UI supports selecting Roblox, Unity, Unreal Engine, or Godot and describing a game. Roblox is the first integration target; Unity, Unreal, and Godot are not enabled yet.

## Website

After the GitHub Pages workflow succeeds, the site will be available at:

https://MRrutga.github.io/bonkbox-studios/

## Deploy

The GitHub Actions workflow in `.github/workflows/pages.yml` deploys the repository root to GitHub Pages whenever a commit is pushed to `main`.

If Pages is not enabled automatically, open **Settings → Pages** and select **GitHub Actions** as the build and deployment source.

## Roblox build connection

The website is static and cannot directly control Roblox Studio. Actual Roblox builds require the StudioForge local PC bridge and Roblox Studio plugin. The website checks for the bridge at `http://127.0.0.1:3210` and sends a build request only when a paired Studio session is available.

Do not put Roblox passwords, GitHub tokens, or AI API keys in this public repository.
