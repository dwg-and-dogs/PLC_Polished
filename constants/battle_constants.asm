; significant level values
MAX_LEVEL EQU 100

; wGivingExperienceToExpShareHolders bits (bits 0-5 are party slots)
EXP_SHARE_PASS_F EQU 6 ; giving the half share to benched mons
EXP_SHARE_KEY_F  EQU 7 ; Exp. Share key item is on

; hard level caps (see docs/level_caps.md)
; Each is the cap while working toward that boss. The previous boss's
; script raises wLevelCap to it with the `levelcap` script macro.
LEVEL_CAP_SILAS   EQU 16 ; new game (ResetWRAM)
LEVEL_CAP_SANDRA  EQU 21 ; after Silas, Anarres Tower 3F
LEVEL_CAP_TYRUS   EQU 24 ; after Sandra, Gauldenrod Tower 4F
LEVEL_CAP_WHITNEY EQU 29 ; after Tyrus, Stadium Grounds
LEVEL_CAP_FALKNER EQU 33 ; after Whitney, Radio Tower 5F
LEVEL_CAP_SYBIL   EQU 36 ; after Falkner, Sprout Tower 3F
LEVEL_CAP_DOCKS   EQU 40 ; after Sybil, Tin Tower Old 3F (Remy and Nemo next)
LEVEL_CAP_CHUCK   EQU 43 ; after Nemo, Landing Docks
LEVEL_CAP_PRYCE   EQU 45 ; after Chuck, Olivine Lighthouse 6F
LEVEL_CAP_PETRA   EQU 48 ; after Pryce, Mahogany Gym
LEVEL_CAP_AMOS    EQU 51 ; after Petra, Grottoed Glacier B2F
LEVEL_CAP_ANDREA  EQU 53 ; after Amos, Rebels' Redoubt B2F
LEVEL_CAP_FINAL   EQU 60 ; after Andrea, Clast's Cradle; until the credits
; the credits raise it to MAX_LEVEL

MIN_LEVEL EQU 2
EGG_LEVEL EQU 1

; maximum moves known per mon
NUM_MOVES EQU 4

; significant stat values
BASE_STAT_LEVEL EQU 7
MAX_STAT_LEVEL EQU 13

; turns that sleep lasts
REST_SLEEP_TURNS EQU 2
TREEMON_SLEEP_TURNS EQU 3

; default move priority
BASE_PRIORITY EQU 1

; type effectiveness factors, baseline is $10 for better doubling/halving
SUPER_EFFECTIVE    EQU $20
EFFECTIVE          EQU $10
NOT_VERY_EFFECTIVE EQU $08
NO_EFFECT          EQU $00

; enemy AI behavior
BASE_AI_SWITCH_SCORE EQU 10

; wPlayerStatLevels and wEnemyStatLevels indexes (see wram.asm)
; GetStatName arguments (see data/battle/stat_names.asm)
	const_def
	const ATTACK
	const DEFENSE
	const SPEED
	const SP_ATTACK
	const SP_DEFENSE
	const ACCURACY
	const EVASION
	const MULTIPLE_STATS ; used for BattleCommand_Curse
NUM_LEVEL_STATS EQU const_value

; move struct members (see data/moves/moves.asm)
rsreset
MOVE_ANIM     rb ; 0
MOVE_EFFECT   rb ; 1
MOVE_POWER    rb ; 2
MOVE_TYPE     rb ; 3
MOVE_ACC      rb ; 4
MOVE_PP       rb ; 5
MOVE_CHANCE   rb ; 6
MOVE_CATEGORY rb ; 7
MOVE_LENGTH EQU _RS

; stat constants
; indexes for:
; - wPlayerStats and wEnemyStats (see wram.asm)
; - party_struct and battle_struct members (see macros/wram.asm)
	const_def 1
	const STAT_HP
	const STAT_ATK
	const STAT_DEF
	const STAT_SPD
	const STAT_SATK
	const STAT_SDEF
NUM_STATS EQU const_value - 1
NUM_BATTLE_STATS EQU NUM_STATS - 1 ; don't count HP

; stat formula constants
STAT_MIN_NORMAL EQU 5
STAT_MIN_HP EQU 10

; FarChangeStat arguments (see engine/battle/stats.asm)
	const_def
	const STAT_TARGET_F
	const STAT_LOWER_F
	const STAT_MISS_F
	const STAT_SECONDARY_F
	const STAT_SILENT_F
	const STAT_SKIPTEXT_F

