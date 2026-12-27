# Design Notes

## 1. Concept brainstorm

All of these use the same core loop: **collect → carry → sell → upgrade → collect faster**.
What makes each one different is the *twist*: the thing that interrupts the loop now and then.

| # | Working title | Collect | Twist (event) | Models needed |
|---|---|---|---|---|
| A | **Light the Night** | Gather fireflies/oil and light lanterns around your camp | Every night, shadow creatures creep toward your camp. Lit lanterns push them back; dark areas get raided. | Lanterns, trees, camp, simple blob enemies |
| B | **Scrap 1 Million Robots** | Take apart broken robots for scrap | "Rogue wave": some robots reboot and chase you. Beat them for rare parts. | Boxy robots (easy in Blender), scrap piles, workbench |
| C | **Dig to the Core** | Dig blocks downward; deeper layers are worth more | Random cave-ins and lava surges; build supports to survive | Blocks with different textures, drill tools |
| D | **Deliver 1 Million Packages** | Sort packages from a conveyor and deliver them | "Rush hour": orders double, timers appear, bonus cash | Boxes, conveyor, trucks |

**My pick: A (Light the Night).**
- The twist is built into the loop: what you buy (lanterns) is also what protects you at night.
- The models are simple (low-poly lanterns and blob enemies), and lighting effects do most of the work to make it look good.
- A day/night cycle plus a wave system gives you good things to talk about on a resume: state machines, server-authoritative combat, NPC pathfinding.

Option B is the safer fallback if you want less AI/enemy work.

> **Decision (2026-12-21): Smash 1 Million Bricks.** Concepts A–D above are kept only for reference.

## 2. Core loop: Smash 1 Million Bricks

1. **Pull**: hold E on a brick (ProximityPrompt `HoldDuration`) → `Bricks` goes up (capped by `Capacity`).
2. **Sell**: drop bricks at the sell pad → `Cash`.
3. **Upgrade**: faster pulls, more hands, better tools, a bigger bag.
4. **Advance**: clear a wall → unlock the next wall and tool tier.
5. **Rebirth** (later): permanent multiplier.

**Hold time** = `brick Toughness / tool Power`. One formula drives the whole game: upgrades raise Power, and later walls raise Toughness.

**Three equipment types:**
| Type | Owned by | Examples | Notes |
|---|---|---|---|
| Handheld | Each player | Hands, Chisel, Hammer, Sledgehammer, Jackhammer | Bought and upgraded with your own cash |
| Vehicles | The lobby (anyone can drive) | Scissor lift (+reach rows), Wrecking Ball crane | Lifts tie into vertical reach. Bought from a **shared pot**: anyone can put in any amount, including the full price, and the vehicle unlocks when the pot reaches the price. Pot money is saved with the lobby, so contributions aren't lost if someone leaves. |
| Autonomous | Each player | Drones | Pull slowly on their own. Bricks go into the **owner's storage**, so they stop when it's full. This keeps selling relevant and stops AFK farming. Their pulls still count toward the shared wall. |

**Tool ladder (handheld)** (each tool has its own upgrade levels):
Hands (1 → 2 bricks per pull) → Chisel → Hammer → Sledgehammer (hits a small radius) → Jackhammer (auto-pulls while held) → **Wrecking Ball machine** (end game: big area, long cooldown).
Balancing the wrecking ball: it is expensive, has a cooldown, and the walls it's meant for have high Toughness. That makes it a big upgrade without breaking the earlier walls.

### Decisions (2026-12-21)
- **Lobby based.** Players start in a lobby place, form a party, and get teleported together to a private game server (`TeleportService` + reserved servers). The party shares **one wall**.
- **Forced first person** (`StarterPlayer.CameraMode = LockFirstPerson`, already set in `default.project.json`).
- **Reach.** Vertical reach is a **fixed** number of bottom rows (`REACH_ROWS`, e.g. 5; maybe set per tool later). **Horizontal pull distance is the upgradable stat** (less walking). The server shares it with the client through a player attribute, and the server re-checks it. Bricks above the reach rows leave holes, which is fine visually.
- **Wall drop:** when **any** row becomes empty (not just the bottom one), the bricks above it drop one row, so no part of the wall floats over a gap.
- **Aiming:** first person + crosshair. The client raycasts from the camera to find the brick, shows a hold-E progress bar, then fires `PullBrick(brick)`. The server checks the brick's row ≤ ReachRows, the distance, and that at least the hold time has passed since the player's last pull. This replaces ProximityPrompts, which get confusing with many bricks close together. It also supports future radius tools: the server takes the hit brick and removes every reachable brick within the radius.
- **Storage → sell.** Pulled bricks go into storage (`Bricks`, capped by `Capacity`). Players sell them at a separate sell location. Cash buys tool upgrades or new tools.
- **Wall sequence.** Walls are defined in a list in Config (size + Toughness + value per wall), e.g. a big first wall, a bigger one, then standard-size walls after that. Clearing a wall unlocks the next tool *for purchase*; it is not given for free.
- Only the bottom ~15 rows are real Parts. The rest of the wall is one tall textured part, so the height can look enormous.

