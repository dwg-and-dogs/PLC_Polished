; DraftKingdras: Goldenrod Game Corner fantasy draft.
; Two 3-mon teams fight while the player watches. Team 1 uses the player's
; party slots and Team 2 the enemy trainer's, and the enemy AI plays both
; sides (see DK_ChoosePlayerAction). wInBattleTowerBattle = DRAFT_BATTLE
; reuses the Battle Tower rules: no EXP, items, money, whiteout or obedience.

Special_DraftKingdrasBattle:
; Test entry: two random teams, one battle.
	call DK_GenerateTeams
	; fallthrough

DK_RunBattle:
; Runs one spectator battle with the teams in sDK_Teams. hScriptVar = 0 if
; Team 1 won, 1 if Team 2 won, 2 on a draw. The player's party and options
; are restored afterwards, and sDK_Points holds the scores.
	; Back up the party and battle options. Nothing here is saved to the
	; file, so turning the game off mid-battle loses nothing.
	ld a, BANK(sDK_PartyBackup)
	call GetSRAMBank
	ld hl, wPartyCount
	ld de, sDK_PartyBackup
	ld bc, wPartyMonNicknamesEnd - wPartyCount
	rst CopyBytes
	ld a, [wOptions1]
	ld [sDK_Options1], a
	ld a, [wOptions2]
	ld [sDK_Options2], a
	ld a, [wOptions3]
	ld [sDK_Options3], a
	call CloseSRAM

	; Set mode (no "will you switch?" prompts), instant text, and fast
	; battle effects, whatever the player's own options are
	ld hl, wOptions2
	res BATTLE_SWITCH, [hl]
	res BATTLE_PREDICT, [hl]
	ld hl, wOptions1
	ld a, [hl]
	and ~TEXT_DELAY_MASK
	or INST_TEXT | (1 << BATTLE_EFFECTS)
	ld [hl], a
	ld hl, wOptions3
	set FAST_BATTLE_F, [hl]

	; Team 1 is built in the OT party, then moved to the player's party
	xor a
	call DK_LoadTeamToOT
	ld hl, wOTPartyCount
	ld de, wPartyCount
	ld bc, wPartyMonNicknamesEnd - wPartyCount
	rst CopyBytes

	ld a, 1
	call DK_LoadTeamToOT

	; Level, Exp, stats and full HP for both teams
	ld a, DRAFT_LEVEL
	farcall BT_SetLevel

	; Team 2's trainer
	ld a, BANK(sDK_TrainerClasses)
	call GetSRAMBank
	ld a, [sDK_TrainerClasses + 1]
	ld [wOtherTrainerClass], a
	ld hl, sDK_TrainerNames + NAME_LENGTH
	ld de, wOTPlayerName
	ld bc, NAME_LENGTH
	rst CopyBytes
	call CloseSRAM
	ld a, 1
	ld [wOtherTrainerID], a

	xor a
	ld [wBattleType], a ; BATTLETYPE_NORMAL
	ld [wLinkMode], a
	ld [wDraftSkip], a
	ldh [hJoypadSum], a
	ld a, (1 << 7) | 1
	ld [wBattleScriptFlags], a
	ld a, DRAFT_BATTLE
	ld [wInBattleTowerBattle], a

	; clear the scoring stats
	ld a, BANK(sDK_Stats)
	call GetSRAMBank
	ld hl, sDK_Stats
	ld bc, sDK_StatsEnd - sDK_Stats
	xor a
	rst ByteFill
	call CloseSRAM

	predef StartBattle

	xor a
	ld [wInBattleTowerBattle], a
	ld [wDraftSkip], a
	ld a, [wBattleResult]
	and $3f
	ldh [hScriptVar], a
	call DK_ScoreBattle

	; Restore the player's party and options
	ld a, BANK(sDK_PartyBackup)
	call GetSRAMBank
	ld hl, sDK_PartyBackup
	ld de, wPartyCount
	ld bc, wPartyMonNicknamesEnd - wPartyCount
	rst CopyBytes
	ld a, [sDK_Options1]
	ld [wOptions1], a
	ld a, [sDK_Options2]
	ld [wOptions2], a
	ld a, [sDK_Options3]
	ld [wOptions3], a
	jmp CloseSRAM

DK_LoadTeamToOT:
; Clears the OT party and fills it with team a (0 or 1) from sDK_Teams.
	push af
	ld hl, wOTPartyCount
	ld bc, wOTPartyDataEnd - wOTPartyCount
	xor a
	rst ByteFill
	ld a, -1
	ld [wOTPartySpecies], a

	ld a, BANK(sDK_Teams)
	call GetSRAMBank
	pop af
	push af
	ld hl, sDK_Nicknames
	ld bc, MON_NAME_LENGTH * DRAFT_TEAM_SIZE
	rst AddNTimes
	ld d, h
	ld e, l
	pop af
	ld hl, sDK_Teams
	ld bc, DK_REC_SIZE * DRAFT_TEAM_SIZE
	rst AddNTimes
	ld b, DRAFT_TEAM_SIZE