STAT_TARGET    EQU 1 << STAT_TARGET_F
STAT_LOWER     EQU 1 << STAT_LOWER_F
STAT_MISS      EQU 1 << STAT_MISS_F
STAT_SECONDARY EQU 1 << STAT_SECONDARY_F
STAT_SILENT    EQU 1 << STAT_SILENT_F
STAT_SKIPTEXT  EQU 1 << STAT_SKIPTEXT_F

; battle classes (wBattleMode values)
	const_def 1
	const WILD_BATTLE
	const TRAINER_BATTLE

; battle types (wBattleType values)
	const_def
	const BATTLETYPE_NORMAL
	const BATTLETYPE_CANLOSE
	const BATTLETYPE_TUTORIAL
	const BATTLETYPE_FISH
	const BATTLETYPE_TREE
	const BATTLETYPE_ROAMING
	const BATTLETYPE_CONTEST
	const BATTLETYPE_SAFARI
	const BATTLETYPE_GHOST
	const BATTLETYPE_GROTTO
	const BATTLETYPE_INVERSE
	const BATTLETYPE_TRAP
	const BATTLETYPE_FORCEITEM
	const BATTLETYPE_RED_GYARADOS
	const BATTLETYPE_LEGENDARY
	const BATTLETYPE_BASILISK ; loadbasilisk: nicknamed wild mon, balls always fail, can't flee

; BattleVarPairs indexes (see home/battle_vars.asm)
	const_def
	const BATTLE_VARS_SUBSTATUS1
	const BATTLE_VARS_SUBSTATUS2
	const BATTLE_VARS_SUBSTATUS3
	const BATTLE_VARS_SUBSTATUS4
	const BATTLE_VARS_SUBSTATUS1_OPP
	const BATTLE_VARS_SUBSTATUS2_OPP
	const BATTLE_VARS_SUBSTATUS3_OPP
	const BATTLE_VARS_SUBSTATUS4_OPP
	const BATTLE_VARS_ABILITY
	const BATTLE_VARS_ABILITY_OPP
	const BATTLE_VARS_STATUS
	const BATTLE_VARS_STATUS_OPP
	const BATTLE_VARS_MOVE_ANIM
	const BATTLE_VARS_MOVE_EFFECT
	const BATTLE_VARS_MOVE_POWER
	const BATTLE_VARS_MOVE_ACCURACY
	const BATTLE_VARS_MOVE_TYPE
	const BATTLE_VARS_MOVE_CATEGORY
	const BATTLE_VARS_MOVE
	const BATTLE_VARS_MOVE_OPP
	const BATTLE_VARS_LAST_COUNTER_MOVE
	const BATTLE_VARS_LAST_COUNTER_MOVE_OPP
	const BATTLE_VARS_LAST_MOVE
	const BATTLE_VARS_LAST_MOVE_OPP
NUM_BATTLE_VARS EQU const_value

; BattleVarLocations indexes (see home/battle_vars.asm)
	const_def
	const PLAYER_SUBSTATUS_1
	const ENEMY_SUBSTATUS_1
	const PLAYER_SUBSTATUS_2
	const ENEMY_SUBSTATUS_2
	const PLAYER_SUBSTATUS_3
	const ENEMY_SUBSTATUS_3
	const PLAYER_SUBSTATUS_4
	const ENEMY_SUBSTATUS_4
	const PLAYER_ABILITY
	const ENEMY_ABILITY
	const PLAYER_STATUS
	const ENEMY_STATUS
	const PLAYER_MOVE_ANIMATION
	const ENEMY_MOVE_ANIMATION
	const PLAYER_MOVE_EFFECT
	const ENEMY_MOVE_EFFECT
	const PLAYER_MOVE_POWER
	const ENEMY_MOVE_POWER
	const PLAYER_MOVE_ACCURACY
	const ENEMY_MOVE_ACCURACY
	const PLAYER_MOVE_TYPE
	const ENEMY_MOVE_TYPE
	const PLAYER_MOVE_CATEGORY
	const ENEMY_MOVE_CATEGORY
	const PLAYER_CUR_MOVE
	const ENEMY_CUR_MOVE
	const PLAYER_COUNTER_MOVE
	const ENEMY_COUNTER_MOVE
	const PLAYER_LAST_MOVE
	const ENEMY_LAST_MOVE
assert const_value % 2 == 0
NUM_BATTLE_VAR_LOCATION_PAIRS EQU const_value / 2

