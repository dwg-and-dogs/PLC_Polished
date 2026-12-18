; Kanto Pokémon in water

	def_water_wildmons HOLLYS_HOLT
	db 4 percent ; encounter rate
	wildmon 15, POLIWAG
	wildmon 20, POLIWAG
	wildmon 25, POLIWHIRL
	end_water_wildmons

	def_water_wildmons ANARRES_TOWN
	db 4 percent ; encounter rate
	wildmon 15, POLIWAG
	wildmon 20, POLIWAG
	wildmon 25, POLIWHIRL
	end_water_wildmons

	def_water_wildmons MISTY_BASIN
	db 4 percent ; encounter rate
	wildmon 15, POLIWAG
	wildmon 20, SLOWPOKE
	wildmon 25, POLIWHIRL
	end_water_wildmons
; new maps
	def_water_wildmons CALM_COAST
	db 4 percent ; encounter rate
	wildmon 20, TENTACOOL
	wildmon 25, MANTINE
	wildmon 30, OCTILLERY
	end_water_wildmons

	def_water_wildmons GAULDENROD
	db 4 percent ; encounter rate
	wildmon 20, TENTACOOL
	wildmon 25, MANTINE
	wildmon 30, OCTILLERY
	end_water_wildmons

	def_water_wildmons SERENE_SPRINGS
	db 4 percent ; encounter rate
	wildmon 25, WOOPER
	wildmon 20, WOOPER
	wildmon 25, POLIWHIRL
	end_water_wildmons

	def_water_wildmons STADIUM_GROUNDS
	db 4 percent ; encounter rate
	wildmon 15, POLIWAG
	wildmon 20, POLIWAG
	wildmon 25, POLIWAG
	end_water_wildmons

	def_water_wildmons WESTERN_CAPITAL
	db 4 percent ; encounter rate
	wildmon 15, POLIWAG
	wildmon 20, SLOWPOKE
	wildmon 25, POLIWHIRL
	end_water_wildmons

	def_water_wildmons TRADERS_LANDING
	db 4 percent ; encounter rate
	wildmon 20, TENTACOOL
	wildmon 25, MANTINE
	wildmon 30, OCTILLERY
	end_water_wildmons

	def_water_wildmons PHANTOM_FJORD
	db 4 percent ; encounter rate
	wildmon 35, SEADRA
	wildmon 35, HORSEA
	wildmon 24, GASTLY
	end_water_wildmons

	def_water_wildmons SEAFLUX_NEXUS
	db 4 percent ; encounter rate
	wildmon 30, OCTILLERY
	wildmon 31, SEADRA
	wildmon 32, QWILFISH, HISUIAN_FORM
	end_water_wildmons

	def_water_wildmons SHELTERED_SHORES
	db 4 percent ; encounter rate
	wildmon 30, MANTINE
	wildmon 31, CORSOLA
	wildmon 32, LANTURN
	end_water_wildmons

	def_water_wildmons LANDING_DOCKS
	db 4 percent ; encounter rate
	wildmon 20, TENTACRUEL
	wildmon 25, QWILFISH
	wildmon 30, OCTILLERY
	end_water_wildmons

	def_water_wildmons ARDUOUS_ANCHORAGE
	db 4 percent ; encounter rate
	wildmon 20, TENTACRUEL
	wildmon 25, QWILFISH
	wildmon 30, OCTILLERY
	end_water_wildmons

	def_water_wildmons TRANQUIL_TARN
	db 1 percent ; encounter rate
	wildmon 25, LAPRAS
	wildmon 30, BASCULIN
	wildmon 35, GYARADOS
	end_water_wildmons

	def_water_wildmons SULFUR_STY
	db 4 percent ; encounter rate
	wildmon 35, SLOWBRO
	wildmon 40, POLIWHIRL
	wildmon 35, QUAGSIRE
	end_water_wildmons
	
	def_water_wildmons SHIMMER_SADDLE
	db 4 percent 
	wildmon 25, POLIWHIRL
	wildmon 25, POLIWHIRL
	wildmon 20, BASCULIN
	end_water_wildmons

; Added for the DexNav exceptions (Dec 2026): maps with surfable water but no table

	def_water_wildmons CIANWOOD_COVE ; same as Sheltered Shores
	db 4 percent ; encounter rate
	wildmon 30, MANTINE
	wildmon 31, CORSOLA
	wildmon 32, LANTURN
	end_water_wildmons

	def_water_wildmons CLASTS_CRADLE_2F ; same as Sulfur Sty
	db 4 percent ; encounter rate
	wildmon 35, SLOWBRO
	wildmon 40, POLIWHIRL
	wildmon 35, QUAGSIRE
	end_water_wildmons

	def_water_wildmons FERALIGATR_LAIR ; Magikarp only; levels as Tranquil Tarn
	db 1 percent ; encounter rate (as Tranquil Tarn)
	wildmon 25, MAGIKARP
	wildmon 30, MAGIKARP
	wildmon 35, MAGIKARP
	end_water_wildmons

	def_water_wildmons SEAFLUX_NEXUS_B1F ; same as Sheltered Shores, rarely
	db 1 ; encounter rate: the lowest possible (1/256)
	wildmon 30, MANTINE
	wildmon 31, CORSOLA
	wildmon 32, LANTURN
	end_water_wildmons

	def_water_wildmons SEAFLUX_NEXUS_B2F ; same as Sheltered Shores, rarely
	db 1 ; encounter rate: the lowest possible (1/256)
	wildmon 30, MANTINE
	wildmon 31, CORSOLA
	wildmon 32, LANTURN
	end_water_wildmons

	def_water_wildmons SEAFLUX_NEXUS_B3F ; same as Sheltered Shores, rarely
	db 1 ; encounter rate: the lowest possible (1/256)
	wildmon 30, MANTINE
	wildmon 31, CORSOLA
	wildmon 32, LANTURN
	end_water_wildmons

	def_water_wildmons SINJOH_CROSSROADS ; moved from Empire's Extent, which has no water
	db 4 percent ; encounter rate
	wildmon 37, SLOWBRO
	wildmon 40, POLIWHIRL
	wildmon 35, QUAGSIRE
	end_water_wildmons

	db -1 ; end
