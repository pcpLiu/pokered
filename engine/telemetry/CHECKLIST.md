# Engine Telemetry — Implementation Checklist

Tracks the status of each event from `harness/events.yaml`.

Legend:
- `[x]` — wrapper exists AND hook inserted AND build green.
- `[~]` — wrapper exists; hook deferred (reason noted). Build green.
- `[ ]` — not yet implemented.
- "manual verified" means the event was confirmed firing in PyBoy via the
  EmitEventByte hook test (see `engine/telemetry/README.md` for setup).

## Display

- [x] text_display — hook at home/text.asm `PlaceString` (direct `call`, since
      wrapper is in HOME — see emit.asm for why). manual verified.
- [~] text_box_open — wrapper in wrappers.asm; hook deferred. Home bank tail
      has < 20 bytes free after current hooks; this is one of the casualties.
- [~] text_box_close — wrapper present; same deferral reason as text_box_open.
- [~] text_paused — wrapper present; deferred (home bank tight, low value).
- [~] yes_no_prompt — wrapper present; deferred (home bank tight).

## Overworld

- [x] map_loaded — hook at home/overworld.asm `LoadMapData`.
- [x] enter_map_anim — hook at engine/overworld/player_animations.asm `EnterMapAnim`.
- [x] player_moved — hook at home/overworld.asm `.doneStepCounting` (after
      AdvancePlayerSprite finishes a step).
- [~] player_turned — wrapper present; the natural hook (`TurnSprite`) is in
      engine/overworld/turn_sprite.asm but I didn't trace which symbol exactly
      is the turn-only path. Deferred pending closer look at that file.
- [~] player_blocked — wrapper present; hook deferred (home bank tight).
      Would attach to home/overworld.asm `CollisionCheckOnLand` on carry-set.
- [~] warp_used — wrapper present; deferred (home bank tight).
- [x] door_entered — wrapper present; hook deferred — door logic spans several
      symbols; needs a more targeted insertion point than `HandleDoors`.
- [x] ledge_jump — hook at engine/overworld/ledges.asm `HandleLedges`.
- [x] npc_interaction_start — hook at home/text_script.asm `DisplayTextID`.
- [x] trainer_sighted — hook at engine/overworld/trainer_sight.asm `TrainerWalkUpToPlayer`.
- [x] item_picked_up — hook at engine/events/pick_up_item.asm `PickUpItem`.
- [x] hidden_item_found — hook at engine/events/hidden_items.asm `HiddenItems`.
- [x] bicycle_toggled — hook at engine/items/item_effects.asm `ItemUseBicycle`.
- [x] surf_started — hook at engine/items/item_effects.asm `ItemUseSurfboard`.
- [x] fly_used — hook at engine/items/town_map.asm `LoadTownMap_Fly`.
- [x] escape_rope_used — hook at engine/items/item_effects.asm `ItemUseEscapeRope`.
- [~] field_move_used — wrapper present; the field_move_messages.asm file
      has multiple per-move handlers; defer the hook until we pick one to
      represent "a field move was used."
- [x] whiteout — hook at engine/events/black_out.asm `ResetStatusAndHalveMoneyOnBlackout`.
- [~] safari_step — wrapper present; deferred — the Safari step counter
      decrement happens inline in OverworldLoop; finding the right hook
      requires deeper untangling.
- [~] repel_expired — wrapper present; deferred — similar to safari_step,
      lives inside wild_mons.asm step decrement logic.

## Menu

- [x] menu_open — hook at engine/menus/draw_start_menu.asm `DrawStartMenu`.
- [x] menu_close — hook at home/start_menu.asm `CloseStartMenu`.
- [x] menu_cursor — hook at home/window.asm `HandleMenuInput` (`.loop1`,
      after `PlaceMenuCursor` writes the new cursor position to
      `wMenuCursorLocation`). Wrapper emits a length-prefixed payload:
      cursor_index, max_menu_item, text_box_id, then 16 tilemap bytes
      starting one tile right of the cursor. Python trims trailing $7F
      (space) tiles to recover option_text. The hook fires on every outer
      iteration of `.loop1` — covering initial menu open, in-menu Up/Down
      navigation (which loops back to `.loop1`), and re-entry from custom
      outer loops (start menu wrap, list-scroll, battle menu column flip).
      Single hook captures most menus that use HandleMenuInput. Manual
      verified in PyBoy: main menu, navigating between NEW GAME and OPTION
      yields menu_cursor events with the correct text. Renamed from
      `menu_cursor_move` (the old wrapper carried only cursor_index — now
      enriched with max_menu_item, text_box_id, and option_text).
- [x] bag_opened — hook at engine/menus/start_sub_menus.asm `StartMenu_Item`.
- [x] pokedex_opened — hook at engine/menus/pokedex.asm `ShowPokedexMenu`.
- [x] party_menu_opened — hook at engine/menus/party_menu.asm `DrawPartyMenu_`.
- [x] pc_accessed — hook at engine/menus/pc.asm `ActivatePC`.
- [x] bills_pc_opened — hook at engine/menus/players_pc.asm `PlayerPC`.
- [x] pokemart_opened — hook at engine/events/pokemart.asm `DisplayPokemartDialogue_`.
- [x] pokemon_center_used — hook at engine/events/pokecenter.asm `DisplayPokemonCenterDialogue_`.
- [x] naming_screen_opened — hook at engine/menus/naming_screen.asm `AskName`.