**Twist (small, later):** golden bricks (10x value), timed bonus events.

- **Shared vs. individual:** wall progress (current wall, bricks left, tool unlocks) belongs to the whole lobby. Bricks, storage, cash, and owned/upgraded tools belong to each player and save to their account. A brick goes to whoever pulled it. A wall clear unlocks the next tool for everyone in the lobby, and each player still buys it with their own cash.
- **Saved lobbies under the host.** A second DataStore key, `Lobby_<hostUserId>`, holds: difficulty, current wall, bricks left, unlocked tools, owned vehicles, and vehicle pot balances. Only the host can start (load) their lobby; friends join it.
- **Difficulty** is picked by the host when creating a lobby. Harder = bigger walls + a small sell bonus (Config: `Difficulty.X = { WallSize, SellValue, GemMultiplier }`). The price curve is the same everywhere.
  - Some tools/upgrades are **Hard-locked**: visible on Easy with a "Requires Hard" label rather than just unaffordable.
  - **Extreme** (final difficulty): completing it gives an exclusive reward, free use of all gamepass perks (code checks `ownsPass or completedExtreme`), and a name on a Hall of Fame board (OrderedDataStore). The reward goes only to players who contributed at least X% of the bricks, so no one gets carried.
- **Gems (replay currency):** earned per player on wall clears and game completion, scaled by difficulty. Saved per player and spent on permanent perks that carry into new lobbies (e.g. starting cash, +storage). This is the "rebirth" layer.

**Testing note:** teleports don't work in Studio. Build the game place first and add the lobby near the end (M5), when the game is published.

Cost curve: `cost = BaseCost * Growth ^ level`, with Growth around 1.15. This is the standard incremental-game formula, and it is already in `src/shared/Config.luau`.

## 3. Code architecture

```
src/
  shared/   -> ReplicatedStorage.Shared       (Config, shared helpers; client AND server can read)
  server/   -> ServerScriptService.Server     (Main.server.luau + Services/*)
  client/   -> StarterPlayerScripts.Client    (UI, input, effects)
```

Rules worth following from day one (reviewers notice these):
- **The server owns all data.** The client only *asks* ("I want to buy upgrade X") through a RemoteEvent. The server checks that the player can afford it and that they are close enough to the thing they clicked, and only then makes the change. Never let the client send amounts of cash.
- **One service per system** (DataService, CollectService, ShopService, EventService). Each one is a ModuleScript with a `Start()` function that `Main.server.luau` calls.
- **Numbers live in Config**, not scattered through scripts. That makes balancing much easier.
- Rate-limit remotes (e.g. ignore collect requests faster than every 0.1 s).

## 4. Build workflow (Rojo + Studio)

- **Code** lives in `src/` and syncs into Studio with Rojo. It is versioned on GitHub.
- **Map/models** are built in Studio or Blender, saved in the place file and published to Roblox.
  For models you want in git, export them as `.rbxm` into an `assets/` folder and map that folder in `default.project.json`.
- Turn on Studio → Game Settings → Security → **Enable Studio Access to API Services**, or DataStores won't work in Studio.

## 5. Resources

**Learning**
- Roblox Creator Docs: https://create.roblox.com/docs (Scripting → "Remote events", "Data stores")
- Luau language: https://luau.org
- Rojo: https://rojo.space/docs
- Roblox DevForum: https://devforum.roblox.com (Community Resources / Tutorials)

**Models & art** (always check the license)
- Kenney: https://kenney.nl/assets (CC0 low-poly packs: nature, survival kit, etc.)
- Quaternius: https://quaternius.com (CC0 low-poly characters and props; good for blob enemies)
- Poly Pizza: https://poly.pizza (mixed licenses; credit CC-BY authors in the README)
- Roblox Creator Store (Toolbox): fine for meshes, but **delete any scripts inside free models**. They are a common source of backdoors.
- Style tip: low-poly, flat colors, plus Roblox `Atmosphere`, `Bloom` and `PointLight`s looks polished for little effort.

**Audio**: the Roblox Creator Store audio tab (licensed music and SFX).

**Later upgrades**: ProfileStore (session-locked saving, by loleris), Wally (package manager), Selene/StyLua (lint/format; configs already included).
