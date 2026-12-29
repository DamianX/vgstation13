// With an organic and a mechanical organ damaged in the same chest, each could only be repaired after the one listed first
/datum/unit_test/organ_repair_surgery/start()
	allocate(/obj/machinery/optable)
	var/mob/living/carbon/human/H = allocate(/mob/living/carbon/human)
	H.Paralyse(100)
	H.lying = TRUE
	var/mob/living/carbon/human/U = allocate(/mob/living/carbon/human)
	U.zone_sel = allocate(/obj/abstract/screen/zone_sel)
	U.zone_sel.selecting = LIMB_CHEST
	U.a_intent = I_HELP
	var/obj/item/stack/medical/advanced/bruise_pack/kit = allocate(/obj/item/stack/medical/advanced/bruise_pack)
	var/obj/item/stack/nanopaste/paste = allocate(/obj/item/stack/nanopaste)
	kit.toolspeed = 0
	paste.toolspeed = 0

	var/datum/organ/external/chest = H.get_organ(LIMB_CHEST)
	chest.open = 3
	var/datum/organ/internal/heart = H.internal_organs_by_name["heart"]
	var/datum/organ/internal/lungs = H.internal_organs_by_name["lungs"]
	for(var/datum/organ/internal/mechanical in list(heart, lungs))
		var/datum/organ/internal/organic = mechanical == heart ? lungs : heart
		mechanical.robotic = 2
		organic.robotic = 0
		for(var/obj/item/tool in list(kit, paste))
			var/datum/organ/internal/repaired = tool == kit ? organic : mechanical
			var/datum/organ/internal/other = tool == kit ? mechanical : organic
			mechanical.damage = 10
			organic.damage = 10
			U.put_in_active_hand(tool)
			do_surgery(H, U, tool, SURGERY_SUCCESS_ALWAYS)
			TEST_ASSERT_EQUAL(repaired.damage, 0, "\the [tool] did not repair the [repaired.name] while the [other.name] was damaged too")
			TEST_ASSERT_EQUAL(other.damage, 10, "\the [tool] changed the damage of the [other.name]")
			do_surgery(H, U, tool, SURGERY_SUCCESS_ALWAYS)
			TEST_ASSERT_EQUAL(other.damage, 10, "\the [tool] changed the damage of the [other.name] when nothing else was damaged")
			U.drop_item(tool, U.loc)
