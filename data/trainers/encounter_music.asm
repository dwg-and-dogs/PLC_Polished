TrainerEncounterMusic:
; entries correspond to trainer classes (see constants/trainer_constants.asm)
	table_width 1, TrainerEncounterMusic
	db MUSIC_HIKER_ENCOUNTER
	db MUSIC_BEAUTY_ENCOUNTER ; carrie
	db MUSIC_HIKER_ENCOUNTER ; cal
	db MUSIC_YOUNGSTER_ENCOUNTER ; falkner
	db MUSIC_YOUNGSTER_ENCOUNTER ; bugsy
	db MUSIC_OFFICER_ENCOUNTER ; morty
	db MUSIC_LASS_ENCOUNTER ; whitney
	db MUSIC_OFFICER_ENCOUNTER ; chuck
	db MUSIC_LASS_ENCOUNTER ; jasmine
	db MUSIC_OFFICER_ENCOUNTER ; pryce
	db MUSIC_BEAUTY_ENCOUNTER ; clair
	db MUSIC_HIKER_ENCOUNTER ; KURT
	db MUSIC_HIKER_ENCOUNTER ; MEJIMI
	db MUSIC_OFFICER_ENCOUNTER ; bruno
	db MUSIC_HIKER_ENCOUNTER ; SANDRA
	db MUSIC_OFFICER_ENCOUNTER ; KURT_FINAL
	db MUSIC_YOUNGSTER_ENCOUNTER ; brock
	db MUSIC_LASS_ENCOUNTER ; SAMSARA
	db MUSIC_OFFICER_ENCOUNTER ; lt_surge
	db MUSIC_OFFICER_ENCOUNTER ; erika
	db MUSIC_LASS_ENCOUNTER ; janine
	db MUSIC_BEAUTY_ENCOUNTER ; sabrina
	db MUSIC_OFFICER_ENCOUNTER ; HOLLIS
	db MUSIC_RIVAL_ENCOUNTER ; blue
	db MUSIC_HIKER_ENCOUNTER ; red
	db MUSIC_HIKER_ENCOUNTER ; gold ; todo check - encounter music guessed
	db MUSIC_RIVAL_ENCOUNTER ; rival0
	db MUSIC_RIVAL_ENCOUNTER ; rival1
	db MUSIC_RIVAL_ENCOUNTER ; rival_final ; todo check - encounter music guessed
	db MUSIC_OFFICER_ENCOUNTER ; ninja
	db MUSIC_LYRA_ENCOUNTER_HGSS ; lyra2
	db MUSIC_YOUNGSTER_ENCOUNTER ; youngster
	db MUSIC_YOUNGSTER_ENCOUNTER ; bug_catcher
	db MUSIC_YOUNGSTER_ENCOUNTER ; camper
	db MUSIC_LASS_ENCOUNTER ; picnicker
	db MUSIC_LASS_ENCOUNTER ; twins
	db MUSIC_HIKER_ENCOUNTER ; fisher
	db MUSIC_YOUNGSTER_ENCOUNTER ; bird_keeper
	db MUSIC_HIKER_ENCOUNTER ; hiker
	db MUSIC_OFFICER_ENCOUNTER ; BRIGADER
	db MUSIC_ROCKET_ENCOUNTER ; gruntf
	db MUSIC_HIKER_ENCOUNTER ; pokefanm
	db MUSIC_BEAUTY_ENCOUNTER ; pokefanf
	db MUSIC_OFFICER_ENCOUNTER ; officerm
	db MUSIC_OFFICER_ENCOUNTER ; officerf
	db MUSIC_BEAUTY_ENCOUNTER ; nurse
	db MUSIC_POKEMANIAC_ENCOUNTER ; pokemaniac
	db MUSIC_LASS_ENCOUNTER ; cosplayer
	db MUSIC_POKEMANIAC_ENCOUNTER ; super_nerd
	db MUSIC_LASS_ENCOUNTER ; lass
	db MUSIC_BEAUTY_ENCOUNTER ; beauty
	db MUSIC_POKEMANIAC_ENCOUNTER ; bug_maniac
	db MUSIC_HIKER_ENCOUNTER ; ruin_maniac
	db MUSIC_HIKER_ENCOUNTER ; firebreather
	db MUSIC_POKEMANIAC_ENCOUNTER ; juggler
	db MUSIC_YOUNGSTER_ENCOUNTER ; schoolboy
	db MUSIC_LASS_ENCOUNTER ; schoolgirl
	db MUSIC_YOUNGSTER_ENCOUNTER ; psychic_t
	db MUSIC_SAGE_ENCOUNTER ; hex_maniac
	db MUSIC_SAGE_ENCOUNTER ; sage
	db MUSIC_SAGE_ENCOUNTER ; medium
	db MUSIC_KIMONO_ENCOUNTER ; kimono_girl_1
	db MUSIC_KIMONO_ENCOUNTER ; kimono_girl_2
	db MUSIC_KIMONO_ENCOUNTER ; kimono_girl_3
	db MUSIC_KIMONO_ENCOUNTER ; kimono_girl_4
	db MUSIC_KIMONO_ENCOUNTER ; kimono_girl_5
	db MUSIC_SAGE_ENCOUNTER ; elder
	db MUSIC_LASS_ENCOUNTER ; sr_and_jr
	db MUSIC_HIKER_ENCOUNTER ; couple
	db MUSIC_HIKER_ENCOUNTER ; gentleman
	db MUSIC_YOUNGSTER_ENCOUNTER ; rich_boy
	db MUSIC_LASS_ENCOUNTER ; HISUI_FEMALE
	db MUSIC_LASS_ENCOUNTER ; breeder
	db MUSIC_LASS_ENCOUNTER ; baker
	db MUSIC_LASS_ENCOUNTER ; cowgirl
	db MUSIC_HIKER_ENCOUNTER ; sailor
	db MUSIC_HIKER_ENCOUNTER ; swimmerm
	db MUSIC_BEAUTY_ENCOUNTER ; swimmerf
	db MUSIC_POKEMANIAC_ENCOUNTER ; burglar
	db MUSIC_POKEMANIAC_ENCOUNTER ; pi
	db MUSIC_POKEMANIAC_ENCOUNTER ; scientist
	db MUSIC_ROCKET_ENCOUNTER ; rocket_scientist
	db MUSIC_HIKER_ENCOUNTER ; boarder
	db MUSIC_BEAUTY_ENCOUNTER ; skier
	db MUSIC_HIKER_ENCOUNTER ; blackbelt_t
	db MUSIC_LASS_ENCOUNTER ; battle_girl
	db MUSIC_HIKER_ENCOUNTER ; dragon_tamer
	db MUSIC_HIKER_ENCOUNTER ; engineer
	db MUSIC_BEAUTY_ENCOUNTER ; teacher
	db MUSIC_HIKER_ENCOUNTER ; dragon_rider_m ; todo check - encounter music guessed
	db MUSIC_BEAUTY_ENCOUNTER ; dragon_rider_f ; todo check - encounter music guessed
	db MUSIC_SAGE_ENCOUNTER ; mystic_m ; todo check - encounter music guessed
	db MUSIC_SAGE_ENCOUNTER ; mystic_f ; todo check - encounter music guessed
	db MUSIC_HIKER_ENCOUNTER ; tamer
	db MUSIC_BEAUTY_ENCOUNTER ; artist
	db MUSIC_BEAUTY_ENCOUNTER ; aroma_lady
	db MUSIC_HIKER_ENCOUNTER ; mountaineer ; todo check - encounter music guessed
	db MUSIC_BEAUTY_ENCOUNTER ; waitress
	db MUSIC_HIKER_ENCOUNTER ; sightseerm
	db MUSIC_BEAUTY_ENCOUNTER ; sightseerf
	db MUSIC_HIKER_ENCOUNTER ; sightseers
	db MUSIC_HIKER_ENCOUNTER ; cooltrainerm
	db MUSIC_BEAUTY_ENCOUNTER ; cooltrainerf
	db MUSIC_HIKER_ENCOUNTER ; ace_duo
	db MUSIC_HIKER_ENCOUNTER ;  -- NOMAD_M
	db MUSIC_BEAUTY_ENCOUNTER ; caitlin -- NOMAD_F
	db MUSIC_HIKER_ENCOUNTER ; veteranm
	db MUSIC_HIKER_ENCOUNTER ; veteranf
	db MUSIC_ROCKET_ENCOUNTER ; proton
	db MUSIC_ROCKET_ENCOUNTER ; petrel
	db MUSIC_ROCKET_ENCOUNTER ; archer
	db MUSIC_ROCKET_ENCOUNTER ; ariana
