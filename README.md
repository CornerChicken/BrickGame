# Incremental Game (working title)

A Roblox incremental/tycoon-style game: collect → sell → upgrade, with recurring events that interrupt the loop.
Written in Luau and synced with [Rojo](https://rojo.space).

## Setup (Windows)

1. Install **Git**: https://git-scm.com/download/win
2. Install **Rokit** (toolchain manager): https://github.com/rojo-rbx/rokit#installation
3. In this folder, run:
   ```powershell
   rokit init
   rokit add rojo-rbx/rojo
   rojo plugin install
   ```
   Optional linters: `rokit add Kampfkarren/selene` and `rokit add JohnnyMorganz/StyLua`
4. Open Studio with a new Baseplate and enable **Game Settings → Security → Studio Access to API Services**.
5. Run `rojo serve`, then in Studio click **Rojo → Connect**.

## Layout

| Folder | Becomes in Studio |
|---|---|
| `src/shared` | `ReplicatedStorage.Shared` |
| `src/server` | `ServerScriptService.Server` |
| `src/client` | `StarterPlayer.StarterPlayerScripts.Client` |

File names: `X.server.luau` = Script, `X.client.luau` = LocalScript, `X.luau` = ModuleScript.

Design notes: [docs/DESIGN.md](docs/DESIGN.md) · Progress: [docs/PROGRESS.md](docs/PROGRESS.md)
