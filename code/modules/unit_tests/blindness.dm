/datum/unit_test/blindness
	abstract_type = /datum/unit_test/blindness

//Dissolving takes the eyes away, and a species without eyes sees via something else, even with the blindness gene.
/datum/unit_test/blindness/dissolve/start()
	var/mob/living/carbon/human/H = allocate(/mob/living/carbon/human)
	H.dna.SetSEState(BLINDBLOCK, TRUE)
	domutcheck(H, null, MUTCHK_FORCED)
	H.Life()
	TEST_ASSERT(H.is_blind() && H.get_impaired_vision_range(), "The gene didn't blind a human.")

	var/spell/targeted/melt/dissolve = allocate(/spell/targeted/melt)
	dissolve.cast(list(H), H)
	H.Life()
	TEST_ASSERT(isskellington(H), "Dissolving didn't make a skeleton.")
	TEST_ASSERT_EQUAL(H.get_impaired_vision_range(), 0, "The skeleton's screen is darkened.")
	TEST_ASSERT(!H.is_blind(), "The skeleton can see, but counts as blind.")

	H.set_species("Human", force_organs = TRUE)
	H.Life()
	TEST_ASSERT(H.is_blind() && H.get_impaired_vision_range(), "The gene didn't blind the skeleton once it was human again.")

//The quantum duck only teleports while nobody can see it.
/datum/unit_test/blindness/skeleton_watches_duck/start()
	var/mob/living/carbon/human/H = allocate(/mob/living/carbon/human)
	H.set_species("Skellington")
	H.Life()
	var/obj/item/weapon/bikehorn/rubberducky/quantum/duck = allocate(/obj/item/weapon/bikehorn/rubberducky/quantum, get_test_turf(1, 0))
	duck.last_teleport = -1 HOURS
	duck.process()
	TEST_ASSERT_EQUAL(duck.last_teleport, -1 HOURS, "The duck teleported in front of a skeleton.")
