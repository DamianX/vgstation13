// Ore smelts as soon as the forge reaches its melting point, and none of it is left in the forge afterwards.
// Logs heat the forge to exactly the melting point of iron, and planks to exactly that of gold.
/datum/unit_test/forge_smelting/start()
	smelt(/obj/item/weapon/grown/log, /obj/item/stack/ore/iron, 1, /obj/item/stack/sheet/metal)
	smelt(/obj/item/weapon/grown/log, /obj/item/stack/ore/iron, 5, /obj/item/stack/sheet/metal)
	smelt(/obj/item/stack/sheet/wood, /obj/item/stack/ore/gold, 5, /obj/item/stack/sheet/mineral/gold)
	smelt(/obj/item/stack/sheet/wood, /obj/item/stack/ore/silver, 1, /obj/item/stack/sheet/mineral/silver)
	smelt(/obj/item/stack/sheet/wood, /obj/item/stack/ore/iron, 5, null) // Not hot enough

/datum/unit_test/forge_smelting/proc/smelt(var/fuel_type, var/ore_type, var/amount, var/sheet_type)
	var/turf/forge_turf = get_test_centre()
	var/mob/living/carbon/human/smith = allocate(/mob/living/carbon/human)
	var/obj/structure/forge/forge = allocate(/obj/structure/forge, forge_turf)
	var/obj/item/fuel = allocate(fuel_type)
	smith.put_in_hands(fuel)
	forge.attackby(fuel, smith)
	var/obj/item/stack/ore/ore = allocate(ore_type, run_loc_bottom_left, amount)
	smith.put_in_hands(ore)
	forge.attackby(ore, smith)
	TEST_ASSERT_EQUAL(forge.heating, ore, "[ore_type] didn't go into the forge.")

	forge.toggle_lit()
	forge.process()
	var/result = "[amount] [ore_type] in a forge fuelled with [fuel_type]"
	if(sheet_type)
		var/obj/item/stack/sheet/sheets = locate(sheet_type) in forge_turf
		TEST_ASSERT_EQUAL(sheets?.amount, amount, "Wrong number of sheets from [result].")
		TEST_ASSERT_NULL(forge.heating, "The used up ore is still in the forge after smelting [result].")
		qdel(sheets)
	else
		TEST_ASSERT_EQUAL(forge.heating, ore, "The forge wasn't hot enough, but it used up [result].")
		TEST_ASSERT_EQUAL(ore.amount, amount, "The forge wasn't hot enough, but it used some of [result].")
	qdel(forge)
