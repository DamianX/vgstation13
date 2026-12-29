/datum/unit_test/door_timestop/start()
	var/obj/machinery/door/airlock/door = allocate(/obj/machinery/door/airlock)
	door.normalspeed = FALSE // Closes after 2 seconds
	door.open()
	TEST_ASSERT(!door.density, "The airlock didn't open.")
	door.timestopped = TRUE
	sleep(4 SECONDS)
	TEST_ASSERT(!door.density, "The airlock closed by itself in stopped time.")
	door.timestopped = FALSE
	sleep(2 SECONDS)
	TEST_ASSERT(door.density, "The airlock stayed open after time resumed.")