.loop
	push bc
	call DK_AppendOTMon
	pop bc
	dec b
	jr nz, .loop
	jmp CloseSRAM

DK_AppendOTMon:
; Appends the DK_REC_SIZE record at hl, with the nickname at de, to the OT
; party. hl and de end past them.
; Record: species, form, item, 4 moves, 3 DV bytes, personality.
	push de
	push hl
	ld hl, wOTPartySpecies
	ld a, [wOTPartyCount]
	ld c, a
	ld b, 0
	add hl, bc
	pop de
	ld a, [de]
	ld [hli], a
	ld [hl], -1

	; de = mon struct, hl = record
	ld hl, wOTPartyMon1
	ld a, [wOTPartyCount]
	call GetPartyLocation
	push de
	ld d, h
	ld e, l
	pop hl

	ld bc, 1
	ld a, MON_SPECIES
	call .Copy
	ld bc, 1
	ld a, MON_FORM
	call .Copy
	ld bc, 1
	ld a, MON_ITEM
	call .Copy
	ld bc, NUM_MOVES
	ld a, MON_MOVES
	call .Copy

	push hl
	ld hl, MON_MOVES
	add hl, de
	push de
	push hl
	ld hl, MON_PP
	add hl, de
	ld d, h
	ld e, l
	pop hl
	predef FillPP
	pop de
	pop hl

	ld bc, 3
	ld a, MON_DVS
	call .Copy
	ld bc, 1
	ld a, MON_PERSONALITY
	call .Copy

	push hl
	ld hl, MON_HAPPINESS
	add hl, de
	ld [hl], 255

	; Nickname
	ld hl, wOTPartyMonNicknames
	ld a, [wOTPartyCount]
	call SkipNames
	ld d, h
	ld e, l
	pop bc ; end of record
	pop hl ; nickname
	push bc
	ld bc, MON_NAME_LENGTH
	rst CopyBytes
	ld d, h
	ld e, l

	ld hl, wOTPartyCount
	inc [hl]
	pop hl
	ret

.Copy:
; Copies bc bytes from hl to de+a. Preserves de, advances hl.
	push de
	add e
	ld e, a
	adc d
	sub e
	ld d, a
	rst CopyBytes
	pop de
	ret

; Battle hooks (called from engine/battle/core.asm when in a draft battle)

DK_PrepareAIView:
; The AI on both sides sees every move of the mon it faces.
	ld hl, wBattleMonMoves
	ld de, wPlayerUsedMoves
	ld bc, NUM_MOVES
	rst CopyBytes
	ret

DK_ChoosePlayerAction:
; Runs the enemy AI for Team 1 by mirroring the battle state.
; Sets wBattlePlayerAction (0 = move, 1 = switch), wPlayerSwitchTarget,
; wCurMoveNum and wCurPlayerMove.
	xor a
	ld [wBattlePlayerAction], a
	ld [wPlayerSwitchTarget], a
	ld hl, DK_ChoosePlayerAction_RunAI
	call DK_KeepAIScratch
	call SetPlayerTurn

	ld a, [wPlayerSwitchTarget]
	and a
	jr z, .use_move
	ld a, 1
	ld [wBattlePlayerAction], a
	ret

.use_move
	farcall CheckUsableMoves
	jr z, .has_moves
	ld a, STRUGGLE
	ld [wCurPlayerMove], a
	ret

.has_moves
	ld a, [wCurMoveNum]
	cp NUM_MOVES
	jr nc, .find_usable
	farcall CheckUsableMove
	jr z, .got_move
.find_usable
	ld c, 0
.find_loop
	ld a, c
	ld [wCurMoveNum], a
	push bc
	farcall CheckUsableMove
	pop bc
	jr z, .got_move
	inc c
	ld a, c
	cp NUM_MOVES
	jr c, .find_loop
	xor a
	ld [wCurMoveNum], a
.got_move
	ld a, [wCurMoveNum]
	ld c, a
	ld b, 0
	ld hl, wBattleMonMoves
	add hl, bc
	ld a, [hl]
	ld [wCurPlayerMove], a
	ret

DK_ChoosePlayerAction_RunAI:
	call DK_SwapSides
	call DK_PrepareAIView
	farcall AIChooseMove
	farcall AI_MaybeSwitch
	jmp DK_SwapSides

DK_GetPlayerSwitchTarget:
; Team 1 picks its next mon (faint, U-turn, Baton Pass...) with the
; enemy AI's switch scoring, on the mirrored battle state.
	ld hl, .run_ai
	jr DK_KeepAIScratch

.run_ai
	call DK_SwapSides
	farcall GetSwitchScores
	call DK_SwapSides
	ld a, [wEnemySwitchMonParam]
	inc a ; switch targets are 1-indexed
	ld [wPlayerSwitchTarget], a
	ret