; status condition bit flags
SLP EQU %111 ; 0-7 turns
	const_def 3
	const PSN
	const BRN
	const FRZ
	const PAR
	const TOX

ALL_STATUS EQU (1 << PSN) | (1 << BRN) | (1 << FRZ) | (1 << PAR) | (1 << TOX) | SLP

; wPlayerSubStatus1 or wEnemySubStatus1 bit flags
	const_def
	const SUBSTATUS_UNBURDEN
	const SUBSTATUS_CURSE
	const SUBSTATUS_PROTECT
	const SUBSTATUS_IDENTIFIED
	const SUBSTATUS_PERISH
	const SUBSTATUS_ENDURE
	const SUBSTATUS_FLASH_FIRE
	const SUBSTATUS_IN_LOVE

; wPlayerSubStatus2 or wEnemySubStatus2 bit flags
	const_def
	const_skip
	const SUBSTATUS_MINIMIZED
	const SUBSTATUS_FAINTED
	const SUBSTATUS_IN_ABILITY
	const SUBSTATUS_TRANSFORMED
	const SUBSTATUS_LOCK_ON
	const SUBSTATUS_DESTINY_BOND
	const SUBSTATUS_CANT_RUN

; wPlayerSubStatus3 or wEnemySubStatus3 bit flags
	const_def
	const SUBSTATUS_ROLLOUT
	const SUBSTATUS_RAMPAGE
	const SUBSTATUS_IN_LOOP
	const SUBSTATUS_RECHARGE
	const SUBSTATUS_CHARGED
	const SUBSTATUS_UNDERGROUND
	const SUBSTATUS_FLYING
	const SUBSTATUS_CONFUSED

; wPlayerSubStatus4 or wEnemySubStatus4 bit flags
	const_def
	const SUBSTATUS_CURLED
	const_skip
	const SUBSTATUS_FOCUS_ENERGY
	const SUBSTATUS_ROOST
	const SUBSTATUS_SUBSTITUTE
	const SUBSTATUS_FLINCHED
	const SUBSTATUS_RAGE
	const SUBSTATUS_LEECH_SEED

SEMI_INVULNERABLE_MASK EQU 1 << SUBSTATUS_FLYING | 1 << SUBSTATUS_UNDERGROUND

; wPlayerHazards or wEnemyHazards bit masks (stackable)
HAZARDS_STEALTH_ROCK EQU %00000001
HAZARDS_SPIKES       EQU %00110000
HAZARDS_TOXIC_SPIKES EQU %11000000

; wPlayerScreens or wEnemyScreens bit masks (stackable)
SCREENS_REFLECT      EQU %00001111
SCREENS_LIGHT_SCREEN EQU %11110000

; wPlayerGuards or wEnemyGuards bit masks (stackable)
GUARD_SAFEGUARD EQU %00001111
GUARD_MIST      EQU %11110000

; values in wBattleWeather
	const_def
	const WEATHER_NONE
	const WEATHER_RAIN
	const WEATHER_SUN
	const WEATHER_SANDSTORM
	const WEATHER_HAIL

; wAttackMissed (higher gives priority)
	const_def 1
	const ATKFAIL_MISSED  ; "<USER>'s attack missed!"
	const ATKFAIL_PROTECT ; "<TARGET> is protecting itself!"
	const ATKFAIL_ABILITY ; ability immunity, might have side effects
	const ATKFAIL_GENERIC ; "But it failed!"
	const ATKFAIL_IMMUNE  ; "It doesn't affect <TARGET>!"
	const ATKFAIL_ACCMISS ; missed from accuracy
	const ATKFAIL_CUSTOM  ; custom message

; wPlayerIllusion / wEnemyIllusion
; bits 0-2: party index of the disguise + 1 (0 = not disguised)
; bit 7 (player side only): the AI has seen through the disguise
ILLUSION_SLOT_MASK EQU %00000111
ILLUSION_AI_SEEN_F EQU 7

; wDeferredSwitch
	const_def
	const SWITCH_DEFERRED
	const SWITCH_EXPLICIT
	const SWITCH_TARGET
	const SWITCH_FORCED
	const SWITCH_PURSUIT
	const SWITCH_ITEM
	const SWITCH_OPPITEM
	const SWITCH_BATON_PASS

