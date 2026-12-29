/datum/unit_test/blood
	abstract_type = /datum/unit_test/blood

/// Blood is safe to receive when it has no antigen (A, B or Rh) that the receiver lacks.
/datum/unit_test/blood/compatibility_table/start()
	var/list/compatible_donors = list(
		"O-" = list("O-"),
		"O+" = list("O-", "O+"),
		"A-" = list("O-", "A-"),
		"A+" = list("O-", "O+", "A-", "A+"),
		"B-" = list("O-", "B-"),
		"B+" = list("O-", "O+", "B-", "B+"),
		"AB-" = list("O-", "A-", "B-", "AB-"),
		"AB+" = list("O-", "O+", "A-", "A+", "B-", "B+", "AB-", "AB+"),
	)
	for(var/receiver in compatible_donors)
		for(var/donor in compatible_donors)
			var/expected = !(donor in compatible_donors[receiver])
			TEST_ASSERT_EQUAL(!!blood_incompatible(donor, receiver), expected, "Wrong compatibility for [donor] blood given to somebody with [receiver].")

/// The vessel of a new body is filled before the body gets its DNA. Clones used to keep blood without a type or DNA,
/// which took the type of the first transfusion and rejected the others.
/datum/unit_test/blood/clone_has_its_own_blood/start()
	var/mob/living/carbon/human/original = allocate(/mob/living/carbon/human)
	original.dna.b_type = "AB+"
	var/mob/living/carbon/human/clone = make_clone(original)
	var/datum/reagent/blood/blood = get_blood(clone.vessel)
	TEST_ASSERT_EQUAL(blood.data["blood_type"], "AB+", "The blood of a clone has the wrong type.")
	TEST_ASSERT_EQUAL(blood.data["blood_DNA"], original.dna.unique_enzymes, "The blood of a clone has the wrong DNA.")
	TEST_ASSERT_EQUAL(transfuse(clone, "O-"), 10, "A clone with AB+ did not gain O- blood.")
	TEST_ASSERT_EQUAL(transfuse(clone, "B+"), 10, "A clone with AB+ did not gain B+ blood after a transfusion of O-.")
	TEST_ASSERT_EQUAL(clone.reagents.get_reagent_amount(TOXIN), 0, "Compatible blood poisoned a clone with AB+.")

	original.dna.b_type = "O-"
	clone = make_clone(original)
	TEST_ASSERT_EQUAL(transfuse(clone, "A+"), 0, "A clone with O- gained A+ blood.")
	TEST_ASSERT_EQUAL(clone.reagents.get_reagent_amount(TOXIN), 5, "A+ blood did not poison a clone with O-.")

/// Clones somebody and takes some blood from the clone, so there is room for more.
/datum/unit_test/blood/proc/make_clone(mob/living/carbon/human/original)
	var/obj/machinery/cloning/clonepod/pod = allocate(/obj/machinery/cloning/clonepod)
	var/datum/mind/clone_mind = new /datum/mind // Not allocate()d: minds must never be deleted
	var/mob/living/carbon/human/clone = pod.growtwin(original, clone_mind)
	allocated += clone // Made by the pod
	pod.occupants -= clone
	clone.forceMove(run_loc_bottom_left)
	clone.vessel.remove_reagent(BLOOD, 100)
	return clone

/// Gives 10 units of blood and returns how much of it reached the vessel.
/datum/unit_test/blood/proc/transfuse(mob/living/carbon/human/receiver, blood_type)
	var/obj/item/weapon/reagent_containers/blood/empty/pack = allocate(/obj/item/weapon/reagent_containers/blood/empty)
	pack.reagents.add_reagent(BLOOD, 10, list("blood_type" = blood_type))
	var/before = receiver.vessel.get_reagent_amount(BLOOD)
	pack.reagents.trans_to(receiver, 10)
	return receiver.vessel.get_reagent_amount(BLOOD) - before