DK_KeepAIScratch:
; Calls hl, keeping the enemy AI's own switch state, which it still
; needs at the end of the turn.
	ld a, [wEnemyAISwitchScore]
	ld b, a
	ld a, [wEnemySwitchMonParam]
	ld c, a
	ld a, [wEnemySwitchMonIndex]
	push bc
	push af
	call _hl_
	pop af
	ld [wEnemySwitchMonIndex], a
	pop bc
	ld a, b
	ld [wEnemyAISwitchScore], a
	ld a, c
	ld [wEnemySwitchMonParam], a
	ret

DK_SwapSides:
; Swaps every player/enemy battle variable pair in DK_SwapTable.
	ld hl, DK_SwapTable
.loop
	ld a, [hli]
	ld e, a
	ld a, [hli]
	ld d, a
	or e
	ret z
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	ld a, [hli]
	push hl
	ld h, b
	ld l, c
.swap
	push af
	ld a, [de]
	ld b, [hl]
	ld [hli], a
	ld a, b
	ld [de], a
	inc de
	pop af
	dec a
	jr nz, .swap
	pop hl
	jr .loop

dk_swap: MACRO
	dw \1, \2
	db \3
ENDM

DK_SwapTable:
	dk_swap wEnemyMoveStruct, wPlayerMoveStruct, wPlayerMoveStruct - wEnemyMoveStruct
	dk_swap wEnemyMonNickname, wBattleMonNickname, MON_NAME_LENGTH
	dk_swap wBattleMon, wEnemyMon, wBattleMonStructEnd - wBattleMon
	dk_swap wPlayerSubStatus1, wEnemySubStatus1, wEnemySubStatus1 - wPlayerSubStatus1
	dk_swap wPlayerAbility, wEnemyAbility, wEnemyAbility - wPlayerAbility
	dk_swap wPlayerIllusion, wEnemyIllusion, 1
	dk_swap wPlayerSelectedMove, wEnemySelectedMove, 1
	dk_swap wPlayerMetronomeCount, wEnemyMetronomeCount, 1
	dk_swap wPlayerSwitchTarget, wEnemySwitchTarget, 1
	dk_swap wPlayerStatLevels, wEnemyStatLevels, wEnemyStatLevels - wPlayerStatLevels
	dk_swap wPlayerTurnsTaken, wEnemyTurnsTaken, 1
	dk_swap wPlayerSubstituteHP, wEnemySubstituteHP, 2
	dk_swap wCurPlayerMove, wCurEnemyMove, 1
	dk_swap wCurMoveNum, wCurEnemyMoveNum, 1
	dk_swap wLastPlayerCounterMove, wLastEnemyCounterMove, 1
	dk_swap wPlayerHazards, wEnemyHazards, 1
	dk_swap wPlayerScreens, wEnemyScreens, wPlayerGuards + 1 - wPlayerScreens
	dk_swap wLastPlayerMove, wLastEnemyMove, 1
	dk_swap wPlayerFutureSightCount, wEnemyFutureSightCount, 1
	dk_swap wPlayerFutureSightDamage, wEnemyFutureSightDamage, 2
	dk_swap wPlayerTrappingMove, wEnemyTrappingMove, 1
	dk_swap wPlayerWrapCount, wEnemyWrapCount, 1
	dk_swap wPlayerCharging, wEnemyCharging, 1
	dk_swap wTempBattleMonSpecies, wTempEnemyMonSpecies, 1
	dk_swap wCurBattleMon, wCurOTMon, 1
	dk_swap wPartyCount, wOTPartyCount, wPartyMons - wPartyCount
	dk_swap wPartyMon1, wOTPartyMon1, PARTYMON_STRUCT_LENGTH * 3
	dk_swap wPartyMon4, wOTPartyMon4, PARTYMON_STRUCT_LENGTH * 3
	dw 0

	assert wPartyMons - wPartyCount == wOTPartyMons - wOTPartyCount
	assert wEnemyMonStructEnd - wEnemyMon == wBattleMonStructEnd - wBattleMon
	assert wEnemyScreens - wPlayerScreens == wEnemyGuards - wPlayerGuards

DK_CheckTurnLimit:
; After DRAFT_TURN_LIMIT turns, the team with more HP left (in HP bar
; pixels) wins. Returns carry if the battle ended.
	ld a, [wTotalBattleTurns]
	cp DRAFT_TURN_LIMIT
	ccf
	ret nc

	ld hl, wPartyMon1
	ld a, [wPartyCount]
	call DK_SumHPPixels
	push bc
	ld hl, wOTPartyMon1
	ld a, [wOTPartyCount]
	call DK_SumHPPixels
	pop de
	; de = Team 1, bc = Team 2
	ld a, d
	cp b
	jr nz, .compare
	ld a, e
	cp c
.compare
	ld a, DRAW
	jr z, .got_result
	ld a, WIN
	jr nc, .got_result
	ld a, LOSE
