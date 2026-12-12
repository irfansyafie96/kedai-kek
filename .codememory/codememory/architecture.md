# System Architecture & Code Map

<!-- Document high-level topology, Mermaid flowcharts and ER diagrams, service boundaries, screen-to-service-to-table flows, and multi-table sync rules here. -->

## High-Level Flow

```mermaid
flowchart LR
    Batter["BatterCounter<br/>(Raw, None)"] --> Oven["Oven<br/>(4s Baked / 10s Burned)"]
    Oven --> Frost["FrostingCounter<br/>(Strawberry / Chocolate / Vanilla)"]
    Frost --> Serve["ServingCounter"]
    Serve --> Cust["West Window Queue<br/>(+25/30 RM, +Tip)"]
    Oven -. "Wrong/Extra Cake" .-> Hold["HoldingTable (3 Slots)"]
    Frost -. "Wrong/Extra Cake" .-> Hold
    Hold -. "Pick Up Later" .-> Frost
    Hold -. "Pick Up Later" .-> Serve
    Oven -. "Burned" .-> Trash["TrashBin"]
    Frost -. "Discard" .-> Trash
```

## Workspace Layout (`Workspace.BakeryMap`)

* **Floor & Bounds:** 44x1x44 `Floor` centered at `(40.39, 0.5, -0.15)` (top surface at `y = 1`), enclosed by 22-stud-tall anchored perimeter walls (`y = 1..23`) and `Interior.Ceiling` (bottom at `y = 23.0`) for full-view camera clearance.
    * **West Doorway:** 10-stud opening at `z = -5..5` with `WestWall_DoorHeader` above `DoorLintel` (`y = 8.325..23.0`), facing `SpawnLocation` and the exterior sidewalk/road.
    * **West Shop Window:** Framed counter window at `x = 18.5, z = 12` behind `ServingCounter` with `QueueMark_1..3` outside (`x = 14.5, z = 12, 15.75, 19.5`).
    * **Upgrade Pads (`Workspace.BakeryMap.UpgradePads`):** Floor pads (`OvenSpeedPad`, `PatiencePad`, `PayRatePad`) along `z = 14` (`x = 40, 49, 58`).
* **Stations (`Workspace.BakeryMap.Stations`):** Anchored Models with a `Body` Part, `ProximityPrompt`(s), and a two-line `StationLabel` `BillboardGui` aligned `1.4` studs above each station's bounding-box `topY`:

    | Station | Position (`x, y, z`) | Interaction |
    | :--- | :--- | :--- |
    | `BatterCounter` | `(24, 2.5, -18)` | Grab `Raw` `CakeTool` (`E`) |
    | `Oven` | `(32, 3, -18)` | Bake 4s (`Baked`) / 10s (`Burned`) (`E`) |
    | `FrostingCounter` | `(40, 2.5, -18)` | Add `Strawberry` (`E`/`ButtonX`), `Chocolate` (`F`/`ButtonY`), or `Vanilla` (`G`/`ButtonB`) frosting |
    | `ServingCounter` | `(20.6, 2.5, 12)` | Serve matching `Baked` cake to `queue[1]` (`E`) |
    | `TrashBin` | `(56, 2.5, -18)` | Destroy held `CakeTool` (`E`) |
    | `HoldingTable` | `(59.2, 2.8, -2)` | Park (`E`/`ButtonX`) or pick up (`F`/`ButtonY`) up to 3 cakes |

## Server Script Map (`ServerScriptService`)

| Script | Type | Responsibilities |
| :--- | :--- | :--- |
| `CakeModule` | `ModuleScript` | `CakeTool` creation, Attribute-driven visuals, range/cooldown `guard`, head-mounted `Notice` `BillboardGui` |
| `LeaderboardManager` | `Script` | Initializes `leaderstats/RM` (`IntValue = 0`) on player join |
| `KitchenManager` | `Script` | Handles `BatterCounter`, `Oven`, `FrostingCounter`, `TrashBin`, and `HoldingTable` |
| `CustomerManager` | `Script` | Spawns R6 NPCs, manages queue, 35s patience countdown, and `ServingCounter` payouts (`+25 RM` Strawberry/Chocolate, `+30 RM` Vanilla, `+10 RM` speed tip) |

## Shared Instance Attributes (V2 Co-op Ready)

| Instance | Attribute | Values / Format | Purpose |
| :--- | :--- | :--- | :--- |
| `CakeTool` | `Stage` | `Raw`, `Baked`, `Burned` | Current cake state |
| `CakeTool` | `Frosting` | `None`, `Strawberry`, `Chocolate`, `Vanilla` | Applied topping |
| `Oven.Body` | `IsOccupied` | `boolean` | Whether a cake is inside |
| `Oven.Body` | `Stage` | `Empty`, `Baking`, `Baked`, `Burned` | Current oven bake state |
| `Oven.Body` | `BakeStart` | `number` (server time) | Authoritative bake timestamp |
| `HoldingTable.Body` | `IsOccupied` | `boolean` | `true` when all 3 slots are full |
| `HoldingTable.Body` | `Slot1`..`Slot3` | `""` or `"Stage\|Frosting"` | Stored cake per slot |
| `Customer` (Model) | `Order` | `Strawberry`, `Chocolate`, `Vanilla` | Requested cake flavor (`Vanilla` text in cream `(255, 245, 200)`) |
| `Customer` (Model) | `Patience` | `number` (`0..1`) | Remaining patience ratio |
| `Customer` (Model) | `State` | `Waiting`, `Happy`, `Angry` | Queue lifecycle state |
| `Customer` (Model) | `Arrived` | `boolean` | Starts patience drain on arrival |
