// An assembly on the control computer's wires works with the panel closed, and without a user behind the pulse, like a timer's.
/datum/unit_test/particle_accelerator_assembly/start()
	var/obj/machinery/particle_accelerator/control_box/computer = allocate(/obj/machinery/particle_accelerator/control_box, get_test_turf(4, 3))
	var/obj/structure/particle_accelerator/particle_emitter/center/emitter = allocate(/obj/structure/particle_accelerator/particle_emitter/center, get_test_turf(3, 5))
	var/list/parts = list(
		computer,
		emitter,
		allocate(/obj/structure/particle_accelerator/fuel_chamber, get_test_turf(3, 3)),
		allocate(/obj/structure/particle_accelerator/end_cap, get_test_turf(3, 2)),
		allocate(/obj/structure/particle_accelerator/power_box, get_test_turf(3, 4)),
		allocate(/obj/structure/particle_accelerator/particle_emitter/left, get_test_turf(4, 5)),
		allocate(/obj/structure/particle_accelerator/particle_emitter/right, get_test_turf(2, 5))
	)
	var/mob/living/carbon/human/engineer = allocate(/mob/living/carbon/human, get_test_turf(5, 3))
	var/obj/item/tool/screwdriver/screwdriver = allocate(/obj/item/tool/screwdriver)
	var/list/tools = list(allocate(/obj/item/tool/wrench), allocate(/obj/item/stack/cable_coil), screwdriver)
	for(var/obj/part in parts)
		part.dir = NORTH
		for(var/obj/item/tool in tools)
			part.attackby(tool, engineer)
	computer.part_scan()
	TEST_ASSERT(computer.assembled, "the computer did not find the parts")

	computer.attackby(screwdriver, engineer)
	var/obj/item/device/assembly/signaler/power_signaler = allocate(/obj/item/device/assembly/signaler)
	var/obj/item/device/assembly/signaler/strength_signaler = allocate(/obj/item/device/assembly/signaler)
	computer.wires.Attach(computer.wires.GetColour(PARTICLE_TOGGLE_WIRE), power_signaler)
	computer.wires.Attach(computer.wires.GetColour(PARTICLE_STRENGTH_WIRE), strength_signaler)
	computer.attackby(screwdriver, engineer)
	TEST_ASSERT(computer.assembled, "closing the computer's panel lost the parts")

	usr = null
	power_signaler.pulse()
	TEST_ASSERT(computer.active, "a pulse of the toggle wire did not turn the accelerator on")
	TEST_ASSERT(emitter.powered, "the emitter stayed off when the accelerator was turned on")
	strength_signaler.pulse()
	TEST_ASSERT_EQUAL(emitter.strength, 1, "strength of the emitter after a pulse of the strength wire")
	TEST_ASSERT_EQUAL(computer.icon_state, "control_boxp1", "icon of the running computer")
	power_signaler.pulse()
	TEST_ASSERT(!computer.active, "a second pulse of the toggle wire did not turn the accelerator off")
	TEST_ASSERT(!emitter.powered, "the emitter stayed on when the accelerator was turned off")
	TEST_ASSERT_EQUAL(computer.icon_state, "control_boxp", "icon of the computer after turning it off")