.got_result
	ld [wBattleResult], a
	ld a, 1
	ld [wBattleEnded], a
	ld hl, DK_TimeUpText
	call BattleTextbox
	scf
	ret

DK_SumHPPixels:
; bc = sum of HP bar pixels (0-48 each) for a mons at hl.
	ld bc, 0
	and a
	ret z
.loop
	push af
	push hl
	push bc
	ld de, MON_HP
	add hl, de
	ld a, [hli]
	ld b, a
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld d, a
	ld e, [hl]
	predef ComputeHPBarPixels
	pop bc
	ld a, e
	add c
	ld c, a
	adc b
	sub c
	ld b, a
	pop hl
	ld de, PARTYMON_STRUCT_LENGTH
	add hl, de
	pop af
	dec a
	jr nz, .loop
	ret

DK_TimeUpText:
	text "Time's up!"
	line "Judging by HP…"
	prompt

; Moves and items that stall or flood the screen with text are never given
; to draft teams (decided with the user, Dec 2026).

DK_IsBannedMove:
; Returns carry if move a is banned. Preserves a.
	push hl
	push bc
	ld hl, DK_BannedMoves
	ld b, DK_BannedMoves.End - DK_BannedMoves
	jr DK_IsInList

DK_IsBannedItem:
; Returns carry if item a is banned. Preserves a.
	push hl
	push bc
	ld hl, DK_BannedItems
	ld b, DK_BannedItems.End - DK_BannedItems
	; fallthrough
DK_IsInList:
; (move and item IDs use the whole byte, so the lists have no terminator)
	cp [hl]
	jr z, .found
	inc hl
	dec b
	jr nz, DK_IsInList
	and a
	pop bc
	pop hl
	ret

.found
	scf
	pop bc
	pop hl
	ret

DK_BannedMoves:
	; evasion and accuracy
	db DOUBLE_TEAM, MINIMIZE, SMOKESCREEN, FLASH, MUD_SLAP, OCTAZOOKA
	; healing
	db RECOVER, ROOST, REST, FRESH_SNACK, HEALINGLIGHT
	; weather
	db SANDSTORM, HAIL, RAIN_DANCE, SUNNY_DAY
	; other stalling and text-heavy moves
	db SUBSTITUTE, ATTRACT
.End

DK_BannedItems:
	db LEFTOVERS, BRIGHTPOWDER
.End

; Scoring

DK_InDraft:
; Returns z in a draft battle.
	ld a, [wInBattleTowerBattle]
	cp DRAFT_BATTLE
	ret

DK_UserIndex:
; a = 0-5 for the mon whose turn it is (hBattleTurn)
	ldh a, [hBattleTurn]
	and a
	jr nz, DK_EnemyIndex
DK_PlayerIndex:
	ld a, [wCurBattleMon]
	ret

DK_TargetIndex:
	ldh a, [hBattleTurn]
	and a
	jr z, DK_EnemyIndex
	jr DK_PlayerIndex

DK_EnemyIndex:
	ld a, [wCurOTMon]
	add DRAFT_TEAM_SIZE
	ret

DK_StatsFor:
; hl = sDK_Stats entry for mon a. SRAM must be open.
	ld hl, sDK_Stats
	ld bc, DK_STAT_SIZE
	rst AddNTimes
	ret

DK_ReadTargetState:
; Copies the target's state (DK_SNAP_SIZE bytes) to de.
	ldh a, [hBattleTurn]
	and a
	jr nz, .player
	ld hl, wEnemyMonHP
	ld bc, 4 ; HP, max HP
	rst CopyBytes
	ld a, [wEnemyMonStatus]
	ld [de], a
	inc de
	ld hl, wEnemySubStatus1
	ld bc, 4
	rst CopyBytes
	ld a, [wEnemyWrapCount]
	ld [de], a
	inc de
	ld a, [wEnemyDisableCount]
	ld [de], a
	inc de
	ld a, [wEnemyEncoreCount]
	ld [de], a
	ret

.player
	ld hl, wBattleMonHP
	ld bc, 4
	rst CopyBytes
	ld a, [wBattleMonStatus]
	ld [de], a
	inc de
	ld hl, wPlayerSubStatus1
	ld bc, 4
	rst CopyBytes
	ld a, [wPlayerWrapCount]
	ld [de], a
	inc de
	ld a, [wPlayerDisableCount]
	ld [de], a
	inc de
	ld a, [wPlayerEncoreCount]
	ld [de], a
	ret

	assert wEnemyMonMaxHP == wEnemyMonHP + 2
	assert wBattleMonMaxHP == wBattleMonHP + 2

DK_BeforeMove:
	ld a, BANK(sDK_SnapBefore)
	call GetSRAMBank
	call DK_TargetIndex
	ld [sDK_SnapTarget], a
	ld de, sDK_SnapBefore
	call DK_ReadTargetState
	jmp CloseSRAM

