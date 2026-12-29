/datum/unit_test/vision_effects
	abstract_type = /datum/unit_test/vision_effects

//Taking mesons away from a mob nobody is connected to still has to undo what putting them on did.
/datum/unit_test/vision_effects/meson_removal_without_client/start()
	var/mob/living/carbon/human/test_human = allocate(/mob/living/carbon/human)
	var/datum/visioneffect/meson/mesons = allocate(/datum/visioneffect/meson)
	test_human.apply_hud(mesons)
	//What on_apply() leaves behind when a client is attached.
	meson_wearers += test_human
	test_human.seedarkness = FALSE

	test_human.remove_hud(mesons)

	if(test_human in meson_wearers)
		meson_wearers -= test_human
		TEST_FAIL("Removing mesons from a mob without a client left it in the list of meson wearers.")
	TEST_ASSERT_EQUAL(test_human.seedarkness, TRUE, "Removing mesons from a mob without a client left it unable to see darkness.")

//A human's mesons and thermals have to light up the dark for them, and stop doing so once they're off.
/datum/unit_test/vision_effects/human_huds_light_up_the_dark/start()
	var/mob/living/carbon/human/test_human = allocate(/mob/living/carbon/human)
	test_human.dark_plane = allocate(/obj/abstract/screen/plane/dark) //Login() makes it, and nobody is connected.
	for(var/hud_type in list(/datum/visioneffect/meson, /datum/visioneffect/thermal))
		var/datum/visioneffect/hud = allocate(hud_type)
		test_human.apply_hud(hud)
		test_human.update_perception()
		TEST_ASSERT_EQUAL(test_human.dark_plane.alpha, 255, "[hud_type] left the dark dark for a human.")

		test_human.remove_hud(hud)
		test_human.update_perception()
		TEST_ASSERT_EQUAL(test_human.dark_plane.alpha, initial(test_human.dark_plane.alpha), "Turning off [hud_type] left the dark lit for a human.")

//A cyborg's mesons and thermals have to light up the dark for it, and stop doing so once they're off.
/datum/unit_test/vision_effects/robot_sensors_light_up_the_dark/start()
	var/mob/living/silicon/robot/mommi/nt/robot = allocate(/mob/living/silicon/robot/mommi/nt)
	robot.dark_plane = allocate(/obj/abstract/screen/plane/dark) //Login() makes it, and nobody is connected.
	for(var/hud_type in list(/datum/visioneffect/meson, /datum/visioneffect/thermal))
		robot.apply_sensor_hud(hud_type)
		TEST_ASSERT_EQUAL(robot.dark_plane.alpha, 255, "[hud_type] left the dark dark for a cyborg.")

		robot.unequip_sight()
		TEST_ASSERT_EQUAL(robot.dark_plane.alpha, initial(robot.dark_plane.alpha), "Turning off [hud_type] left the dark lit for a cyborg.")

//A pAI's meson software has to light up the dark for it, and stop doing so once it's off.
/datum/unit_test/vision_effects/pai_mesons_light_up_the_dark/start()
	var/obj/item/device/paicard/card = allocate(/obj/item/device/paicard, get_test_centre())
	var/mob/living/silicon/pai/pai = allocate(/mob/living/silicon/pai, card)
	card.setPersonality(pai)
	pai.dark_plane = allocate(/obj/abstract/screen/plane/dark) //Login() makes it, and nobody is connected.
	pai.software |= SOFT_ME

	usr = pai
	pai.Topic("", list("software" = SOFT_ME, "sub" = "0", "toggle" = "1"))
	usr = null
	TEST_ASSERT(pai.mesons, "The pAI could not turn its mesons on.")
	TEST_ASSERT_EQUAL(pai.dark_plane.alpha, 255, "pAI mesons left the dark dark.")

	usr = pai
	pai.Topic("", list("software" = SOFT_ME, "sub" = "0", "toggle" = "1"))
	usr = null
	TEST_ASSERT(!pai.mesons, "The pAI could not turn its mesons off.")
	TEST_ASSERT_EQUAL(pai.dark_plane.alpha, initial(pai.dark_plane.alpha), "Turning off pAI mesons left the dark lit.")

//Nobody is connected to a test mob, so this stands in for its client's view.
/mob/living/carbon/human/unit_test_zoomed
	var/view_range = 7

/mob/living/carbon/human/unit_test_zoomed/get_view_range()
	return view_range

/datum/unit_test/vision_effects/proc/count_covered_tiles(var/obj/abstract/screen/fullscreen/screen)
	var/matrix/scale = matrix(screen.transform)
	return round(scale.a * 15, 0.01)

//Overlays drawn for a 15x15 view have to cover a bigger one too, whichever came first.
/datum/unit_test/vision_effects/fullscreens_fit_the_view/start()
	var/mob/living/carbon/human/unit_test_zoomed/zoomed = allocate(/mob/living/carbon/human/unit_test_zoomed)
	var/obj/abstract/screen/fullscreen/brute = zoomed.overlay_fullscreen("brute", /obj/abstract/screen/fullscreen/brute, 4)
	TEST_ASSERT_EQUAL(count_covered_tiles(brute), 15, "Wrong size in the default view.")

	zoomed.view_range = 9
	zoomed.resize_fullscreens()
	TEST_ASSERT_EQUAL(count_covered_tiles(brute), 19, "The overlay didn't grow with the view.")
	var/obj/abstract/screen/fullscreen/oxy = zoomed.overlay_fullscreen("oxy", /obj/abstract/screen/fullscreen/oxy, 4)
	TEST_ASSERT_EQUAL(count_covered_tiles(oxy), 19, "An overlay added in a bigger view didn't cover it.")

	zoomed.view_range = 7
	zoomed.resize_fullscreens()
	TEST_ASSERT_EQUAL(count_covered_tiles(brute), 15, "The overlay didn't shrink back.")
	TEST_ASSERT_EQUAL(count_covered_tiles(oxy), 15, "The overlay added in a bigger view didn't shrink back.")

//Blindness has to cover the whole view, and must not cover any of it for those who can see.
/datum/unit_test/vision_effects/blindness_fits_the_view/start()
	var/mob/living/carbon/human/unit_test_zoomed/zoomed = allocate(/mob/living/carbon/human/unit_test_zoomed)
	zoomed.view_range = 9
	var/obj/abstract/screen/fullscreen/blindness = zoomed.overlay_fullscreen("impaired_crit", /obj/abstract/screen/fullscreen/impaired_crit)
	TEST_ASSERT_EQUAL(count_covered_tiles(blindness), 600, "The blindness overlay has to start out of view.")

	zoomed.eye_blind = 100
	for(var/range in list(7, 9, 11, 14))
		zoomed.view_range = range
		zoomed.enable_nearsightedness(zoomed.get_impaired_vision_range(), FALSE)
		for(var/category in list("impaired_crit", "impaired_crit_alt"))
			TEST_ASSERT_EQUAL(count_covered_tiles(zoomed.screens[category]), 1 + 2 * range, "[category] doesn't fit a view range of [range].")

	zoomed.view_range = 7
	zoomed.resize_fullscreens()
	TEST_ASSERT_EQUAL(count_covered_tiles(blindness), 15, "Blindness didn't shrink back with the view.")
