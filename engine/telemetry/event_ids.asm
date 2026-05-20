; Telemetry event IDs.
;
; One byte per event. Mapped 1:1 to harness/events.yaml.
; Reserved values:
;   $00 — NO_EVENT (used as serial idle / out-of-band marker)
;   $FF — EVENT_SNAPSHOT (length-prefixed pull-mode dump)
;
; The order of these defs matches the order in events.yaml. Keep them in sync —
; the Python parser uses the YAML as the authoritative mapping.
;
; This file is included unconditionally; the IF DEF(LLM_TELEMETRY) guard
; ensures the vanilla build is byte-identical to upstream pret.

IF DEF(LLM_TELEMETRY)

; --- display ---------------------------------------------------------------
def EVENT_TEXT_DISPLAY              equ $01
def EVENT_TEXT_BOX_OPEN             equ $02
def EVENT_TEXT_BOX_CLOSE            equ $03
def EVENT_TEXT_PAUSED               equ $04
def EVENT_YES_NO_PROMPT             equ $05

; --- overworld -------------------------------------------------------------
def EVENT_MAP_LOADED                equ $06
def EVENT_ENTER_MAP_ANIM            equ $07
def EVENT_PLAYER_MOVED              equ $08
def EVENT_PLAYER_TURNED             equ $09
def EVENT_PLAYER_BLOCKED            equ $0A
def EVENT_WARP_USED                 equ $0B
def EVENT_DOOR_ENTERED              equ $0C
def EVENT_LEDGE_JUMP                equ $0D
def EVENT_NPC_INTERACTION_START     equ $0E
def EVENT_TRAINER_SIGHTED           equ $0F
def EVENT_ITEM_PICKED_UP            equ $10
def EVENT_HIDDEN_ITEM_FOUND         equ $11
def EVENT_BICYCLE_TOGGLED           equ $12
def EVENT_SURF_STARTED              equ $13
def EVENT_FLY_USED                  equ $14
def EVENT_ESCAPE_ROPE_USED          equ $15
def EVENT_FIELD_MOVE_USED           equ $16
def EVENT_WHITEOUT                  equ $17
def EVENT_SAFARI_STEP               equ $18
def EVENT_REPEL_EXPIRED             equ $19

; --- menu ------------------------------------------------------------------
def EVENT_MENU_OPEN                 equ $1A
def EVENT_MENU_CLOSE                equ $1B
def EVENT_MENU_CURSOR_MOVE          equ $1C
def EVENT_BAG_OPENED                equ $1D
def EVENT_POKEDEX_OPENED            equ $1E
def EVENT_PARTY_MENU_OPENED         equ $1F
def EVENT_PC_ACCESSED               equ $20
def EVENT_BILLS_PC_OPENED           equ $21
def EVENT_POKEMART_OPENED           equ $22
def EVENT_POKEMON_CENTER_USED       equ $23
def EVENT_NAMING_SCREEN_OPENED      equ $24

; --- progress --------------------------------------------------------------
def EVENT_BADGE_OBTAINED            equ $25
def EVENT_PARTY_ADDED               equ $26
def EVENT_PARTY_REMOVED             equ $27
def EVENT_POKEMON_RECEIVED          equ $28
def EVENT_ITEM_OBTAINED             equ $29
def EVENT_ITEM_LOST                 equ $2A
def EVENT_TM_TAUGHT                 equ $2B
def EVENT_MONEY_CHANGED             equ $2C
def EVENT_POKEDEX_OWNED_FLAG_SET    equ $2D
def EVENT_POKEDEX_SEEN_FLAG_SET     equ $2E
def EVENT_EVENT_FLAG_SET            equ $2F
def EVENT_POKEMON_TRADED            equ $30
def EVENT_NICKNAME_SET              equ $31

; --- battle ----------------------------------------------------------------
def EVENT_BATTLE_START              equ $32
def EVENT_BATTLE_END                equ $33
def EVENT_MOVE_USED                 equ $34
def EVENT_MOVE_MISSED               equ $35
def EVENT_DAMAGE_DEALT              equ $36
def EVENT_CRITICAL_HIT              equ $37
def EVENT_TYPE_EFFECTIVENESS        equ $38
def EVENT_STATUS_APPLIED            equ $39
def EVENT_CONFUSION_APPLIED         equ $3A
def EVENT_STAT_CHANGE               equ $3B
def EVENT_POKEMON_FAINTED           equ $3C
def EVENT_POKEMON_SWITCHED          equ $3D
def EVENT_XP_GAINED                 equ $3E
def EVENT_LEVEL_UP                  equ $3F
def EVENT_MOVE_LEARNED              equ $40
def EVENT_MOVE_FORGOTTEN            equ $41
def EVENT_EVOLUTION_STARTED         equ $42
def EVENT_EVOLUTION_COMPLETED       equ $43
def EVENT_EVOLUTION_CANCELLED       equ $44
def EVENT_RUN_ATTEMPTED             equ $45
def EVENT_POKEBALL_THROWN           equ $46
def EVENT_POKEMON_CAUGHT            equ $47
def EVENT_SAFARI_ACTION             equ $48

; --- meta ------------------------------------------------------------------
def EVENT_TITLE_SCREEN_SHOWN        equ $49
def EVENT_NEW_GAME_STARTED          equ $4A
def EVENT_CONTINUE_GAME             equ $4B
def EVENT_SAVE_WRITTEN              equ $4C
def EVENT_OAK_SPEECH_DONE           equ $4D
def EVENT_HALL_OF_FAME_ENTERED      equ $4E
def EVENT_CREDITS_SHOWN             equ $4F

; --- pull-mode -------------------------------------------------------------
def EVENT_SNAPSHOT                  equ $FF

ENDC