DK_AfterMove:
; Credits the user with what its move did to the target: damage (no
; overkill), KOs, status and volatile status.
	ld a, BANK(sDK_SnapAfter)
	call GetSRAMBank
	; skip if the target changed during the move
	call DK_TargetIndex
	ld hl, sDK_SnapTarget
	cp [hl]
	jmp nz, CloseSRAM
	ld de, sDK_SnapAfter
	call DK_ReadTargetState

	call DK_UserIndex
	call DK_StatsFor
	push hl

	; damage = HP before - HP after, if positive
	ld a, [sDK_SnapBefore + 1]
	ld hl, sDK_SnapAfter + 1
	sub [hl]
	ld c, a
	ld a, [sDK_SnapBefore]
	dec hl
	sbc [hl]
	ld b, a
	jr c, .no_damage
	or c
	jr z, .no_damage
	ld a, [sDK_SnapBefore + 2]
	ld d, a
	ld a, [sDK_SnapBefore + 3]
	ld e, a
	predef ComputeHPBarPixels
	pop hl
	push hl
	ld a, [hl]
	add e
	ld [hli], a
	jr nc, .no_damage
	inc [hl]
.no_damage
	pop hl
	push hl

	; KO: the target had HP before and has none after
	ld a, [sDK_SnapBefore]
	ld b, a
	ld a, [sDK_SnapBefore + 1]
	or b
	jr z, .no_ko
	ld a, [sDK_SnapAfter]
	ld b, a
	ld a, [sDK_SnapAfter + 1]
	or b
	jr nz, .no_ko
	ld bc, DK_STAT_KOS
	add hl, bc
	inc [hl]
	inc hl ; DK_STAT_OHKOS
	; from full HP?
	ld a, [sDK_SnapBefore]
	ld b, a
	ld a, [sDK_SnapBefore + 2]
	cp b
	jr nz, .no_ko
	ld a, [sDK_SnapBefore + 1]
	ld b, a
	ld a, [sDK_SnapBefore + 3]
	cp b
	jr nz, .no_ko
	inc [hl]
.no_ko
	pop hl
	push hl

	; status: none before, some after
	ld a, [sDK_SnapBefore + 4]
	and a
	jr nz, .no_status
	ld a, [sDK_SnapAfter + 4]
	and a
	jr z, .no_status
	ld bc, DK_STAT_STATUS
	add hl, bc
	inc [hl]
.no_status
	pop hl

	; volatile statuses: newly set substatus bits...
	ld bc, DK_STAT_VOLATILE
	add hl, bc
	ld de, DK_VolatileMasks
	ld bc, sDK_SnapBefore + 5 ; substatus 1
.substatus_loop
	ld a, [de]
	and a
	jr z, .counters
	push de
	ld d, a
	ld a, [bc] ; before
	cpl
	ld e, a
	push hl
	ld hl, DK_SNAP_SIZE
	add hl, bc
	ld a, [hl] ; after
	pop hl
	and e
	and d
.count_bits
	and a
	jr z, .next_substatus
	inc [hl]
	ld d, a
	dec a
	and d ; clear the lowest set bit
	jr .count_bits
.next_substatus
	pop de
	inc de
	inc bc
	jr .substatus_loop

.counters
	; ...and the wrap, disable and encore counters starting
	ld e, 3
.counter_loop
	ld a, [bc]
	and a
	jr nz, .next_counter
	push hl
	ld hl, DK_SNAP_SIZE
	add hl, bc
	ld a, [hl]
	pop hl
	and a
	jr z, .next_counter
	inc [hl]
.next_counter
	inc bc
	dec e
	jr nz, .counter_loop
	jmp CloseSRAM

DK_VolatileMasks:
; substatus 1-4 bits that count as a volatile status
	db 1 << SUBSTATUS_IN_LOVE | 1 << SUBSTATUS_PERISH | 1 << SUBSTATUS_CURSE
	db 1 << SUBSTATUS_CANT_RUN
	db 1 << SUBSTATUS_CONFUSED
	db 1 << SUBSTATUS_LEECH_SEED
	db 0

DK_CountCrit:
	call DK_InDraft
	ret nz
	ld de, DK_STAT_CRITS
	jr DK_IncUserStat

DK_ConfusionHit:
; Marks a confusion self-KO.
	call DK_InDraft
	ret nz
	ldh a, [hBattleTurn]
	and a
	ld hl, wBattleMonHP
	jr z, .got_hp
	ld hl, wEnemyMonHP
.got_hp
	ld a, [hli]
	or [hl]
	ret nz
	ld de, DK_STAT_CONFUSION_KO
	; fallthrough
DK_IncUserStat:
	ld a, BANK(sDK_Stats)
	call GetSRAMBank
	call DK_UserIndex
	call DK_StatsFor
	add hl, de
	inc [hl]
	jmp CloseSRAM

DK_ScoreBattle:
; After the battle: turns sDK_Stats into sDK_Points. a = battle result.
	ld b, a
	ld a, BANK(sDK_Points)
	call GetSRAMBank
	ld a, b
	and $f
	ld [sDK_ScoreResult], a
	xor a
	ld [sDK_ScoreIndex], a
