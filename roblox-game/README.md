# Roblox Obstacle Course – Basic Game

A ready-to-play Roblox **Obby (Obstacle Course)** game built entirely with Lua scripts.
No external assets or toolboxes required – everything is generated procedurally at run-time.

---

## Game Features

| Feature | Details |
|---|---|
| **4 Stages** | Increasing difficulty across a linear obstacle course |
| **Moving Platforms** | Vertically oscillating platforms in Stage 2 |
| **Spinning Blades** | Rotating kill-bricks in Stage 3 |
| **Bouncing Hazards** | Bouncing killer balls in Stage 4 |
| **Coins** | 13 collectible coins (+10 each), +100 finish bonus |
| **Checkpoints** | 2 mid-course checkpoints that save your position |
| **Double Jump** | Press Space twice in the air |
| **Sprint** | Hold Shift to run faster |
| **Leaderboard** | Live Coins and Stage displayed on the sidebar |
| **HUD** | Coin counter, stage label, toast notifications, death overlay |

---

## File Structure

```
roblox-game/
├── ServerScriptService/
│   └── GameManager.server.lua   ← Main server script (map, coins, obstacles, leaderboard)
├── StarterPlayerScripts/
│   └── PlayerController.client.lua  ← Double-jump, sprint, camera
├── StarterGui/
│   └── HUD.client.lua           ← On-screen HUD (coins, stage, toasts, death screen)
└── README.md
```

---

## How to Import into Roblox Studio

### Method A – Manual Copy-Paste (fastest)

1. Open **Roblox Studio** → `File → New` → choose any template (blank works best).
2. In the **Explorer** panel, locate:
   - `ServerScriptService`
   - `StarterPlayer → StarterPlayerScripts`
   - `StarterGui`
3. For each script below, **right-click** the folder → **Insert Object** → **Script** (server) or **LocalScript** (client), rename it, then paste the code:

| File | Studio location | Script type |
|---|---|---|
| `GameManager.server.lua` | `ServerScriptService` | Script |
| `PlayerController.client.lua` | `StarterPlayer > StarterPlayerScripts` | LocalScript |
| `HUD.client.lua` | `StarterGui` | LocalScript |

4. Press **Play** (F5) – the map, coins, and obstacles are all generated automatically!

### Method B – Rojo (recommended for teams)

If you use [Rojo](https://rojo.space/) for file-sync:

1. Install the Rojo plugin in Roblox Studio.
2. Add a `default.project.json` (see below) to the root of this folder.
3. Run `rojo serve` in this folder, then click **Connect** in Studio.

**`default.project.json`** (place in `roblox-game/` folder):
```json
{
  "name": "ObstacleCourse",
  "tree": {
    "$className": "DataModel",
    "ServerScriptService": {
      "$className": "ServerScriptService",
      "GameManager": {
        "$path": "ServerScriptService/GameManager.server.lua"
      }
    },
    "StarterPlayer": {
      "$className": "StarterPlayer",
      "StarterPlayerScripts": {
        "$className": "StarterPlayerScripts",
        "PlayerController": {
          "$path": "StarterPlayerScripts/PlayerController.client.lua"
        }
      }
    },
    "StarterGui": {
      "$className": "StarterGui",
      "HUD": {
        "$path": "StarterGui/HUD.client.lua"
      }
    }
  }
}
```

---

## Controls

| Action | Key |
|---|---|
| Move | WASD / Arrow Keys |
| Jump | Space |
| Double Jump | Space (while in the air) |
| Sprint | Hold Left/Right Shift |

---

## Gameplay Walkthrough

```
[SPAWN] → Platform 1 (gap) → Platform 2
       → [Moving Platforms] → Platform 3
       → [CHECKPOINT 1] ✔
       → Platform 4 (Spinning Blades x3)
       → [CHECKPOINT 2] ✔
       → Narrow Path (Bouncing Balls x4)
       → [FINISH LINE] 🏆 (+100 bonus coins)
```

---

## Extending the Game

- **Add more stages**: Duplicate platform sections in `GameManager.server.lua` and extend the `STAGE_NAMES` table in `HUD.client.lua`.
- **Persistent coins**: Add a `DataStoreService` save/load block in `GameManager.server.lua` using `player.UserId` as the key.
- **Shop**: Create a `BillboardGui` near spawn and wire up a `RemoteFunction` to exchange coins for power-ups.
- **Mobile support**: Add on-screen jump/sprint buttons using `TouchTapInWorld` or a dedicated mobile button in `HUD.client.lua`.

---

## License

Free to use for personal or educational Roblox projects.
