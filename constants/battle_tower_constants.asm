BATTLETOWER_PARTY_LENGTH EQU 3
BATTLETOWER_STREAK_LENGTH EQU 7

BATTLETOWER_PARTYDATA_SIZE EQU BATTLETOWER_PARTY_LENGTH * 2 ; set + index
BATTLETOWER_SAVEDPARTIES EQU 3 ; to limit repeats

BATTLETOWER_FORCED_LEVEL EQU 50

BATTLETOWER_NUM_TRAINERS EQU 128

; facility brain IDs after regular trainers
	const_def BATTLETOWER_NUM_TRAINERS
	const BATTLETOWER_TOWERTYCOON
	const BATTLETOWER_FACTORYHEAD

BATTLETOWER_NUM_TIERS EQU 4

; sBattleTowerChallengeState values
	const_def
	const BATTLETOWER_NO_CHALLENGE
	const BATTLETOWER_SAVED_AND_LEFT
	const BATTLETOWER_CHALLENGE_IN_PROGRESS
	const BATTLETOWER_LOST_CHALLENGE
	const BATTLETOWER_WON_CHALLENGE

; Special_BattleTower_Battle return values
	const_def
	const BTCHALLENGE_NEXT
	const BTCHALLENGE_FACILITYBRAIN
	const BTCHALLENGE_WON
	const BTCHALLENGE_LOST

; DV set indexes (see data/battle_tower/dvs.asm)
	const_def
	const BTDVS_PERFECT
	const BTDVS_TRICK_ROOM
	const BTDVS_HP_FIGHTING
	const BTDVS_HP_FLYING
	const BTDVS_HP_POISON
	const BTDVS_HP_GROUND
	const BTDVS_HP_ROCK
	const BTDVS_HP_BUG
	const BTDVS_HP_GHOST
	const BTDVS_HP_STEEL
	const BTDVS_HP_FIRE
	const BTDVS_HP_WATER
	const BTDVS_HP_GRASS
	const BTDVS_HP_ELECTRIC
	const BTDVS_HP_PSYCHIC
	const BTDVS_HP_ICE
	const BTDVS_HP_DRAGON
	const BTDVS_HP_DARK
NUM_BTDVS EQU const_value

BATTLETOWER_CHALLENGEMASK EQU %00000111
BATTLETOWER_NORMALMODE    EQU %00000000
BATTLETOWER_RENTALMODE    EQU %00001000
BATTLETOWER_MODEMASK      EQU %00001000

BATTLETOWER_TRAINERMASK   EQU %00000111
BATTLETOWER_SWAPMASK      EQU %00111000

; DraftKingdras (engine/events/draft_kingdras.asm)
DRAFT_BATTLE     EQU 2 ; wInBattleTowerBattle value for a spectator battle
DRAFT_TEAM_SIZE  EQU 3
DRAFT_LEVEL      EQU 50
DRAFT_TURN_LIMIT EQU 30
DRAFT_TEXT_WAIT  EQU 30 ; frames each battle message stays up
DK_REC_SIZE      EQU 11 ; species, form, item, 4 moves, 3 DVs, personality
DK_POOL_SIZE     EQU 7  ; species, form, gender kind, 4 moves

; gender kinds in data/events/draft_kingdras_data.asm
	const_def
	const DK_RANDOM_GENDER
	const DK_MALE
	const DK_FEMALE
	const DK_GENDERLESS

; scoring stats per mon (sDK_Stats)
	const_def
	const DK_STAT_DAMAGE    ; HP bar pixels (48 = 100%) of damage dealt, 2 bytes
	const_skip
	const DK_STAT_KOS
	const DK_STAT_OHKOS     ; KOs on a target that had full HP
	const DK_STAT_CRITS
	const DK_STAT_STATUS
	const DK_STAT_VOLATILE
	const DK_STAT_CONFUSION_KO
DK_STAT_SIZE EQU const_value

; target state snapshot: HP (2), max HP (2), status, substatus 1-4, wrap, disable, encore
DK_SNAP_SIZE EQU 12

; score categories, revealed in this order
	const_def
	const DK_CAT_DAMAGE   ; +1 per 25% of a target's max HP dealt
	const DK_CAT_STATUS   ; +1 per status or volatile status inflicted
	const DK_CAT_BIG_HITS ; +1 per critical hit and per KO from full HP
	const DK_CAT_WIN      ; +1 for being on the winning team
	const DK_CAT_WIPEOUTS ; -1 for fainting, -6 more for a confusion self-KO
	const DK_CAT_KOS      ; +6 per KO
DK_NUM_CATEGORIES EQU const_value

DK_KO_POINTS EQU 6
DK_CONFUSION_KO_POINTS EQU 6
DK_DAMAGE_PIXELS_PER_POINT EQU 12 ; 48 / 4

; DraftKingdras betting
DK_MIN_BET          EQU 50
DK_BET_STEP         EQU 50  ; Left/Right
DK_MAX_COINS        EQU 50000 ; the Coin Case limit (GiveCoins)
DK_BET_BIG_STEP     EQU 500 ; Up/Down (SELECT: all in, up to all your coins)