.loop
	call DK_ScoreMon
	ld hl, sDK_ScoreIndex
	inc [hl]
	ld a, [hl]
	cp DRAFT_TEAM_SIZE * 2
	jr c, .loop
	jmp CloseSRAM

DK_ScoreMon:
	; de = points, hl = stats
	ld a, [sDK_ScoreIndex]
	ld hl, sDK_Points
	ld bc, DK_NUM_CATEGORIES
	rst AddNTimes
	ld d, h
	ld e, l
	ld a, [sDK_ScoreIndex]
	call DK_StatsFor

	; damage: one point per 12 HP bar pixels (25%)
	ld a, [hli]
	ld c, a
	ld a, [hli]
	ld b, a
	push hl
	ld h, b
	ld l, c
	ld bc, -DK_DAMAGE_PIXELS_PER_POINT
	ld a, -1
.divide
	inc a
	add hl, bc
	jr c, .divide
	pop hl
	ld [de], a ; DK_CAT_DAMAGE
	inc de

	ld a, [hli] ; KOs
	ld b, a
	ld a, [hli] ; KOs from full HP
	ld c, a
	ld a, [hli] ; crits
	add c
	push af
	ld a, [hli] ; status
	ld c, a
	ld a, [hli] ; volatile
	add c
	ld [de], a ; DK_CAT_STATUS
	inc de
	pop af
	ld [de], a ; DK_CAT_BIG_HITS
	inc de
	ld c, [hl] ; confusion self-KOs
	push bc

	; win bonus
	ld a, [sDK_ScoreIndex]
	cp DRAFT_TEAM_SIZE
	ld b, WIN
	jr c, .got_side
	ld b, LOSE
.got_side
	ld a, [sDK_ScoreResult]
	cp b
	ld a, 1
	jr z, .won
	xor a
.won
	ld [de], a ; DK_CAT_WIN
	inc de

	; wipeouts: -1 for fainting, -6 more for a confusion self-KO
	push de
	ld a, [sDK_ScoreIndex]
	call DK_GetPartyHP
	pop de
	pop bc
	ld a, h
	or l
	ld a, 0
	jr nz, .alive
	dec a
.alive
	inc c
	dec c
	jr z, .no_confusion_ko
	sub DK_CONFUSION_KO_POINTS
.no_confusion_ko
	ld [de], a ; DK_CAT_WIPEOUTS
	inc de

	; KOs
	ld a, b
	add a
	add b
	add a ; x6
	ld [de], a ; DK_CAT_KOS
	ret

	assert DK_KO_POINTS == 6

DK_GetPartyHP:
; a = mon index 0-5. Returns its HP in hl, low byte also in a.
	cp DRAFT_TEAM_SIZE
	ld hl, wPartyMon1HP
	jr c, .got_party
	sub DRAFT_TEAM_SIZE
	ld hl, wOTPartyMon1HP
.got_party
	call GetPartyLocation
	ld a, [hli]
	ld l, [hl]
	ld h, a
	ld a, l
	ret

; Random teams

DK_GenerateTeams:
; Fills sDK_Teams, sDK_Nicknames, sDK_TrainerClasses and sDK_TrainerNames
; with two random teams. Each is a random modern trainer with either three
; mons from one Johto gym leader's party (half the time) or three mons
; from DK_SpeciesPool. No species+form appears twice.
	ld a, BANK(sDK_Teams)
	call GetSRAMBank
	ld hl, sDK_Teams
	ld bc, sDK_GenEnd - sDK_Teams
	xor a
	rst ByteFill

.team_loop
	call DK_RandomTrainer
	; the two trainers face off on the versus screen: different classes
	; and names
	ld a, [sDK_GenTeam]
	and a
	jr z, .trainer_ok
	call DK_SameTrainers
	jr c, .team_loop
.trainer_ok
	call Random
	and 1
	ld [sDK_GenLeader], a
	jr z, .slots
	; pick a leader and clear the picks
	ld a, DK_NUM_LEADERS
	call RandomRange
	ld [sDK_GenLeaderIndex], a
	ld a, -1
	ld hl, sDK_GenPicks
	ld [hli], a
	ld [hli], a
	ld [hl], a

.slots
	xor a
	ld [sDK_GenSlot], a
.slot_loop
	call DK_GenerateMon
	ld hl, sDK_GenSlot
	inc [hl]
	ld a, [hl]
	cp DRAFT_TEAM_SIZE
	jr c, .slot_loop

	ld hl, sDK_GenTeam
	inc [hl]
	ld a, [hl]
	cp 2
	jr c, .team_loop
	jmp CloseSRAM

DK_SameTrainers:
; Returns carry if both teams' trainers have the same class or name.
	ld a, [sDK_TrainerClasses]
	ld hl, sDK_TrainerClasses + 1
	cp [hl]
	scf
	ret z
	ld hl, sDK_TrainerNames
	ld de, sDK_TrainerNames + NAME_LENGTH
