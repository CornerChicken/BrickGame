# Progress

Tick items off as you go. Keep each milestone small and playable before moving on.

## M0: Setup
- [ ] Install Git, Rokit, Rojo, and the Rojo Studio plugin (see README)
- [ ] `rojo serve`, connect from Studio, and see "[Client] started" in Output
- [ ] Enable Studio Access to API Services, play test, check that Cash shows on the player list
- [ ] First commit and push to GitHub
- [x] Pick the concept: Smash 1 Million Bricks

## M1: Core loop (you write this; DataService is your example)
- [ ] `WallService`: build a small 10×10 wall of Parts from code (two nested `for` loops). Store each brick's row with `brick:SetAttribute("Row", y)`.
- [ ] Client: crosshair + `workspace:Raycast` from the camera. While E is held on a brick, fill a progress bar; when it's full, fire a RemoteEvent `PullBrick(brick)`.
- [ ] Server: validate (row ≤ ReachRows, within range, hold time passed since last pull), then add 1 to `Bricks` (up to Capacity) and destroy the brick.
- [ ] While the bottom row is empty, tween the wall down one row and update every brick's Row.
- [ ] Sell pad: a Part with `.Touched`. Turn `Bricks` into `Cash`, then set `Bricks` to 0.
  - Hint: get the player with `Players:GetPlayerFromCharacter(hit.Parent)`, and add a short cooldown.
- [ ] A simple ScreenGui showing Bricks / Capacity

## M2: Upgrades
- [ ] RemoteEvent `BuyUpgrade(upgradeName)`. The server checks the name, the cost (`Config.GetUpgradeCost`) and the player's cash.
- [ ] Shop UI that reads prices from Config
- [ ] Auto-collector upgrade (idle income)

## M2.5: Walls & tools
- [ ] Wall list in Config; clearing a wall loads the next one and unlocks the next tool for purchase
- [ ] Tool models (Tool instances held in first person), each with its own upgrade levels

## M3: World & models
- [ ] Block out the map with plain Parts first, then swap in real models
- [ ] Lighting: Atmosphere, Bloom, day/night (`Lighting.ClockTime`)

## M4: Twist event
- [ ] EventService: a state machine (Day → Warning → Event → Reward)
- [ ] Enemies/hazards + rewards

## M5: Lobby (needs the game published)
- [ ] Second place in the experience: the lobby. Use a second Rojo project file, e.g. `lobby.project.json`.
- [ ] Party pads → `TeleportService:ReserveServer` → teleport the group together

## M5b: Retention
- [ ] Rebirth/prestige multiplier
- [ ] Global leaderboard (OrderedDataStore), badges

## M6: Polish & ship
- [ ] Sounds, particles, tutorial arrows, mobile buttons
- [ ] Publish, add an icon and thumbnails, put a GIF + game link in the README

## Log
- 2026-12-20: Project scaffolded (Rojo, Config, DataService).
