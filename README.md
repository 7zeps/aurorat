# Aurorat Loader

`loader.lua` picks the build for the current game and prepares the Aurorat workspace.

## Loadstring

After downloading the selected build from the repo, the loader compiles it with `loadstring` and executes the resulting chunk:

```lua
local chunk, err = loadstring(source)
if not chunk then
    return warn("Aurorat failed to compile: " .. tostring(err))
end
return chunk()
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