.loop
	ld a, [de]
	cp [hl]
	jr nz, .different
	inc de
	inc hl
	cp "@"
	jr nz, .loop
	scf
	ret
.different
	and a
	ret

DK_CurRecord:
; hl = record for sDK_GenTeam/sDK_GenSlot, de = its nickname
	ld a, [sDK_GenTeam]
	ld c, a
	add a
	add c ; *3
	ld c, a
	ld a, [sDK_GenSlot]
	add c
	push af
	ld hl, sDK_Nicknames
	ld bc, MON_NAME_LENGTH
	rst AddNTimes
	ld d, h
	ld e, l
	pop af
	ld hl, sDK_Teams
	ld bc, DK_REC_SIZE
	rst AddNTimes
	ret

DK_GenerateMon:
	ld a, [sDK_GenLeader]
	and a
	jr nz, .leader

.random
	ld a, DK_NUM_POOL
	call RandomRange
	ld hl, DK_SpeciesPool
	ld bc, DK_POOL_SIZE
	rst AddNTimes
	call DK_IsDuplicate
	jr c, .random
	push hl
	call DK_CurRecord
	pop bc
	call DK_WriteMon
.random_name
	; nickname = species name
	ld a, [hl]
	ld [wNamedObjectIndex], a
	push de
	call GetPokemonName
	pop de
	ld hl, wStringBuffer1
	ld bc, MON_NAME_LENGTH
	rst CopyBytes
	ret

.leader
	; hl = this leader's party
	ld a, [sDK_GenLeaderIndex]
	ld hl, DK_LeaderTeams
	add a
	ld c, a
	ld b, 0
	add hl, bc
	ld a, [hli]
	ld h, [hl]
	ld l, a
.pick
	push hl
	ld a, [hl]
	call RandomRange
	; not picked yet?
	ld hl, sDK_GenPicks
	cp [hl]
	jr z, .again
	inc hl
	cp [hl]
	jr z, .again
	inc hl
	cp [hl]
	jr z, .again
	; mark it
	ld c, a
	ld a, [sDK_GenSlot]
	ld e, a
	ld d, 0
	ld hl, sDK_GenPicks
	add hl, de
	ld [hl], c
	pop hl
	inc hl
	ld a, c
	ld bc, DK_POOL_SIZE + MON_NAME_LENGTH
	rst AddNTimes
	call DK_IsDuplicate ; a leader mon can match one on the other team
	jr nc, .leader_ok
	; leave the other team's copy; take a random mon instead
	jr .random
.again
	pop hl
	jr .pick
.leader_ok
	push hl
	call DK_CurRecord
	pop bc
	call DK_WriteMon
	; nickname from the party data, or the species name if it has none
	ld h, b
	ld l, c
	ld bc, DK_POOL_SIZE
	add hl, bc
	ld a, [hl]
	cp "@"
	jr z, .species_name
	ld bc, MON_NAME_LENGTH
	rst CopyBytes
	ret

.species_name
	call DK_CurRecord
	jr .random_name

DK_IsDuplicate:
; Returns carry if the pool entry at hl (species, form) is already in a
; team. Preserves hl.
	push hl
	ld a, [hli]
	ld b, a
	ld c, [hl]
	ld hl, sDK_Teams
	ld e, DRAFT_TEAM_SIZE * 2
.loop
	ld a, [hl]
	cp b
	jr nz, .next
	inc hl
	ld a, [hld]
	and FORM_MASK
	cp c
	jr z, .found
.next
	ld a, DK_REC_SIZE
	add l
	ld l, a
	adc h
	sub l
	ld h, a
	dec e
	jr nz, .loop
	pop hl
	and a
	ret
.found
	pop hl
	scf
	ret

DK_WriteMon:
; Writes the record at hl from the pool entry at bc (species, form, gender
; kind, 4 moves) plus a random item, DVs, ability and nature, then puts a
; random TM or tutor move in it. Preserves bc, de, hl.
	push bc
	push de
	push hl
	ld d, h
	ld e, l
	ld h, b
	ld l, c
	ld a, [hli] ; species
	ld [de], a
	inc de
	ld a, [hli] ; form
	ld c, a
	ld a, [hli] ; gender kind
	call DK_GenderBit
	or c
	ld [de], a
	inc de
	; item
	push hl
	call Random
	and 31
	ld c, a
	ld b, 0
	ld hl, DK_ItemPool
	add hl, bc
	ld a, [hl]
	ld [de], a
	inc de
	pop hl
	; moves
	ld bc, NUM_MOVES
	rst CopyBytes
	; DVs
	ld b, 3
