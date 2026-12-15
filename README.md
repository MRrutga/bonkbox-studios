# StudioForge

StudioForge is a static website plus a local Roblox Studio bridge and plugin.

## Connect Roblox Studio

This first version uses a local plugin connection, not Roblox OAuth. You do not need to type a Roblox password into StudioForge: Roblox Studio is already signed into the account you use in Studio.

1. Install Python 3 on the same PC as Roblox Studio.
2. Download this repository, or download `bridge/server.py` from GitHub.
3. Open Command Prompt in the downloaded folder and run: `python bridge/server.py`.
4. Keep that terminal window open. It prints a six-digit pairing code.
5. In Roblox Studio, create a local plugin script, paste the contents of `roblox-plugin/StudioForge.plugin.lua`, and save it as a plugin.
6. Click the StudioForge button in the Plugins toolbar. Enter the pairing code and click Connect.
7. Open the StudioForge website in a browser on the same PC. Check the local connection and submit a build request.

## Current build capability

This is an early proof of connection, not a full AI game generator. The plugin currently creates a basic starter lobby, and adds hills or trees when those words appear in the prompt. Inspect the result in Studio and use Undo if needed. Do not publish generated work without reviewing it.

## Requirements

- Python 3
- Roblox Studio
- The website, Studio, and bridge running on the same PC
- Keep the bridge terminal open while connected

## Security

The bridge listens only on 127.0.0.1. Pairing uses a one-time code printed locally. Do not expose port 3210 to the internet. Never enter your Roblox password, GitHub token, or API secrets in this repository.
