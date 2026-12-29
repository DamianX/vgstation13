/datum/unit_test/circus_cannon
	abstract_type = /datum/unit_test/circus_cannon

/datum/unit_test/circus_cannon/proc/fire(mob/living/passenger, falls_in_flight = FALSE)
	var/obj/structure/siege_cannon/cannon = allocate(/obj/structure/siege_cannon)
	cannon.dir = EAST
	cannon.beenClowned = TRUE
	cannon.wFuel = 3 // Flies 6 tiles, which stays inside the test area
	passenger.forceMove(cannon)
	cannon.loadedMob = passenger
	cannon.siegeFire(passenger)
	sleep(2)
	TEST_ASSERT(passenger.throwing, "[passenger.type] was not in flight 2 ticks after being fired")
	if(falls_in_flight)
		passenger.Knockdown(50)
	for(var/i in 1 to 50)
		if(!passenger.throwing)
			break
		sleep(1)
	sleep(2) // The spin stops a tick after the flight does
	TEST_ASSERT(!passenger.throwing, "[passenger.type] never landed")

/datum/unit_test/circus_cannon/proc/check_transform(mob/living/passenger, matrix/expected, when)
	TEST_ASSERT_EQUAL(json_encode(passenger.transform), json_encode(expected), "Wrong transform for [passenger.type] [when]")

/datum/unit_test/circus_cannon/lying_passenger/start()
	var/mob/living/carbon/human/passenger = allocate(/mob/living/carbon/human)
	passenger.rest_action()
	fire(passenger)
	check_transform(passenger, turn(matrix(), 90), "after landing while lying down")
	passenger.rest_action()
	check_transform(passenger, matrix(), "after getting up")

/datum/unit_test/circus_cannon/falls_in_flight/start()
	var/mob/living/carbon/human/passenger = allocate(/mob/living/carbon/human)
	fire(passenger, falls_in_flight = TRUE)
	check_transform(passenger, turn(matrix(), 90), "after falling over in flight")
	passenger.SetKnockdown(0)
	passenger.update_canmove()
	check_transform(passenger, matrix(), "after getting up")

// Nymphs set their transform from scratch when they fall over, instead of turning the one they have.
/datum/unit_test/circus_cannon/nymph_falls_in_flight/start()
	var/mob/living/carbon/monkey/diona/passenger = allocate(/mob/living/carbon/monkey/diona)
	fire(passenger, falls_in_flight = TRUE)
	var/matrix/landed = passenger.transform
	passenger.update_icons()
	check_transform(passenger, landed, "after falling over in flight")

/datum/unit_test/circus_cannon/scaled_passenger/start()
	var/mob/living/simple_animal/mouse/passenger = allocate(/mob/living/simple_animal/mouse)
	passenger.transform = matrix() * 2
	fire(passenger)
	check_transform(passenger, matrix() * 2, "after landing")
