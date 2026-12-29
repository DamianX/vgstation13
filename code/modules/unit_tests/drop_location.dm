// Items a mob lets go of while it is inside something: they stay in there if it keeps loose items, otherwise they land on the turf below.

/datum/unit_test/drop_location
	abstract_type = /datum/unit_test/drop_location

/datum/unit_test/drop_location/proc/make_hardsuit_wearer(atom/holder)
	var/mob/living/carbon/human/wearer = allocate(/mob/living/carbon/human)
	var/obj/item/clothing/suit/space/rig/suit = allocate(/obj/item/clothing/suit/space/rig/engineer/elite/test, wearer)
	wearer.equip_to_slot(suit, slot_wear_suit)
	suit.initialize_suit()
	wearer.equip_to_slot(allocate(/obj/item/weapon/tank/oxygen, wearer), slot_s_store)
	TEST_ASSERT(wearer.head == suit.H && wearer.shoes == suit.MB && wearer.gloves == suit.G, "The hardsuit did not deploy its parts.")
	wearer.forceMove(holder)
	return wearer

/datum/unit_test/drop_location/proc/make_fat(mob/living/carbon/human/wearer)
	wearer.overeatduration = 600
	wearer.handle_chemicals_in_body()
	TEST_ASSERT_NULL(wearer.wear_suit, "Becoming fat did not take the hardsuit off.")

/datum/unit_test/drop_location/proc/check_fat_drop(holder_type, stays_inside)
	var/atom/movable/holder = allocate(holder_type)
	var/mob/living/carbon/human/wearer = make_hardsuit_wearer(holder)
	var/obj/item/clothing/suit/space/rig/suit = wearer.wear_suit
	var/obj/item/tank = wearer.s_store
	make_fat(wearer)
	var/atom/expected = stays_inside ? holder : holder.loc
	TEST_ASSERT_EQUAL(suit.loc, expected, "The hardsuit dropped inside [holder_type] is in the wrong place.")
	TEST_ASSERT_EQUAL(tank.loc, expected, "The suit storage tank dropped inside [holder_type] is in the wrong place.")
	for(var/obj/item/part in list(suit.H, suit.G, suit.MB, suit.T))
		TEST_ASSERT_EQUAL(part.loc, suit, "[part] did not go back into the hardsuit dropped inside [holder_type].")

// Upstream issue 25530
/datum/unit_test/drop_location/lands_on_turf/start()
	for(var/holder_type in list(/obj/mecha/combat/gygax, /obj/item/mecha_parts/mecha_equipment/tool/sleeper, /obj/item/mecha_parts/mecha_equipment/tool/jail, /obj/item/mecha_parts/mecha_equipment/tool/ayy/abductor, /obj/machinery/sleeper))
		check_fat_drop(holder_type, FALSE)

/datum/unit_test/drop_location/stays_inside/start()
	for(var/holder_type in list(/obj/structure/closet, /obj/structure/disposalholder, /obj/machinery/atmospherics/unary/cryo_cell))
		check_fat_drop(holder_type, TRUE)

// The new monkey is not the pilot, so the exosuit never empties itself out for it.
/datum/unit_test/drop_location/monkeyized_pilot/start()
	var/obj/mecha/combat/gygax/mech = allocate(/obj/mecha/combat/gygax)
	var/mob/living/carbon/human/pilot = make_hardsuit_wearer(mech)
	mech.occupant = pilot
	var/obj/item/clothing/suit/space/rig/suit = pilot.wear_suit
	allocated += pilot.monkeyize()
	TEST_ASSERT_EQUAL(suit.loc, run_loc_bottom_left, "The hardsuit of a pilot turned into a monkey did not land on the floor.")
	qdel(mech)
	TEST_ASSERT(!QDELETED(suit), "The hardsuit was deleted with the exosuit.")

/datum/unit_test/drop_location/held_item/start()
	var/obj/mecha/combat/gygax/mech = allocate(/obj/mecha/combat/gygax)
	var/mob/living/carbon/human/pilot = allocate(/mob/living/carbon/human)
	var/obj/item/tool/crowbar/crowbar = allocate(/obj/item/tool/crowbar)
	pilot.put_in_hands(crowbar)
	pilot.forceMove(mech)
	pilot.drop_hands()
	TEST_ASSERT_EQUAL(crowbar.loc, run_loc_bottom_left, "A held item dropped in an exosuit did not land on the floor.")

/datum/unit_test/drop_location/carried_nymph/start()
	var/mob/living/carbon/monkey/diona/nymph = allocate(/mob/living/carbon/monkey/diona)
	var/obj/item/clothing/head/hat = allocate(/obj/item/clothing/head/soft)
	nymph.equip_to_slot(hat, slot_head)
	var/obj/item/weapon/holder/diona/holder = allocate(/obj/item/weapon/holder/diona, run_loc_bottom_left, nymph)
	nymph.drop_from_inventory(hat)
	TEST_ASSERT_EQUAL(hat.loc, run_loc_bottom_left, "The hat of a carried nymph did not land on the floor.")
	qdel(holder)
	TEST_ASSERT(!QDELETED(hat), "The nymph's hat was deleted with its holder.")
