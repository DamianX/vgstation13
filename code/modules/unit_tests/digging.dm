// Digging floors for sand

/datum/unit_test/desert_digging
	abstract_type = /datum/unit_test/desert_digging
	var/list/deserts = list(
		/turf/unsimulated/floor/planetary/desert,
		/turf/unsimulated/floor/planetary/xeno/desert,
		/turf/unsimulated/floor/planetary/xeno/desert/white,
	)

/datum/unit_test/desert_digging/proc/sand_on(turf/T)
	. = 0
	for(var/obj/item/stack/ore/glass/sand in T)
		. += sand.amount

// A desert tile gives sand once, then shows a hole and gives no more
/datum/unit_test/desert_digging/by_hand/start()
	var/mob/living/carbon/human/digger = allocate(/mob/living/carbon/human)
	var/obj/item/weapon/pickaxe/pickaxe = allocate(/obj/item/weapon/pickaxe)
	var/obj/item/weapon/pickaxe/shovel/shovel = allocate(/obj/item/weapon/pickaxe/shovel)
	pickaxe.toolspeed = 0
	shovel.toolspeed = 0
	for(var/desert in deserts)
		var/turf/T = get_test_turf(1, 0)
		T.ChangeTurf(desert)
		T = get_test_turf(1, 0)
		T.attackby(pickaxe, digger)
		TEST_ASSERT_EQUAL(sand_on(T), 0, "[desert] gave sand to a pickaxe, which can't dig soil.")
		T.attackby(shovel, digger)
		TEST_ASSERT_EQUAL(sand_on(T), 5, "[desert] gave the wrong amount of sand when dug.")
		TEST_ASSERT_EQUAL(T.icon_state, "[T.base_icon_state]_dug", "[desert] doesn't look dug.")
		TEST_ASSERT(T.icon_state in icon_states(T.icon), "[desert] has no dug sprite.")
		T.attackby(shovel, digger)
		TEST_ASSERT_EQUAL(sand_on(T), 5, "[desert] gave sand twice.")
		for(var/obj/item/stack/ore/glass/sand in T)
			qdel(sand)

// An exosuit's drill digs the desert in front of it, and leaves the other floors there alone
/datum/unit_test/desert_digging/by_exosuit/start()
	var/turf/centre = get_test_centre()
	for(var/desert in deserts)
		var/turf/T = get_step(centre, WEST)
		T.ChangeTurf(desert)
		T = get_step(centre, WEST)
		var/turf/basin = get_step(centre, NORTHWEST)
		basin.ChangeTurf(/turf/unsimulated/floor/planetary/dry_basin)
		basin = get_step(centre, NORTHWEST)
		var/obj/mecha/working/ripley/mech = allocate(/obj/mecha/working/ripley, centre)
		mech.dir = WEST
		var/obj/item/mecha_parts/mecha_equipment/tool/drill/drill = allocate(/obj/item/mecha_parts/mecha_equipment/tool/drill, mech)
		drill.attach(mech)
		drill.equip_cooldown = 2
		for(var/i in 1 to 2)
			mech.equipment_cooldowns.Cut()
			drill.set_ready_state(1)
			drill.action(T)
			sleep(5)
			TEST_ASSERT_EQUAL(sand_on(T), 5, "[desert] had the wrong amount of sand on it after being drilled [i] time\s.")
		TEST_ASSERT_EQUAL(sand_on(basin), 0, "Drilling [desert] dug the dry basin next to it.")
		for(var/obj/item/stack/ore/glass/sand in T)
			qdel(sand)
		qdel(mech)
