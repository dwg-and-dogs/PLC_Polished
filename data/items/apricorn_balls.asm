ApricornBalls:
; the item a crafting bench makes from each apricorn
	table_width 1, ApricornBalls
	db JEZE_BALL  ; RADIANT_OPAL
	db BUB_BALL   ; SHORE_FOAM
	db DECI_BALL  ; FIXED_CHARGE
	db HERB_BALL  ; TOUGH_LEAVES
	db FAST_BALL  ; WHT_APRICORN
	db GEODE      ; HOLLOW_ROCK
	db LOVE_BALL  ; PNK_APRICORN
	db DRACO_BALL ; DRACOMOULT
	assert_table_length NUM_APRICORNS
	db -1 ; end (for IsInByteArray)