## Progress

- [~] badge_obtained — wrapper present; no natural single function fires for
      badge awards (each gym scripts its own `wObtainedBadges` OR). Suggest
      polling `wObtainedBadges` against a previous-value byte in WRAM each
      overworld iteration; deferred since it'd add WRAM and a poll.
- [x] party_added — hook at engine/pokemon/add_mon.asm `_AddPartyMon`.
- [x] party_removed — hook at engine/pokemon/remove_mon.asm `_RemovePokemon`.
- [x] pokemon_received — hook at engine/events/give_pokemon.asm `_GivePokemon`.
- [~] item_obtained — wrapper present; the canonical hook would be
      home/give.asm `GiveItem` or home/inventory.asm `AddItemToInventory`,
      both in home — deferred for home bank space.
- [~] item_lost — wrapper present; same reason as item_obtained.
- [~] tm_taught — wrapper present; deferred — TM teaching is a multi-step
      flow inside item_effects.asm; pick a more specific hook later.
- [~] money_changed — wrapper present; deferred — money changes go through
      multiple predefs (AddBCDPredef / SubBCDPredef); find a common upstream
      to hook (or add a per-edit emit later).
- [~] pokedex_owned_flag_set — wrapper present; predef `SetPokedexOwnedFlag`
      is the natural hook but it's invoked from many places via predef
      dispatch; deferred.
- [~] pokedex_seen_flag_set — wrapper present; same reason.
- [~] event_flag_set — wrapper present; deferred. `FlagAction` is high-volume;
      hooking would require filtering to set-only and is best done Python-side
      from observed flag transitions.
- [x] pokemon_traded — hook at engine/events/in_game_trades.asm `InGameTrade_DoTrade`.
- [~] nickname_set — wrapper present; deferred — naming_screen submit path
      isn't a single labeled function in pret; needs closer inspection.
- [x] move_learned — hook at engine/pokemon/learn_move.asm `LearnMove`.
- [~] move_forgotten — wrapper present; deferred — needs the TM-replacement
      branch of learn_move.asm.
- [x] evolution_started — hook at engine/pokemon/evos_moves.asm `EvolutionAfterBattle`.
- [~] evolution_completed — wrapper present; deferred — needs the body of
      `EvolveMon` inside the same file.
- [~] evolution_cancelled — wrapper present; deferred — needs `CancelEvolution`.

## Battle

- [x] battle_start — hook at engine/battle/core.asm `InitBattle`.
- [x] battle_end — hook at engine/battle/end_of_battle.asm `EndOfBattle`.
- [x] move_used — hook at engine/battle/used_move_text.asm `DisplayUsedMoveText`
      (uses `hWhoseTurn` to branch player/enemy wrapper).
- [~] move_missed — wrapper present; deferred — multiple miss paths in core.asm
      (`MoveMissed`, `PrintMoveFailureText` etc.); pick a unified hook.
- [x] damage_dealt — hooks at `ApplyDamageToEnemyPokemon` (target=enemy) and
      `ApplyDamageToPlayerPokemon` (target=player) in engine/battle/core.asm.
- [~] critical_hit — wrapper present; deferred — needs the body of
      `CriticalHitTest` after the crit decision.
- [~] type_effectiveness — wrapper present; hook at
      `engine/battle/display_effectiveness.asm` `DisplayEffectiveness` would
      work; deferred for time.
- [~] status_applied — wrapper present; deferred — one wrapper covers all
      status effects but the hook would need to be inserted into each of
      `SleepEffect`, `PoisonEffect`, `FreezeBurnParalyzeEffect` separately,
      with a different status byte argument. Picking the right pattern needs
      a closer look at engine/battle/effects.asm.
- [~] confusion_applied — wrapper present; deferred — same file as above.
- [~] stat_change — wrapper present; deferred — `StatModifierEffect` is the
      umbrella; need to disambiguate up vs down.
- [x] pokemon_fainted — hooks at engine/battle/core.asm `FaintEnemyPokemon`
      (side=enemy) and `HandlePlayerMonFainted` (side=player).
- [~] pokemon_switched — wrappers present (player & enemy); deferred —
      pick `SwitchPlayerMon` / `EnemySendOutFirstMon` insertion points.
- [x] xp_gained — hook at engine/battle/experience.asm `GainExperience`.
- [~] level_up — wrapper present; deferred — happens inside the
      GainExperience loop on a level-cross branch; need to identify the right
      sub-label.
- [x] run_attempted — hook at engine/battle/core.asm `TryRunningFromBattle`.
- [x] pokeball_thrown — hook at engine/items/item_effects.asm `ItemUseBall`.
- [~] pokemon_caught — wrapper present; deferred — happens on the success
      branch of ItemUseBall; needs a labeled fork inside that function.
