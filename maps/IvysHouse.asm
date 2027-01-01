IvysHouse_MapScriptHeader:
	def_scene_scripts

	def_callbacks

	def_warp_events
	warp_event  2,  7, VALENCIA_ISLAND, 2
	warp_event  3,  7, VALENCIA_ISLAND, 2

	def_coord_events

	def_bg_events

	def_object_events
	object_event  2,  3, SPRITE_BATTLE_GIRL, SPRITEMOVEDATA_STANDING_RIGHT, 0, 0, -1, PAL_NPC_PURPLE, OBJECTTYPE_COMMAND, jumptextfaceplayer, IvysHouseFaithText, -1
	object_event  6,  4, SPRITE_BATTLE_GIRL, SPRITEMOVEDATA_WALK_UP_DOWN, 1, 0, -1, PAL_NPC_PURPLE, OBJECTTYPE_COMMAND, jumptextfaceplayer, IvysHouseCharityText, -1

IvysHouseFaithText:
	text "Faith: My sisters"
	line "and I help out in"
	cont "Prof.Ivy's lab."

	para "We look after lots"
	line "of #mon, but we"
	cont "can't cook at all!"
	done

IvysHouseCharityText:
	text "Charity: Pardon"
	line "the mess!"

	para "Brock used to do"
	line "all our cooking"
	cont "and cleaning."

	para "We triplets are"
	line "hopeless without"
	cont "him…"
	done
