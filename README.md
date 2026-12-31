# Aurorat Loader

`loader.lua` picks the build for the current game and prepares the Aurorat workspace.

## Loadstring
```lua
loadstring(game:HttpGet("https://raw.githubusercontent.com/7zeps/aurorat/main/loader.lua"))()
```

The chunk is the `src/<build>.lua` file for the current place id.

## Workspace layout

The loader creates or uses:

- `aurorat recode/assets/`
- `aurorat recode/assets/fonts/`
- `aurorat recode/assets/hitsounds/`
- `aurorat recode/assets/icons/`
- `aurorat recode/themes/`
- `aurorat recode/welcomed.txt`
- `aurorat recode/aurorat recode/settings/games/<profile>/`

Missing files are downloaded only when absent.
