; Kimono Girl Hidden Power palette selector.
;
; Flow (see KimonoHiddenPowerScript):
;   1. Pick a party Pokémon.
;   2. A full-screen picker shows its front and back sprites. Left/Right
;      cycles the Hidden Power type (plus "Max DVs") and recolors the
;      sprites live. A accepts, B cancels.
;   3. The script asks for confirmation, then the DVs are written and the
;      Pokémon's stats are recalculated.
;
; Nothing is written to the party until Special_KimonoApplyHiddenPowerDVs.

KIMONO_HP_DEFAULT     EQU 8  ; Fire
KIMONO_HP_NUM_OPTIONS EQU 17 ; 16 Hidden Power types + Max DVs
KIMONO_HP_MAX_DVS     EQU -1

KIMONO_HP_BACKPIC_TILE EQU 7 * 7 ; backpic tiles follow the 7x7 frontpic

; Layout (tile coordinates on the 20x18 screen)
KIMONO_HP_TITLE_X  EQU 1
KIMONO_HP_TITLE_Y  EQU 1
KIMONO_HP_TYPE_X   EQU 6 ; 8-tile field between the arrows
KIMONO_HP_TYPE_Y   EQU 3
KIMONO_HP_FRONT_X  EQU 11
KIMONO_HP_FRONT_Y  EQU 5
KIMONO_HP_BACK_X   EQU 2
KIMONO_HP_BACK_Y   EQU 11
KIMONO_HP_HINTS_X  EQU 1
KIMONO_HP_HINTS_Y  EQU 17

KimonoHiddenPowerScript::
; Common script for every Kimono Girl.
; Returns hScriptVar: 0 = cancelled or declined, 1 = egg, 2 = DVs changed.
	special Special_KimonoHiddenPowerSelect
	ifequal 0, .done
	ifequal 1, .done
	writetext KimonoHiddenPowerConfirmText
	yesorno
	iffalse .declined
	special Special_KimonoApplyHiddenPowerDVs
	setval 2
.done
	end

.declined
	setval 0
	end

KimonoHiddenPowerConfirmText:
	text "So you choose"
	line "@"
	text_ram wStringBuffer3
	text "?"

	para "Are you sure?"
	done

Special_KimonoHiddenPowerSelect:
	farcall SelectMonFromParty
	jr c, .cancel
	ld a, MON_IS_EGG
	call GetPartyParamLocation
	bit MON_IS_EGG_F, [hl]
	jr nz, .egg
	call FadeToMenu
	call KimonoHiddenPowerScreen
	push af
	call ExitAllMenus
	pop af
	jr c, .cancel
	ld a, 2
	jr .done

.egg
	ld a, 1
	jr .done

.cancel
	xor a
.done
	ldh [hScriptVar], a
	ret

Special_KimonoApplyHiddenPowerDVs:
; Write wKimonoDVs to [wCurPartyMon] and recalculate its stats.
	ld a, MON_DVS
	call GetPartyParamLocation
	ld d, h
	ld e, l
	ld hl, wKimonoDVs
	ld bc, 3
	rst CopyBytes
	farjp UpdatePkmnStats

KimonoHiddenPowerScreen:
; Returns carry if cancelled. Otherwise the chosen DVs are in
; wKimonoDVs and the option name is in wStringBuffer3.
	call ClearBGPalettes
	call ClearTileMap
	call ClearSprites
	call DisableLCD
	xor a
	ldh [hBGMapMode], a

; Load the party struct into wTempMon (its DVs are used as preview scratch)
	ld a, [wCurPartyMon]
	inc a
	ld c, a
	ld b, 1
	farcall CopyBetweenPartyAndTemp

; Load the front and back pics
	ld hl, wTempMonForm
	predef GetVariant
	call GetBaseData
	ld de, vTiles2
	predef GetFrontpic
	ld de, vTiles2 tile KIMONO_HP_BACKPIC_TILE
	predef GetBackpic

; Place the frontpic (7x7, upper right)
	hlcoord KIMONO_HP_FRONT_X, KIMONO_HP_FRONT_Y
	farcall PlaceFrontpicAtHL

; Place the backpic (6x6, lower left)
	xor a
	ld [wBoxAlignment], a
	ld a, KIMONO_HP_BACKPIC_TILE
	ldh [hGraphicStartTile], a
	hlcoord KIMONO_HP_BACK_X, KIMONO_HP_BACK_Y
	lb bc, 6, 6
	predef PlaceGraphic

; Place the static text
	hlcoord KIMONO_HP_TITLE_X, KIMONO_HP_TITLE_Y
	ld de, .TitleString
	rst PlaceString
	hlcoord KIMONO_HP_TYPE_X - 1, KIMONO_HP_TYPE_Y
	ld [hl], "◀"
	hlcoord KIMONO_HP_TYPE_X + 8, KIMONO_HP_TYPE_Y
	ld [hl], "▶"
	hlcoord KIMONO_HP_HINTS_X, KIMONO_HP_HINTS_Y
	ld de, .HintsString
	rst PlaceString