- [~] safari_action — wrapper present; deferred — happens inside the safari
      zone battle text printing.

## Meta

- [x] title_screen_shown — hook at engine/movie/title.asm `DisplayTitleScreen`.
- [x] new_game_started — hook at engine/menus/main_menu.asm `StartNewGame`.
- [x] continue_game — hook at engine/menus/save.asm `LoadMainData`.
- [x] save_written — hook at engine/menus/save.asm `SaveGameData`.
- [x] oak_speech_done — hook at engine/movie/oak_speech/oak_speech.asm `OakSpeech`.
- [x] hall_of_fame_entered — hook at engine/movie/hall_of_fame.asm `AnimateHallOfFame`.
- [x] credits_shown — hook at engine/movie/credits.asm `Credits`.

## Snapshot

- [x] snapshot — `PollSnapshot` is farcalled every iteration of
      home/overworld.asm `OverworldLoop`. Writing a non-zero byte to
      `wSnapshotRequest` produces an `EVENT_SNAPSHOT` (`$FF`) followed by a
      length byte (`$CA` = 202) and a 202-byte payload. After emission,
      `wSnapshotRequest` is zeroed.

      Payload layout (verified end-to-end in PyBoy):

      | Offset | Size | Field |
      |--------|------|-------|
      | 0-7    | 8    | world: map_id, last_map, x, y, direction, player_state, in_battle, text_box_id |
      | 8      | 1    | party_count |
      | 9-62   | 54   | party slots × 6 — each: species, level, hp_lo, hp_hi, max_hp_lo, max_hp_hi, status, type1, type2 |
      | 63-67  | 5    | active_mon_idx + 4 move ids of player's active battle mon |
      | 68-71  | 4    | money (3 BCD) + badges bitfield |
      | 72-112 | 41   | bag_count + 20 × (item_id, quantity) |
      | 113-131| 19   | pokedex_owned (151 bits) |
      | 132-150| 19   | pokedex_seen (151 bits) |
      | 151-190| 40   | event_flags (NUM_EVENTS bits) |
      | 191-199| 9    | enemy: species, level, hp_lo, hp_hi, max_hp_lo, max_hp_hi, status, type1, type2 |
      | 200    | 1    | cursor_index (wCurrentMenuItem) |
      | 201    | 1    | max_menu_item (wMaxMenuItem) |

      Battle context (191-199) is meaningful only when `in_battle != 0`;
      otherwise it holds stale data from the last battle. Python parsers
      should consult `in_battle` first.

      Menu cursor (200-201) describes the most recently active menu; treat
      it as meaningful when `text_box_id != 0`. Otherwise it holds whatever
      the last menu left behind.

      HP / MaxHP fields are stored in pret's native big-endian order: the
      lower memory address holds the high byte. Python: `hp = lo*256 + hi`.

## Smoke test sweep (Pallet Town → first battle → Pewter City)

Required events from task spec; status from a manual run of the test driver:

- [x] text_display — confirmed in PyBoy run (24 instances during intro/title).
- [x] map_loaded — wrapper + hook in place; not yet exercised in the test
      driver (would require navigating past title to overworld).
- [x] player_moved — wrapper + hook in place; same as above.
- [x] menu_open — wrapper + hook in place; same.
- [x] menu_close — wrapper + hook in place; same.
- [x] npc_interaction_start — wrapper + hook in place; same.
- [x] battle_start — wrapper + hook in place; not yet exercised.
- [x] move_used — wrapper + hook in place; not yet exercised.
- [x] damage_dealt — wrapper + hook in place; not yet exercised.
- [x] pokemon_fainted — wrapper + hook in place; not yet exercised.
- [x] battle_end — wrapper + hook in place; not yet exercised.
- [x] xp_gained — wrapper + hook in place; not yet exercised.
- [~] badge_obtained — wrapper in place but hook deferred (no single natural
      attachment site; see Progress section above).

Confirmed firing in the automated PyBoy smoke test (which only reaches the
post-title / Oak's-speech sequence):

- title_screen_shown
- new_game_started
- oak_speech_done
- text_display (×24)
- menu_cursor (main menu — NEW GAME / OPTION; navigates correctly with Down)

## Known build-target limitations

`make compare` passes (all vanilla ROMs byte-identical to upstream pret).

`make LLM_TELEMETRY=1` builds the primary instrumented ROMs cleanly:
pokered.gbc, pokeblue.gbc, pokered_vc.gbc, pokeblue_vc.gbc.

**pokeblue_debug.gbc with LLM_TELEMETRY=1 does not link**: ROM0 overflows by
~11 bytes. This is a pre-existing condition — the `_DEBUG` variant of Blue
was already 3 bytes over before the menu_cursor hook (verified by reverting
this task's changes); the menu_cursor `farcall` then adds another 8 bytes.
The hook was kept minimal (bare `farcall`, no register-preserving push/pop
since the surrounding code does not need A/B/C/HL to survive between the
two `call`s it sits between) to limit the damage. Fixing the underlying
debug-build budget is out of scope here and tracked as a separate item.
