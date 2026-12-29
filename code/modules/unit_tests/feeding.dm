// Beakers fed humans and corgis on help intent, but splashed everything on a monkey.
/datum/unit_test/feed_monkey_from_beaker/start()
	var/mob/living/carbon/human/feeder = allocate(/mob/living/carbon/human)
	var/mob/living/carbon/monkey/monkey = allocate(/mob/living/carbon/monkey)
	monkey.SetParalysis(100) // Wandering off would interrupt the feeding
	var/obj/item/weapon/reagent_containers/glass/beaker/beaker = allocate(/obj/item/weapon/reagent_containers/glass/beaker)
	beaker.reagents.add_reagent(SUGAR, 50)
	feeder.put_in_hands(beaker)
	feeder.a_intent = I_HELP

	feeder.ClickOn(monkey)
	sleep(1 SECONDS) // The reagents are moved half a second after the gulp

	TEST_ASSERT_EQUAL(beaker.reagents.total_volume, 50 - beaker.amount_per_imbibe, "Feeding a monkey didn't take one gulp from the beaker.")
	TEST_ASSERT(monkey.reagents.has_reagent(SUGAR), "The monkey didn't swallow anything.")
