// Moving a cryo cell, like a shuttle does, must not lose track of who's in it. See issue 39501.
/datum/unit_test/cryo_cell_move/start()
	var/obj/machinery/atmospherics/unary/portables_connector/pipe = allocate(/obj/machinery/atmospherics/unary/portables_connector, get_test_turf(2, 1))
	pipe.dir = NORTH
	pipe.initialize_directions = NORTH
	var/obj/machinery/atmospherics/unary/cryo_cell/cell = allocate(/obj/machinery/atmospherics/unary/cryo_cell, get_test_turf(2, 2))
	var/mob/living/carbon/human/doctor = allocate(/mob/living/carbon/human, get_test_turf(1, 2))
	var/mob/living/carbon/human/patient = allocate(/mob/living/carbon/human, get_test_turf(2, 3))
	cell.MouseDropTo(patient, doctor)
	check_inside(cell, patient, "being put in")

	cell.forceMove(get_test_turf(6, 5))
	check_inside(cell, patient, "the cell moved")
	cell.change_dir(WEST)
	check_inside(cell, patient, "the cell turned")

	// Ejecting someone cold takes 4 seconds. If the cell moves meanwhile, they come out where it is now.
	patient.bodytemperature = T0C
	cell.go_out()
	cell.forceMove(get_test_turf(2, 6))
	check_inside(cell, patient, "the cell moved while ejecting")
	sleep(5 SECONDS)
	TEST_ASSERT(isturf(patient.loc), "The patient is in [patient.loc] after being ejected")
	TEST_ASSERT(patient.Adjacent(cell), "The patient came out at [patient.x],[patient.y], and the cell is at [cell.x],[cell.y]")
	TEST_ASSERT_NULL(patient.locked_to, "The patient is still locked to the cell after being ejected")

/datum/unit_test/cryo_cell_move/proc/check_inside(obj/machinery/atmospherics/unary/cryo_cell/cell, mob/patient, when)
	if(cell.occupant != patient)
		TEST_FAIL("After [when], the cell's occupant is [cell.occupant || "nobody"]")
	if(patient.loc != cell)
		TEST_FAIL("After [when], the patient is in [patient.loc || "nowhere"]")