; wBattleAction
	const_def
	const BATTLEACTION_MOVE1
	const BATTLEACTION_MOVE2
	const BATTLEACTION_MOVE3
	const BATTLEACTION_MOVE4
	const BATTLEACTION_SWITCH1
	const BATTLEACTION_SWITCH2
	const BATTLEACTION_SWITCH3
	const BATTLEACTION_SWITCH4
	const BATTLEACTION_SWITCH5
	const BATTLEACTION_SWITCH6
	const_skip
	const_skip
	const_skip
	const BATTLEACTION_STRUGGLE
	const BATTLEACTION_FORFEIT

; wBattlePlayerAction
	const_def
	const BATTLEPLAYERACTION_USEMOVE
	const BATTLEPLAYERACTION_USEITEM
	const BATTLEPLAYERACTION_SWITCH

; wBattleMenuFlags
	const_def
	const QUICK_B_F
	const QUICK_START_F
	const QUICK_SELECT_F
	const QUICK_PACK_F

QUICK_B      EQU 1 << QUICK_B_F
QUICK_START  EQU 1 << QUICK_START_F
QUICK_SELECT EQU 1 << QUICK_SELECT_F
QUICK_PACK   EQU 1 << QUICK_PACK_F

; wBattleResult
	const_def
	const WIN
	const LOSE
	const DRAW

; link_battle_record struct
LINK_BATTLE_RECORD_LENGTH EQU 2 + (NAME_LENGTH - 1) + 2 * 3
NUM_LINK_BATTLE_RECORDS EQU 5

; used in data/trainers/dvs.asm
PERFECT_DVS EQUS "$dd, $dd, $dd" ; prevents poly-coloring 

; $00 is used instead of $ff for DVs because $ff is the end-of-trainer marker
; ReadTrainerParty converts $00 to $ff when reading DVs
; DV order: hp:atk, def:spd, sat:sdf
FAKE_PERFECT_DVS EQUS "$dd, $dd, $dd" ; prevents poly color 
DVS_TRICK_ROOM   EQUS "$dd, $f0, $dd"

; Hidden Power DVs ($00 is converted to $ff in regular trainer sets and in reading the DVs for varying the color)
; Chosen for stat importance: Speed > * > Atk
if DEF(FAITHFUL)
DVS_HP_FIGHTING EQUS "$00, $ee, $ee"
DVS_HP_FLYING   EQUS "$ee, $ef, $ee"
DVS_HP_POISON   EQUS "$00, $ef, $ee"
DVS_HP_GROUND   EQUS "$00, $00, $ee"
DVS_HP_ROCK     EQUS "$00, $ee, $fe"
DVS_HP_BUG      EQUS "$fe, $ef, $fe"
DVS_HP_GHOST    EQUS "$fe, $00, $fe"
DVS_HP_STEEL    EQUS "$00, $00, $fe"
DVS_HP_FIRE     EQUS "$fe, $fe, $ef"
DVS_HP_WATER    EQUS "$fe, $ef, $ef"
DVS_HP_GRASS    EQUS "$fe, $00, $ef"
DVS_HP_ELECTRIC EQUS "$00, $00, $ef"
DVS_HP_PSYCHIC  EQUS "$fe, $fe, $00"
DVS_HP_ICE      EQUS "$fe, $ef, $00"
DVS_HP_DRAGON   EQUS "$fe, $00, $00"
DVS_HP_DARK     EQUS "$00, $00, $00"
else
DVS_HP_FIGHTING EQUS "$00, $ee, $ee"
DVS_HP_FLYING   EQUS "$00, $fe, $ee"
DVS_HP_POISON   EQUS "$00, $ef, $ee"
DVS_HP_GROUND   EQUS "$00, $00, $ee"
DVS_HP_ROCK     EQUS "$00, $ee, $fe"
DVS_HP_BUG      EQUS "$00, $fe, $fe"
DVS_HP_GHOST    EQUS "$00, $ef, $fe"
DVS_HP_STEEL    EQUS "$00, $00, $fe"
DVS_HP_FIRE     EQUS "$00, $ee, $ef"
DVS_HP_WATER    EQUS "$00, $fe, $ef"
DVS_HP_GRASS    EQUS "$00, $ef, $ef"
DVS_HP_ELECTRIC EQUS "$00, $00, $ef"
DVS_HP_PSYCHIC  EQUS "$00, $ee, $00"
DVS_HP_ICE      EQUS "$00, $fe, $00"
DVS_HP_DRAGON   EQUS "$00, $ef, $00"
DVS_HP_DARK     EQUS "$fe, $00, $00"
endc
