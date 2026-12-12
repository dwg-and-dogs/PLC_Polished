BattleCommand_spikes:
	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemyHazards
	jr z, .got_hazards
	ld hl, wPlayerHazards
.got_hazards
	ld a, [hl]
	and HAZARDS_SPIKES
	cp HAZARDS_SPIKES
	jmp z, FailSpikes
	ld a, HAZARDS_SPIKES / 3
	add [hl]
	ld [hl], a

	call AnimateCurrentMove

	ld hl, SpikesText
	jmp StdBattleTextbox

BattleCommand_toxicspikes:
	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemyHazards
	jr z, .got_screens
	ld hl, wPlayerHazards
.got_screens
	ld a, [hl]
	and HAZARDS_TOXIC_SPIKES
	cp (HAZARDS_TOXIC_SPIKES / 3) * 2
	jmp z, FailSpikes
	ld a, HAZARDS_TOXIC_SPIKES / 3
	add [hl]
	ld [hl], a

	call AnimateCurrentMove

	ld hl, ToxicSpikesText
	jmp StdBattleTextbox

.failed
	jmp FailSpikes

BattleCommand_stealthrock:
; Set Stealth Rock on the target's side. Stealth Rock itself fails if
; it's already up; Stone Axe just skips this step.
	ld a, BATTLE_VARS_MOVE_EFFECT
	call GetBattleVar
	ld b, a
	ldh a, [hBattleTurn]
	and a
	ld hl, wEnemyHazards
	jr z, .got_hazards
	ld hl, wPlayerHazards
.got_hazards
	ld a, [hl]
	and HAZARDS_STEALTH_ROCK
	jr z, .set
	ld a, b
	cp EFFECT_STEALTH_ROCK
	ret nz
	jmp FailSpikes

.set
	ld a, [hl]
	or HAZARDS_STEALTH_ROCK
	ld [hl], a
	ld a, b
	cp EFFECT_STEALTH_ROCK
	call z, AnimateCurrentMove
	ld hl, StealthRockText
	jmp StdBattleTextbox

StealthRockDamage:
; Called from SpikesDamage when the user switches in.
; Deals 1/8 max HP, scaled by how effective Rock is against the user
; (1/32 for 0.25x up to 1/2 for 4x). Input: hl = user's hazards, b = ability.
	ld a, [hl]
	and HAZARDS_STEALTH_ROCK
	ret z
	ld a, b
	cp MAGIC_GUARD
	ret z

	ld hl, wBattleMonType1
	call GetUserMonAttr
	ld a, [hli]
	ld b, a
	ld c, [hl]

	ld e, 3 ; damage = max HP >> e
	ld hl, InverseTypeMatchups
	ld a, [wBattleType]
	cp BATTLETYPE_INVERSE
	jr z, .loop
	ld hl, TypeMatchups
.loop
	ld a, [hli]
	cp $ff
	jr z, .got_shift
	cp $fe
	jr z, .loop
	cp ROCK
	jr nz, .next
	ld a, [hl]
	cp b
	jr z, .match
	cp c
	jr nz, .next
.match
	inc hl
	ld a, [hli]
	and a
	ret z ; immune
	cp SUPER_EFFECTIVE
	jr nz, .not_se
	dec e
	jr .loop
.not_se
	cp NOT_VERY_EFFECTIVE
	jr nz, .loop
	inc e
	jr .loop
.next
	inc hl
	inc hl
	jr .loop

.got_shift
	push de
	call GetMaxHP
	pop de
.shift
	srl b
	rr c
	dec e
	jr nz, .shift
	ld a, b
	or c
	jr nz, .got_damage
	inc c
.got_damage
	predef SubtractHPFromUser
	call UpdateUserInParty
	ld hl, BattleText_UserHurtByStealthRock
	jmp StdBattleTextbox