.dvs
	call Random
	ld [de], a
	inc de
	dec b
	jr nz, .dvs
	; personality: ability slot 1-3, nature
	ld a, 3
	call RandomRange
	inc a
	swap a
	add a ; ability slot << 5
	ld b, a
	ld a, NUM_NATURES
	call RandomRange
	or b
	ld [de], a

	pop hl
	push hl
	call DK_AddRandomMove
	pop hl
	pop de
	pop bc
	ret

DK_GenderBit:
; a = gender kind from the generated data. Returns MALE or FEMALE.
	cp DK_FEMALE
	jr z, .female
	and a ; DK_RANDOM_GENDER
	jr nz, .male
	call Random
	and FEMALE
	ret
.female
	ld a, FEMALE
	ret
.male
	xor a ; MALE
	ret

DK_AddRandomMove:
; Puts one TM or tutor move in a random move slot (an empty slot first) of
; the mon at record hl. About 3 in 16 mons get Swagger; the rest get a move
; picked evenly from the DK_TMPool moves that their base stats' TM/tutor
; list allows and that they don't know yet. Preserves hl.
	call Random
	and $f
	cp 3
	jr nc, .from_list
	ld a, SWAGGER
	call DK_CanAddMove
	ld a, SWAGGER
	jr c, DK_PutMove
.from_list
	; count the candidates
	ld bc, 0 ; b = pool index, c = count
	ld de, DK_TMPool
.count_loop
	ld a, [de]
	push de
	push bc
	call DK_CanAddMove
	pop bc
	pop de
	jr nc, .count_next
	inc c
.count_next
	inc de
	inc b
	ld a, b
	cp DK_NUM_TM_POOL
	jr c, .count_loop
	ld a, c
	and a
	ret z
	; take a random one of them
	call RandomRange
	ld c, a
	ld de, DK_TMPool
.find_loop
	ld a, [de]
	push de
	push bc
	call DK_CanAddMove
	pop bc
	pop de
	jr nc, .find_next
	ld a, c
	and a
	jr z, .found
	dec c
.find_next
	inc de
	jr .find_loop
.found
	ld a, [de]
	; fallthrough

DK_PutMove:
; Puts move a in record hl: the first empty move slot, else a random one.
; Preserves hl.
	push hl
	ld b, a
	inc hl
	inc hl
	inc hl
	ld c, NUM_MOVES
.empty_loop
	ld a, [hl]
	and a
	jr z, .put
	inc hl
	dec c
	jr nz, .empty_loop
	pop hl
	push hl
	ld a, NUM_MOVES
	call RandomRange
	add 3
	ld e, a
	ld d, 0
	add hl, de
.put
	ld [hl], b
	pop hl
	ret

DK_CanAddMove:
; Returns carry if the mon at record hl can learn move a (its base stats'
; TM/tutor list) and doesn't know it yet. Preserves hl.
	push hl
	ld [wPutativeTMHMMove], a
	ld b, a
	inc hl
	inc hl
	inc hl
	ld c, NUM_MOVES
.known_loop
	ld a, [hli]
	cp b
	jr z, .no
	dec c
	jr nz, .known_loop
	pop hl
	push hl
	ld a, [hli]
	ld [wCurPartySpecies], a
	ld a, [hl]
	and FORM_MASK
	ld [wCurForm], a
	farcall CanLearnTMHMMove
	pop hl
	ld a, c
	and a
	ret z
	scf
	ret

.no
	pop hl
	and a
	ret

DK_RandomTrainer:
; Picks a class and a name for team sDK_GenTeam.
	ld a, DK_NUM_CLASSES
	call RandomRange
	ld hl, DK_TrainerClasses
	ld bc, 3
	rst AddNTimes
	ld a, [hli]
	ld c, a
	ld a, [sDK_GenTeam]
	ld e, a
	ld d, 0
	push hl
	ld hl, sDK_TrainerClasses
	add hl, de
	ld [hl], c
	pop hl
	ld a, [hli] ; gender
	ld b, [hl]  ; names that fit
	ld hl, DK_MaleNames
	cp DK_FEMALE
	jr nz, .got_list
	ld hl, DK_FemaleNames
.got_list
	ld a, b
	call RandomRange
	and a
	jr z, .got_name
	ld b, a
.skip
	ld a, [hli]
	cp "@"
	jr nz, .skip
	dec b
	jr nz, .skip
.got_name
	push hl
	ld a, [sDK_GenTeam]
	ld hl, sDK_TrainerNames
	ld bc, NAME_LENGTH
	rst AddNTimes
	ld d, h
	ld e, l
	pop hl
.copy
	ld a, [hli]
	ld [de], a
	inc de
	cp "@"
	jr nz, .copy
	ret

dk_nick: MACRO
; One byte per character, like a name typed by the player: ngrams (one byte
; for "nd", "ow"...) would make the battle HUD misjudge a 10-letter name.
	for _i, 1, STRLEN(\1) + 1
		db STRSUB(\1, _i, 1)
	endr
	ds MON_NAME_LENGTH - STRLEN(\1), "@"
ENDM

INCLUDE "data/events/draft_kingdras_data.asm"