; Start on the default option
	ld a, KIMONO_HP_DEFAULT
	ldh [hScriptVar], a
	call .UpdateSelection

; Show the screen
	call EnableLCD
	ld a, CGB_KIMONO_HIDDEN_POWER
	call GetCGBLayout
	call ApplyAttrAndTilemapInVBlank
	call SetPalettes

.input_loop
	call DelayFrame
	call JoyTextDelay
	ldh a, [hJoyLast]
	bit B_BUTTON_F, a
	jr nz, .cancel
	bit A_BUTTON_F, a
	jr nz, .accept
	bit D_LEFT_F, a
	jr nz, .left
	bit D_RIGHT_F, a
	jr z, .input_loop
; right
	ldh a, [hScriptVar]
	inc a
	cp KIMONO_HP_NUM_OPTIONS
	jr c, .changed
	xor a
	jr .changed

.left
	ldh a, [hScriptVar]
	and a
	jr nz, .no_wrap
	ld a, KIMONO_HP_NUM_OPTIONS
.no_wrap
	dec a
.changed
	ldh [hScriptVar], a
	call PlayClickSFX
	call .UpdateSelection
	ld a, CGB_KIMONO_HIDDEN_POWER
	call GetCGBLayout
	call ApplyTilemapInVBlank
	jr .input_loop

.accept
	call PlayClickSFX
	ld hl, wTempMonDVs
	ld de, wKimonoDVs
	ld bc, 3
	rst CopyBytes
	and a
	ret

.cancel
	scf
	ret

.UpdateSelection:
; Copy option [hScriptVar]'s name to wStringBuffer3 and its DVs to
; wTempMonDVs, then redraw the name centered between the arrows.
	ldh a, [hScriptVar]
	ld hl, KimonoHiddenPowerOptions
	ld bc, 4
	rst AddNTimes
	ld a, [hli]
	push hl
	cp KIMONO_HP_MAX_DVS
	jr z, .max_dvs
	ld [wNamedObjectIndex], a
	farcall GetTypeName
	ld hl, wStringBuffer1
	jr .got_name
.max_dvs
	ld hl, .MaxDVsString
.got_name
	ld de, wStringBuffer3
	ld bc, 9 ; up to 8 characters + "@"
	rst CopyBytes
	pop hl
	ld de, wTempMonDVs
	ld bc, 3
	rst CopyBytes

; Names may contain ngram bytes (e.g. "ng" is one byte but two tiles),
; so measure the placed width instead of counting bytes.
	call .ClearNameField
	hlcoord KIMONO_HP_TYPE_X, KIMONO_HP_TYPE_Y
	ld de, wStringBuffer3
	rst PlaceString ; bc = tile after the name
	ld a, c
	sub LOW(wTileMap + KIMONO_HP_TYPE_X + KIMONO_HP_TYPE_Y * SCREEN_WIDTH)
; Center the name in the 8-tile field
	ld c, a
	ld a, 8
	sub c
	ret c ; too wide to center (shouldn't happen)
	srl a
	ret z ; already centered
	push af
	call .ClearNameField
	pop af
	ld c, a
	ld b, 0
	hlcoord KIMONO_HP_TYPE_X, KIMONO_HP_TYPE_Y
	add hl, bc
	ld de, wStringBuffer3
	rst PlaceString
	ret

.ClearNameField:
	hlcoord KIMONO_HP_TYPE_X, KIMONO_HP_TYPE_Y
	ld bc, 8
	ld a, " "
	rst ByteFill
	ret

.TitleString:
	db "Hidden Power Type@"

.HintsString:
	db "A: OK   B: Cancel@"

.MaxDVsString:
	db "Max DVs@"

KimonoHiddenPowerOptions:
; type (or KIMONO_HP_MAX_DVS), DV bytes
; These DVs match the Hidden Power patterns in engine/gfx/vary_colors.asm.
	table_width 4, KimonoHiddenPowerOptions
	db FIGHTING, $ff, $ee, $ee
	db FLYING,   $ff, $fe, $ee
	db POISON,   $ff, $ef, $ee
	db GROUND,   $ff, $ff, $ee
	db ROCK,     $ff, $ee, $fe
	db BUG,      $ff, $fe, $fe
	db GHOST,    $ff, $ef, $fe
	db STEEL,    $ff, $ff, $fe
	db FIRE,     $ff, $ee, $ef
	db WATER,    $ff, $fe, $ef
	db GRASS,    $ff, $ef, $ef
	db ELECTRIC, $ff, $ff, $ef
	db PSYCHIC,  $ff, $ee, $ff
	db ICE,      $ff, $fe, $ff
	db DRAGON,   $ff, $ef, $ff
	db DARK,     $fe, $ff, $ff
	db KIMONO_HP_MAX_DVS, $ff, $ff, $ff
	assert_table_length KIMONO_HP_NUM_OPTIONS