;	assert_table_length ARIANA + 1, used to have all of these below commented out. 
	db MUSIC_ROCKET_ENCOUNTER ; giovanni
	db MUSIC_HIKER_ENCOUNTER ; prof_oak
	db MUSIC_HIKER_ENCOUNTER ; prof_elm
	db MUSIC_HIKER_ENCOUNTER ; prof_ivy
	db MUSIC_MYSTICALMAN_ENCOUNTER ; mysticalman
	db MUSIC_HIKER_ENCOUNTER ; karate_king
	db MUSIC_HIKER_ENCOUNTER ; towertycoon
	db MUSIC_JESSIE_JAMES_ENCOUNTER ; jessie&james
	db MUSIC_HIKER_ENCOUNTER ; lorelei
	db MUSIC_SAGE_ENCOUNTER ; agatha
	db MUSIC_HIKER_ENCOUNTER ; steven
	db MUSIC_HIKER_ENCOUNTER ; cynthia
	db MUSIC_HIKER_ENCOUNTER ; inver
	db MUSIC_HIKER_ENCOUNTER ; will ; todo check - encounter music guessed
	db MUSIC_BEAUTY_ENCOUNTER ; karen ; todo check - encounter music guessed
	db MUSIC_LASS_ENCOUNTER ; caitlin ; todo check - encounter music guessed
	db MUSIC_BEAUTY_ENCOUNTER ; mira--facility nomadf 
	db MUSIC_OFFICER_ENCOUNTER ; anabel--facility brigader
	db MUSIC_OFFICER_ENCOUNTER ; darach--facility ninja 
	db MUSIC_KIMONO_ENCOUNTER ; bobesh
	db MUSIC_KIMONO_ENCOUNTER ; blanche
	db MUSIC_HIKER_ENCOUNTER ; barbeau 
	db MUSIC_SAGE_ENCOUNTER ; flannery -- facility sage 
	db MUSIC_LASS_ENCOUNTER ; maylene/kanna 
	db MUSIC_HIKER_ENCOUNTER ; skyla-- facility pkmntrainer hf
	db MUSIC_KIMONO_ENCOUNTER ; valerie--facility bug maniac 
	db MUSIC_HIKER_ENCOUNTER ; kukui--pkmntrainerhf
	db MUSIC_HIKER_ENCOUNTER ; victor--pkmntrainerhm
	db MUSIC_YOUNGSTER_ENCOUNTER ; bill_t--trainee 
	db MUSIC_LASS_ENCOUNTER ; yellow
	db MUSIC_HIKER_ENCOUNTER ; walker
	db MUSIC_OFFICER_ENCOUNTER ; rootabega (same as Hollis) ; todo check - encounter music guessed
	db MUSIC_HIKER_ENCOUNTER ; lawrence
	db MUSIC_KIMONO_ENCOUNTER ; rei
	assert_table_length NUM_TRAINER_CLASSES + 1
