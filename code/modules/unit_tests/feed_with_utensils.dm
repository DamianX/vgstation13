// A patient on an operating table can be fed on help intent, and an empty utensil is still taken for surgery
/datum/unit_test/feed_patient_with_utensils/start()
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human)
	allocate(/obj/machinery/optable)
	patient.lying = TRUE
	var/list/utensils = list()
	for(var/utensil_type in list(/obj/item/weapon/kitchen/utensil/fork, /obj/item/weapon/kitchen/utensil/spoon, /obj/item/weapon/kitchen/utensil/spork))
		var/mob/living/carbon/human/feeder = allocate(/mob/living/carbon/human)
		feeder.zone_sel = allocate(/obj/abstract/screen/zone_sel)
		feeder.zone_sel.selecting = TARGET_MOUTH
		feeder.a_intent = I_HELP
		var/obj/item/weapon/kitchen/utensil/utensil = allocate(utensil_type)
		feeder.put_in_active_hand(utensil)
		TEST_ASSERT(can_operate(patient, feeder, utensil), "The patient isn't ready for surgery.")
		patient.attackby(utensil, feeder)
		TEST_ASSERT_EQUAL(patient.getBruteLoss(), 0, "An empty [utensil.name] hurt the patient on help intent.")
		// Omelettes can be eaten with a fork or a spork, soup with a spoon
		var/food_type = istype(utensil, /obj/item/weapon/kitchen/utensil/spoon) ? /obj/item/weapon/reagent_containers/food/snacks/meatballsoup : /obj/item/weapon/reagent_containers/food/snacks/omelette
		var/obj/item/weapon/reagent_containers/food/snacks/food = allocate(food_type)
		food.attackby(utensil, feeder)
		TEST_ASSERT(utensil.loaded_food, "The [utensil.name] didn't take any food.")
		utensils += utensil
		spawn()
			patient.attackby(utensil, feeder)
	sleep(4 SECONDS) // Feeding someone else takes 3 seconds
	for(var/obj/item/weapon/kitchen/utensil/utensil in utensils)
		TEST_ASSERT(!utensil.loaded_food, "The patient wasn't fed with the [utensil.name].")
