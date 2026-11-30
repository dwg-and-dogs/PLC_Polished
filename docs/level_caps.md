# Hard level caps

Optional mode picked on the new-game options screen ("Hard level cap"). When it is
on, party Pokémon stop gaining Exp. at the current cap and Rare Candy will not raise
them past it. When it is off, the cap is still tracked but not enforced, so the
option can be turned on later (Continue -> reset initial options) and pick up the
correct cap.

## How it works

| Piece | Where |
|---|---|
| Option bit `LEVEL_CAP_OPT` (bit 2 of `wInitialOptions2`) | `constants/wram_constants.asm` |
| Menu row "Hard level cap" | `engine/menus/init_options.asm` |
| Saved cap byte `wLevelCap` (0 = never set = no cap) | `ram/wramx.asm` (took 1 byte from the unused block after `wCurBox`) |
| Cap values (`LEVEL_CAP_SILAS` ... `LEVEL_CAP_FINAL`), named for the boss you're working toward | `constants/battle_constants.asm` |
| New game sets `wLevelCap` to `LEVEL_CAP_SILAS` (16) | `ResetWRAM` in `engine/menus/intro_menu.asm` |
| `GetLevelCap` (home bank): returns `MAX_LEVEL`, or `wLevelCap` if the option is on | `home/pokemon.asm` |
| `SetLevelCap` special: **only ever raises** `wLevelCap` | `engine/events/specials.asm` |
| `levelcap N` script macro (`setval N` + `special SetLevelCap`) | `macros/scripts/events.asm` |
| "Lv. cap" line above Money on the trainer card, only when the option is on | `TrainerCard_PrintLevelCap` in `engine/menus/trainer_card.asm` |

Enforced in:

- **Battle Exp.** (`engine/battle/core.asm`): a mon at or above the cap gets no Exp.
  (it still gets EVs); Exp. is clamped to the cap level's Exp. total; the Exp. bar
  animation stops at the cap. This covers both Exp. Share key item passes
  (participants and benched mons) and the held Exp. Share, since they all go
  through `.participating` in `GiveExperiencePoints`.
- **Rare Candy** (`engine/items/item_effects.asm`): at or above the cap it behaves
  like it does at level 100 (tries to evolve, otherwise "won't have any effect").

Not enforced (on purpose, or left for later):

- Day-Care growth (`engine/events/happiness_egg.asm`, `.daycare_exp`) still uses
  `MAX_LEVEL`.
- Mons already above the cap (traded, gifts, or leveled before the option was
  turned on) keep their level; they just gain no Exp. until the cap passes them.
- A capped mon still takes its share when Exp. is split between participants,
  the same as a level 100 mon does in vanilla.

Current caps (normal-mode ace levels match these caps):

| Cap | Until you beat | Set by | Constant |
|---|---|---|---|
| 16 | Silas, Anarres Tower 3F | new game (`ResetWRAM`) | `LEVEL_CAP_SILAS` |
| 21 | Sandra, Gauldenrod Tower 4F | `AnarresTower3F.asm`, after `ENGINE_BOULDERBADGE` | `LEVEL_CAP_SANDRA` |
| 24 | Tyrus, Stadium Grounds | `GauldenrodTower4F.asm`, after `ENGINE_CASCADEBADGE` | `LEVEL_CAP_TYRUS` |
| 29 | Whitney, Radio Tower 5F | `StadiumGrounds.asm`, after the `BOBESH1` battle | `LEVEL_CAP_WHITNEY` |
| 33 | Falkner, Sprout Tower 3F | `RadioTower5F.asm`, after `ENGINE_PLAINBADGE` | `LEVEL_CAP_FALKNER` |
| 36 | Sybil, Tin Tower Old 3F | `SproutTower3F.asm`, after `ENGINE_ZEPHYRBADGE` | `LEVEL_CAP_SYBIL` |
| 40 | Remy and Nemo, Landing Docks | `TinTowerOld3F.asm`, after `ENGINE_THUNDERBADGE` | `LEVEL_CAP_DOCKS` |
| 43 | Chuck, Olivine Lighthouse 6F | `LandingDocks.asm`, after the Nemo (`KENSEY1`) battle | `LEVEL_CAP_CHUCK` |
| 45 | Pryce, Mahogany Gym | `OlivineLighthouse6F.asm`, after `ENGINE_STORMBADGE` | `LEVEL_CAP_PRYCE` |
| 48 | Petra, Grottoed Glacier B2F | `MahoganyGym.asm`, after `ENGINE_GLACIERBADGE` | `LEVEL_CAP_PETRA` |
| 51 | Amos, Rebels' Redoubt B2F | `GrottoedGlacierB2F.asm`, after `ENGINE_MARSHBADGE` | `LEVEL_CAP_AMOS` |
| 53 | Andrea, Clast's Cradle | `RebelsRedoubtB2F.asm`, after `ENGINE_SOULBADGE` | `LEVEL_CAP_ANDREA` |
| 60 | the credits (first time) | `ClastsCradleB1F.asm`, after `EVENT_BEAT_ADRINNA_MINE` | `LEVEL_CAP_FINAL` |
| 100 | (postgame) | `CreditsPokemonAll.asm`, with `EVENT_REACHED_CREDITS_ONCE` | `MAX_LEVEL` |

The debug "all badges" script in `maps/KurtsHouse.asm` also sets it to 100.

## Adding or changing a cap

- To change a value, edit its constant in `constants/battle_constants.asm`.
- To add a new step, add a constant there, then put `levelcap LEVEL_CAP_X` in the
  previous boss's script, after the battle (after `reloadmapafterbattle`, or right
  after the badge `setflag`), never before `startbattle`.
- `levelcap` works the same whether the option is on or off, and it can only raise
  the cap, so doing story beats in a different order or replaying a script is safe.
- `levelcap` overwrites the script variable (`hScriptVar`). Don't put it between a
  command that sets the variable (`checkevent`, `readdifficultymode`, `yesorno`, ...)
  and the `if...` that reads it.

## Endgame

- The final stretch (Brass Tower Roof: Mejimi, then Kurt; or the Timeless Tapestry
  route) is a run of boss fights you can't leave. It shares one cap, 60, set after
  Andrea, with no writes between those fights.
- The cap is lifted at the credits, not at the final battle, next to
  `setevent EVENT_REACHED_CREDITS_ONCE`, so the cap and the "beat the game" flag are
  saved (or lost) together. Both endings go through `CreditsPokemonAll`.
- A cap can't drop below the party: `SetLevelCap` only raises. Mons already above
  the cap keep their levels; they just stop gaining Exp.

## Possible follow-ups

- Different caps per difficulty: use `readdifficultymode` in the script and call
  `levelcap` with a different constant per branch.
- Cap Day-Care growth by comparing against `GetLevelCap` in `.daycare_exp` and when
  the mon is withdrawn.
