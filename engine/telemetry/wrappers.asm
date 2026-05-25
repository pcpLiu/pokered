; Per-event wrapper routines.
;
; All wrappers live in a single "Telemetry Wrappers" ROMX section so they
; don't compete with the home bank for space. Hook sites reach them via
; `farcall EmitEvent_*`, which costs 8 bytes per hook. Wrappers themselves
; call EmitEventByte (in HOME) directly — home routines are reachable
; from any bank without bank switching.
;
; Convention: every wrapper preserves every CPU register. The caller pays
; only the farcall overhead.
;
; Payload conventions:
;   - WRAM bytes are emitted in the order listed in harness/events.yaml.
;   - Multi-byte values are emitted low-byte first (matches pret's WRAM layout).
;   - "side" byte: 0 = player, 1 = enemy.
;   - Zero-payload events emit only the event ID byte.
;
; The text_display wrapper stays in HOME (engine/telemetry/emit.asm) because
; PlaceString hands it a ROM-pointer DE; if we farcall into another bank,
; that pointer would alias into a bank that no longer holds the text data.

IF DEF(LLM_TELEMETRY)

SECTION "Telemetry Wrappers", ROMX

; ===========================================================================
; DISPLAY
; ===========================================================================

EmitEvent_TextBoxOpen::
	push af
	push bc
	ld a, EVENT_TEXT_BOX_OPEN
	call EmitEventByte
	ld a, c                ; PlaceString-style box width
	call EmitEventByte
	ld a, b                ; box height
	call EmitEventByte
	pop bc
	pop af
	ret

EmitEvent_TextBoxClose::
	push af
	ld a, EVENT_TEXT_BOX_CLOSE
	call EmitEventByte
	pop af
	ret

EmitEvent_TextPaused::
	push af
	ld a, EVENT_TEXT_PAUSED
	call EmitEventByte
	pop af
	ret

EmitEvent_YesNoPrompt::
	push af
	ld a, EVENT_YES_NO_PROMPT
	call EmitEventByte
	ld a, [wTwoOptionMenuID]
	call EmitEventByte
	pop af
	ret

; ===========================================================================
; OVERWORLD
; ===========================================================================

EmitEvent_MapLoaded::
	push af
	ld a, EVENT_MAP_LOADED
	call EmitEventByte
	ld a, [wCurMap]
	call EmitEventByte
	ld a, [wCurMapWidth]
	call EmitEventByte
	ld a, [wCurMapHeight]
	call EmitEventByte
	ld a, [wCurMapTileset]
	call EmitEventByte
	pop af
	ret

EmitEvent_EnterMapAnim::
	push af
	ld a, EVENT_ENTER_MAP_ANIM
	call EmitEventByte
	pop af
	ret

EmitEvent_PlayerMoved::
	push af
	ld a, EVENT_PLAYER_MOVED
	call EmitEventByte
	ld a, [wXCoord]
	call EmitEventByte
	ld a, [wYCoord]
	call EmitEventByte
	ld a, [wPlayerDirection]
	call EmitEventByte
	ld a, [wCurMap]
	call EmitEventByte
	pop af
	ret

EmitEvent_PlayerTurned::
	push af
	ld a, EVENT_PLAYER_TURNED
	call EmitEventByte
	ld a, [wPlayerDirection]
	call EmitEventByte
	pop af
	ret

EmitEvent_PlayerBlocked::
	push af
	ld a, EVENT_PLAYER_BLOCKED
	call EmitEventByte
	ld a, [wPlayerDirection]
	call EmitEventByte
	pop af
	ret

EmitEvent_WarpUsed::
	push af
	ld a, EVENT_WARP_USED
	call EmitEventByte
	ld a, [wLastMap]
	call EmitEventByte
	ld a, [wCurMap]
	call EmitEventByte
	ld a, [wDestinationWarpID]
	call EmitEventByte
	pop af
	ret

EmitEvent_DoorEntered::
	push af
	ld a, EVENT_DOOR_ENTERED
	call EmitEventByte
	pop af
	ret

EmitEvent_LedgeJump::
	push af
	ld a, EVENT_LEDGE_JUMP
	call EmitEventByte
	ld a, [wPlayerDirection]
	call EmitEventByte
	pop af
	ret

EmitEvent_NpcInteractionStart::
	push af
	ld a, EVENT_NPC_INTERACTION_START
	call EmitEventByte
	ldh a, [hSpriteIndex]
	call EmitEventByte
	ld a, [wCurMap]
	call EmitEventByte
	pop af
	ret

EmitEvent_TrainerSighted::
	push af
	ld a, EVENT_TRAINER_SIGHTED
	call EmitEventByte
	ld a, [wTrainerClass]
	call EmitEventByte
	pop af
	ret

EmitEvent_ItemPickedUp::
	push af
	ld a, EVENT_ITEM_PICKED_UP
	call EmitEventByte
	ld a, [wCurItem]
	call EmitEventByte
	ld a, [wItemQuantity]
	call EmitEventByte
	pop af
	ret

EmitEvent_HiddenItemFound::
	push af
	ld a, EVENT_HIDDEN_ITEM_FOUND
	call EmitEventByte
	ld a, [wCurItem]
	call EmitEventByte
	pop af
	ret

EmitEvent_BicycleToggled::
	push af
	ld a, EVENT_BICYCLE_TOGGLED
	call EmitEventByte
	ld a, [wWalkBikeSurfState]
	call EmitEventByte
	pop af
	ret

EmitEvent_SurfStarted::
	push af
	ld a, EVENT_SURF_STARTED
	call EmitEventByte
	pop af
	ret

EmitEvent_FlyUsed::
	push af
	ld a, EVENT_FLY_USED
	call EmitEventByte
	ld a, [wCurMap]
	call EmitEventByte
	pop af
	ret

EmitEvent_EscapeRopeUsed::
	push af
	ld a, EVENT_ESCAPE_ROPE_USED
	call EmitEventByte
	pop af
	ret

EmitEvent_FieldMoveUsed::
	push af
	ld a, EVENT_FIELD_MOVE_USED
	call EmitEventByte
	pop af
	ret

EmitEvent_Whiteout::
	push af
	ld a, EVENT_WHITEOUT
	call EmitEventByte
	ld a, [wPlayerMoney]
	call EmitEventByte
	ld a, [wPlayerMoney+1]
	call EmitEventByte
	ld a, [wPlayerMoney+2]
	call EmitEventByte
	pop af
	ret

EmitEvent_SafariStep::
	push af
	ld a, EVENT_SAFARI_STEP
	call EmitEventByte
	ld a, [wSafariSteps]
	call EmitEventByte
	pop af
	ret

EmitEvent_RepelExpired::
	push af
	ld a, EVENT_REPEL_EXPIRED
	call EmitEventByte
	pop af
	ret

; ===========================================================================
; MENU
; ===========================================================================

EmitEvent_MenuOpen::
	push af
	ld a, EVENT_MENU_OPEN
	call EmitEventByte
	pop af
	ret

EmitEvent_MenuClose::
	push af
	ld a, EVENT_MENU_CLOSE
	call EmitEventByte
	pop af
	ret

; EmitEvent_MenuCursor — length-prefixed event capturing current cursor state
; plus the highlighted option's tilemap text.
;
; Frame:  [$1C][len=$13][cursor_index][max_menu_item][text_box_id][16 tilemap bytes]
;
; The 16 tilemap bytes start at wMenuCursorLocation + 1 (one tile right of the
; cursor arrow). They are raw charmap codes; Python trims trailing $7F (space)
; tiles to recover the option text.
EmitEvent_MenuCursor::
	push af
	push bc
	push hl
	ld a, EVENT_MENU_CURSOR
	call EmitEventByte
	ld a, 19                      ; payload length = 3 fixed + 16 text
	call EmitEventByte
	ld a, [wCurrentMenuItem]
	call EmitEventByte
	ld a, [wMaxMenuItem]
	call EmitEventByte
	ld a, [wTextBoxID]
	call EmitEventByte
	; HL := wMenuCursorLocation + 1 (skip the '▶' tile itself)
	ld a, [wMenuCursorLocation]
	ld l, a
	ld a, [wMenuCursorLocation + 1]
	ld h, a
	inc hl
	ld c, 16
.tile_loop
	ld a, [hli]
	call EmitEventByte
	dec c
	jr nz, .tile_loop
	pop hl
	pop bc
	pop af
	ret

EmitEvent_BagOpened::
	push af
	ld a, EVENT_BAG_OPENED
	call EmitEventByte
	pop af
	ret

EmitEvent_PokedexOpened::
	push af
	ld a, EVENT_POKEDEX_OPENED
	call EmitEventByte
	pop af
	ret

EmitEvent_PartyMenuOpened::
	push af
	ld a, EVENT_PARTY_MENU_OPENED
	call EmitEventByte
	ld a, [wPartyCount]
	call EmitEventByte
	pop af
	ret

EmitEvent_PcAccessed::
	push af
	ld a, EVENT_PC_ACCESSED
	call EmitEventByte
	pop af
	ret

EmitEvent_BillsPcOpened::
	push af
	ld a, EVENT_BILLS_PC_OPENED
	call EmitEventByte
	ld a, [wCurrentBoxNum]
	call EmitEventByte
	pop af
	ret

EmitEvent_PokemartOpened::
	push af
	ld a, EVENT_POKEMART_OPENED
	call EmitEventByte
	pop af
	ret

EmitEvent_PokemonCenterUsed::
	push af
	ld a, EVENT_POKEMON_CENTER_USED
	call EmitEventByte
	pop af
	ret

EmitEvent_NamingScreenOpened::
	push af
	ld a, EVENT_NAMING_SCREEN_OPENED
	call EmitEventByte
	ld a, [wNamingScreenType]
	call EmitEventByte
	pop af
	ret

; ===========================================================================
; PROGRESS
; ===========================================================================

EmitEvent_BadgeObtained::
	push af
	ld a, EVENT_BADGE_OBTAINED
	call EmitEventByte
	ld a, [wObtainedBadges]
	call EmitEventByte
	pop af
	ret

EmitEvent_PartyAdded::
	push af
	ld a, EVENT_PARTY_ADDED
	call EmitEventByte
	ld a, [wCurPartySpecies]
	call EmitEventByte
	ld a, [wPartyCount]
	call EmitEventByte
	pop af
	ret

EmitEvent_PartyRemoved::
	push af
	ld a, EVENT_PARTY_REMOVED
	call EmitEventByte
	ld a, [wWhichPokemon]
	call EmitEventByte
	ld a, [wPartyCount]
	call EmitEventByte
	pop af
	ret

EmitEvent_PokemonReceived::
	push af
	ld a, EVENT_POKEMON_RECEIVED
	call EmitEventByte
	ld a, [wCurPartySpecies]
	call EmitEventByte
	pop af
	ret

EmitEvent_ItemObtained::
	push af
	ld a, EVENT_ITEM_OBTAINED
	call EmitEventByte
	ld a, [wCurItem]
	call EmitEventByte
	ld a, [wItemQuantity]
	call EmitEventByte
	pop af
	ret

EmitEvent_ItemLost::
	push af
	ld a, EVENT_ITEM_LOST
	call EmitEventByte
	ld a, [wCurItem]
	call EmitEventByte
	ld a, [wItemQuantity]
	call EmitEventByte
	pop af
	ret

EmitEvent_TmTaught::
	push af
	ld a, EVENT_TM_TAUGHT
	call EmitEventByte
	ld a, [wCurItem]       ; TM/HM item id
	call EmitEventByte
	ld a, [wWhichPokemon]
	call EmitEventByte
	pop af
	ret

EmitEvent_MoneyChanged::
	push af
	ld a, EVENT_MONEY_CHANGED
	call EmitEventByte
	ld a, [wPlayerMoney]
	call EmitEventByte
	ld a, [wPlayerMoney+1]
	call EmitEventByte
	ld a, [wPlayerMoney+2]
	call EmitEventByte
	pop af
	ret

EmitEvent_PokedexOwnedFlagSet::
	push af
	ld a, EVENT_POKEDEX_OWNED_FLAG_SET
	call EmitEventByte
	ld a, [wCurPartySpecies]  ; species being marked owned
	call EmitEventByte
	pop af
	ret

EmitEvent_PokedexSeenFlagSet::
	push af
	ld a, EVENT_POKEDEX_SEEN_FLAG_SET
	call EmitEventByte
	ld a, [wCurPartySpecies]
	call EmitEventByte
	pop af
	ret

EmitEvent_EventFlagSet::
	push af
	ld a, EVENT_EVENT_FLAG_SET
	call EmitEventByte
	pop af
	ret

EmitEvent_PokemonTraded::
	push af
	ld a, EVENT_POKEMON_TRADED
	call EmitEventByte
	pop af
	ret

EmitEvent_NicknameSet::
	push af
	ld a, EVENT_NICKNAME_SET
	call EmitEventByte
	pop af
	ret

EmitEvent_MoveLearned::
	push af
	ld a, EVENT_MOVE_LEARNED
	call EmitEventByte
	ld a, [wWhichPokemon]
	call EmitEventByte
	ld a, [wMoveNum]
	call EmitEventByte
	pop af
	ret

EmitEvent_MoveForgotten::
	push af
	ld a, EVENT_MOVE_FORGOTTEN
	call EmitEventByte
	ld a, [wWhichPokemon]
	call EmitEventByte
	pop af
	ret

EmitEvent_EvolutionStarted::
	push af
	ld a, EVENT_EVOLUTION_STARTED
	call EmitEventByte
	ld a, [wWhichPokemon]
	call EmitEventByte
	pop af
	ret

EmitEvent_EvolutionCompleted::
	push af
	ld a, EVENT_EVOLUTION_COMPLETED
	call EmitEventByte
	ld a, [wWhichPokemon]
	call EmitEventByte
	ld a, [wEvoNewSpecies]
	call EmitEventByte
	pop af
	ret

EmitEvent_EvolutionCancelled::
	push af
	ld a, EVENT_EVOLUTION_CANCELLED
	call EmitEventByte
	pop af
	ret

; ===========================================================================
; BATTLE
; ===========================================================================

EmitEvent_BattleStart::
	push af
	ld a, EVENT_BATTLE_START
	call EmitEventByte
	ld a, [wBattleType]
	call EmitEventByte
	ld a, [wIsInBattle]    ; 0 wild, 1 trainer, $ff lost - useful for type
	call EmitEventByte
	ld a, [wEnemyPartyCount]
	call EmitEventByte
	ld a, [wEnemyMonSpecies]
	call EmitEventByte
	pop af
	ret

EmitEvent_BattleEnd::
	push af
	ld a, EVENT_BATTLE_END
	call EmitEventByte
	ld a, [wBattleResult]
	call EmitEventByte
	pop af
	ret

EmitEvent_MoveUsedPlayer::
	push af
	ld a, EVENT_MOVE_USED
	call EmitEventByte
	xor a                   ; side = 0 (player)
	call EmitEventByte
	ld a, [wPlayerMoveNum]
	call EmitEventByte
	pop af
	ret

EmitEvent_MoveUsedEnemy::
	push af
	ld a, EVENT_MOVE_USED
	call EmitEventByte
	ld a, 1                 ; side = 1 (enemy)
	call EmitEventByte
	ld a, [wEnemyMoveNum]
	call EmitEventByte
	pop af
	ret

EmitEvent_MoveMissed::
	push af
	ld a, EVENT_MOVE_MISSED
	call EmitEventByte
	pop af
	ret

EmitEvent_DamageDealtToEnemy::
	push af
	ld a, EVENT_DAMAGE_DEALT
	call EmitEventByte
	ld a, 1                 ; target = enemy
	call EmitEventByte
	ld a, [wDamage]
	call EmitEventByte
	ld a, [wDamage+1]
	call EmitEventByte
	ld a, [wEnemyMonHP]
	call EmitEventByte
	ld a, [wEnemyMonHP+1]
	call EmitEventByte
	pop af
	ret

EmitEvent_DamageDealtToPlayer::
	push af
	ld a, EVENT_DAMAGE_DEALT
	call EmitEventByte
	xor a                   ; target = player
	call EmitEventByte
	ld a, [wDamage]
	call EmitEventByte
	ld a, [wDamage+1]
	call EmitEventByte
	ld a, [wBattleMonHP]
	call EmitEventByte
	ld a, [wBattleMonHP+1]
	call EmitEventByte
	pop af
	ret

EmitEvent_CriticalHit::
	push af
	ld a, EVENT_CRITICAL_HIT
	call EmitEventByte
	pop af
	ret

EmitEvent_TypeEffectiveness::
	push af
	ld a, EVENT_TYPE_EFFECTIVENESS
	call EmitEventByte
	ld a, [wDamageMultipliers]
	call EmitEventByte
	pop af
	ret

EmitEvent_StatusApplied::
	push af
	ld a, EVENT_STATUS_APPLIED
	call EmitEventByte
	pop af
	ret

EmitEvent_ConfusionApplied::
	push af
	ld a, EVENT_CONFUSION_APPLIED
	call EmitEventByte
	pop af
	ret

EmitEvent_StatChange::
	push af
	ld a, EVENT_STAT_CHANGE
	call EmitEventByte
	pop af
	ret

EmitEvent_PokemonFaintedEnemy::
	push af
	ld a, EVENT_POKEMON_FAINTED
	call EmitEventByte
	ld a, 1                 ; side = enemy
	call EmitEventByte
	ld a, [wEnemyMonSpecies]
	call EmitEventByte
	pop af
	ret

EmitEvent_PokemonFaintedPlayer::
	push af
	ld a, EVENT_POKEMON_FAINTED
	call EmitEventByte
	xor a                   ; side = player
	call EmitEventByte
	ld a, [wBattleMonSpecies]
	call EmitEventByte
	pop af
	ret

EmitEvent_PokemonSwitchedPlayer::
	push af
	ld a, EVENT_POKEMON_SWITCHED
	call EmitEventByte
	xor a
	call EmitEventByte
	ld a, [wBattleMonSpecies]
	call EmitEventByte
	pop af
	ret

EmitEvent_PokemonSwitchedEnemy::
	push af
	ld a, EVENT_POKEMON_SWITCHED
	call EmitEventByte
	ld a, 1
	call EmitEventByte
	ld a, [wEnemyMonSpecies]
	call EmitEventByte
	pop af
	ret

EmitEvent_XpGained::
	push af
	ld a, EVENT_XP_GAINED
	call EmitEventByte
	ld a, [wWhichPokemon]
	call EmitEventByte
	pop af
	ret

EmitEvent_LevelUp::
	push af
	ld a, EVENT_LEVEL_UP
	call EmitEventByte
	ld a, [wWhichPokemon]
	call EmitEventByte
	ld a, [wCurEnemyLevel]  ; reused as "new level" by GainExperience path
	call EmitEventByte
	pop af
	ret

EmitEvent_RunAttempted::
	push af
	ld a, EVENT_RUN_ATTEMPTED
	call EmitEventByte
	pop af
	ret

EmitEvent_PokeballThrown::
	push af
	ld a, EVENT_POKEBALL_THROWN
	call EmitEventByte
	ld a, [wCurItem]
	call EmitEventByte
	ld a, [wEnemyMonSpecies]
	call EmitEventByte
	pop af
	ret

EmitEvent_PokemonCaught::
	push af
	ld a, EVENT_POKEMON_CAUGHT
	call EmitEventByte
	ld a, [wEnemyMonSpecies]
	call EmitEventByte
	ld a, [wEnemyMonLevel]
	call EmitEventByte
	ld a, [wCurItem]
	call EmitEventByte
	pop af
	ret

EmitEvent_SafariAction::
	push af
	ld a, EVENT_SAFARI_ACTION
	call EmitEventByte
	pop af
	ret

; ===========================================================================
; META
; ===========================================================================

EmitEvent_TitleScreenShown::
	push af
	ld a, EVENT_TITLE_SCREEN_SHOWN
	call EmitEventByte
	pop af
	ret

EmitEvent_NewGameStarted::
	push af
	ld a, EVENT_NEW_GAME_STARTED
	call EmitEventByte
	pop af
	ret

EmitEvent_ContinueGame::
	push af
	ld a, EVENT_CONTINUE_GAME
	call EmitEventByte
	pop af
	ret

EmitEvent_SaveWritten::
	push af
	ld a, EVENT_SAVE_WRITTEN
	call EmitEventByte
	ld a, [wPlayTimeHours]
	call EmitEventByte
	ld a, [wPlayTimeMinutes]
	call EmitEventByte
	pop af
	ret

EmitEvent_OakSpeechDone::
	push af
	ld a, EVENT_OAK_SPEECH_DONE
	call EmitEventByte
	pop af
	ret

EmitEvent_HallOfFameEntered::
	push af
	ld a, EVENT_HALL_OF_FAME_ENTERED
	call EmitEventByte
	pop af
	ret

EmitEvent_CreditsShown::
	push af
	ld a, EVENT_CREDITS_SHOWN
	call EmitEventByte
	pop af
	ret

; ===========================================================================
; SNAPSHOT — pull-mode full state dump.
;
; OverworldLoop farcalls PollSnapshot each iteration. If wSnapshotRequest is
; zero, this returns immediately (the no-op fast path). Otherwise it emits
; a snapshot event and clears the request flag.
;
; Frame layout: [$FF][length=$CA][202 payload bytes].
;
; Payload layout (200 bytes):
;   Offset  Size  Field
;   ------  ----  -----
;   0       1     map_id          (wCurMap)
;   1       1     last_map        (wLastMap)
;   2       1     x               (wXCoord)
;   3       1     y               (wYCoord)
;   4       1     direction       (wPlayerDirection)
;   5       1     player_state    (wWalkBikeSurfState: 0=walk, 1=bike, 2=surf)
;   6       1     in_battle       (wIsInBattle: 0=none, 1=wild, $ff=trainer)
;   7       1     text_box_id     (wTextBoxID — 0 when no dialog active)
;   8       1     party_count     (wPartyCount)
;   9-62    54    party slots × 6 — each is 9 bytes:
;                   species, level, hp_lo, hp_hi, max_hp_lo, max_hp_hi,
;                   status, type1, type2
;                 (HP / MaxHP are big-endian per pret convention.)
;   63      1     active_mon_idx  (wPlayerMonNumber — 0..5)
;   64-67   4     active_moves    (move ids of player's active battle mon)
;   68-70   3     money           (3 bytes BCD, low to high)
;   71      1     badges          (wObtainedBadges bitfield)
;   72      1     bag_count       (wNumBagItems)
;   73-112  40    bag_items       (20 × {item_id, quantity}; unused slots
;                                  may be $ff, read bag_count to know how many)
;   113-131 19    pokedex_owned   (151 bits, low species id first)
;   132-150 19    pokedex_seen    (151 bits, low species id first)
;   151-190 40    event_flags     (NUM_EVENTS bits in wEventFlags)
;   191     1     enemy_species   (wEnemyMonSpecies)
;   192     1     enemy_level     (wEnemyMonLevel)
;   193     1     enemy_hp_lo     (wEnemyMonHP — see endian note above)
;   194     1     enemy_hp_hi     (wEnemyMonHP+1)
;   195     1     enemy_max_hp_lo (wEnemyMonMaxHP)
;   196     1     enemy_max_hp_hi (wEnemyMonMaxHP+1)
;   197     1     enemy_status    (wEnemyMonStatus)
;   198     1     enemy_type1     (wEnemyMonType1)
;   199     1     enemy_type2     (wEnemyMonType1+1 == wEnemyMonType2)
;   200     1     cursor_index    (wCurrentMenuItem)
;   201     1     max_menu_item   (wMaxMenuItem)
;
; Battle-context bytes (191-199) are meaningful only when in_battle != 0;
; otherwise they may hold stale data from the last battle. The Python parser
; should consult in_battle before interpreting them.
;
; cursor_index / max_menu_item describe the most recently active menu and are
; meaningful when text_box_id != 0 (i.e. a menu is open). When no menu is open
; they hold whatever the last menu left behind.
; ===========================================================================

PollSnapshot::
	push af
	ld a, [wSnapshotRequest]
	and a
	jr z, .skip
	call EmitEvent_Snapshot
	xor a
	ld [wSnapshotRequest], a
.skip
	pop af
	ret

EmitEvent_Snapshot::
	push af
	push bc
	push de
	push hl

	ld a, EVENT_SNAPSHOT
	call EmitEventByte
	ld a, 202                       ; payload length
	call EmitEventByte

	; --- World (8 bytes) ---
	ld a, [wCurMap]
	call EmitEventByte
	ld a, [wLastMap]
	call EmitEventByte
	ld a, [wXCoord]
	call EmitEventByte
	ld a, [wYCoord]
	call EmitEventByte
	ld a, [wPlayerDirection]
	call EmitEventByte
	ld a, [wWalkBikeSurfState]
	call EmitEventByte
	ld a, [wIsInBattle]
	call EmitEventByte
	ld a, [wTextBoxID]
	call EmitEventByte

	; --- Party count (1 byte) ---
	ld a, [wPartyCount]
	call EmitEventByte

	; --- Party mons (9 bytes × 6 = 54 bytes) ---
	; Walks wPartyMon1..wPartyMon6 with party_struct stride (44 bytes).
	; For each slot emit: species, level, hp_lo, hp_hi, max_hp_lo, max_hp_hi,
	;                     status, type1, type2.
	ld hl, wPartyMon1
	ld c, PARTY_LENGTH
.party_loop
	push hl                         ; #A: save mon base
	; species (offset 0)
	ld a, [hl]
	call EmitEventByte
	; level (offset 33)
	push hl                         ; #B: save base again
	ld de, wPartyMon1Level - wPartyMon1
	add hl, de
	ld a, [hl]
	call EmitEventByte
	pop hl                          ; #B: restore base
	; hp_lo, hp_hi (offsets 1, 2)
	inc hl
	ld a, [hli]
	call EmitEventByte
	ld a, [hli]
	call EmitEventByte
	; advance to MaxHP (offset 34); currently at offset 3
	push hl                         ; #C: save base+3
	ld de, wPartyMon1MaxHP - wPartyMon1 - 3
	add hl, de
	ld a, [hli]
	call EmitEventByte
	ld a, [hli]
	call EmitEventByte
	pop hl                          ; #C: restore base+3
	; status, type1, type2 (offsets 4, 5, 6)
	inc hl
	ld a, [hli]
	call EmitEventByte
	ld a, [hli]
	call EmitEventByte
	ld a, [hl]
	call EmitEventByte
	pop hl                          ; #A: restore mon base
	; advance to next party_struct
	ld de, wPartyMon2 - wPartyMon1
	add hl, de
	dec c
	jr nz, .party_loop

	; --- Active mon detail (5 bytes: index + 4 moves) ---
	ld a, [wPlayerMonNumber]
	call EmitEventByte
	; Compute &wPartyMon1Moves + active_idx * party_struct_size
	ld hl, wPartyMon1Moves
	ld a, [wPlayerMonNumber]
	and a
	jr z, .moves_ready
	ld de, wPartyMon2 - wPartyMon1
	ld b, a
.move_idx_loop
	add hl, de
	dec b
	jr nz, .move_idx_loop
.moves_ready
	ld a, [hli]
	call EmitEventByte
	ld a, [hli]
	call EmitEventByte
	ld a, [hli]
	call EmitEventByte
	ld a, [hl]
	call EmitEventByte

	; --- Money + badges (4 bytes) ---
	ld a, [wPlayerMoney]
	call EmitEventByte
	ld a, [wPlayerMoney+1]
	call EmitEventByte
	ld a, [wPlayerMoney+2]
	call EmitEventByte
	ld a, [wObtainedBadges]
	call EmitEventByte

	; --- Inventory (1 + 40 = 41 bytes) ---
	ld a, [wNumBagItems]
	call EmitEventByte
	ld hl, wBagItems
	ld c, BAG_ITEM_CAPACITY * 2
.bag_loop
	ld a, [hli]
	call EmitEventByte
	dec c
	jr nz, .bag_loop

	; --- Pokedex owned (19 bytes) ---
	ld hl, wPokedexOwned
	ld c, (NUM_POKEMON + 7) / 8
.dex_owned_loop
	ld a, [hli]
	call EmitEventByte
	dec c
	jr nz, .dex_owned_loop

	; --- Pokedex seen (19 bytes) ---
	ld hl, wPokedexSeen
	ld c, (NUM_POKEMON + 7) / 8
.dex_seen_loop
	ld a, [hli]
	call EmitEventByte
	dec c
	jr nz, .dex_seen_loop

	; --- Event flags (40 bytes) ---
	ld hl, wEventFlags
	ld c, LOW((NUM_EVENTS + 7) / 8)
.events_loop
	ld a, [hli]
	call EmitEventByte
	dec c
	jr nz, .events_loop

	; --- Battle context (9 bytes) ---
	ld a, [wEnemyMonSpecies]
	call EmitEventByte
	ld a, [wEnemyMonLevel]
	call EmitEventByte
	ld a, [wEnemyMonHP]
	call EmitEventByte
	ld a, [wEnemyMonHP+1]
	call EmitEventByte
	ld a, [wEnemyMonMaxHP]
	call EmitEventByte
	ld a, [wEnemyMonMaxHP+1]
	call EmitEventByte
	ld a, [wEnemyMonStatus]
	call EmitEventByte
	ld a, [wEnemyMonType1]
	call EmitEventByte
	ld a, [wEnemyMonType1+1]        ; == wEnemyMonType2
	call EmitEventByte

	; --- Menu cursor (2 bytes) ---
	ld a, [wCurrentMenuItem]
	call EmitEventByte
	ld a, [wMaxMenuItem]
	call EmitEventByte

	pop hl
	pop de
	pop bc
	pop af
	ret

ENDC
