// A running accelerator shuts down when forceMove() takes a piece or the control computer away, as carts and teleporters do.
// It keeps firing if all of it moves together, as on a shuttle.
/datum/unit_test/accelerator_moved_parts/start()
	var/obj/machinery/particle_accelerator/control_box/computer = allocate(/obj/machinery/particle_accelerator/control_box, get_test_turf(4, 3))
	var/obj/structure/particle_accelerator/particle_emitter/center/emitter = allocate(/obj/structure/particle_accelerator/particle_emitter/center, get_test_turf(3, 5))
	var/list/pieces = list(
		computer,
		emitter,
		allocate(/obj/structure/particle_accelerator/fuel_chamber, get_test_turf(3, 3)),
		allocate(/obj/structure/particle_accelerator/end_cap, get_test_turf(3, 2)),
		allocate(/obj/structure/particle_accelerator/power_box, get_test_turf(3, 4)),
		allocate(/obj/structure/particle_accelerator/particle_emitter/left, get_test_turf(4, 5)),
		allocate(/obj/structure/particle_accelerator/particle_emitter/right, get_test_turf(2, 5))
	)
	var/mob/living/carbon/human/engineer = allocate(/mob/living/carbon/human, get_test_turf(6, 3))
	var/list/tools = list(allocate(/obj/item/tool/wrench), allocate(/obj/item/stack/cable_coil), allocate(/obj/item/tool/screwdriver))
	for(var/obj/piece in pieces)
		piece.dir = NORTH
		for(var/obj/item/tool in tools)
			piece.attackby(tool, engineer)

	computer.part_scan()
	turn_on(computer, engineer)
	for(var/obj/piece in pieces)
		piece.forceMove(get_step(piece, EAST))
	TEST_ASSERT(fires(computer, emitter), "the accelerator stopped firing when all of it was moved together")

	for(var/obj/piece in pieces)
		var/turf/place = piece.loc
		piece.forceMove(get_test_turf(0, 7))
		TEST_ASSERT(!fires(computer, emitter), "the accelerator fired with its [piece.type] moved away")
		TEST_ASSERT(!computer.active, "the accelerator stayed on with its [piece.type] moved away")
		TEST_ASSERT(!computer.assembled, "the computer did not notice that its [piece.type] was moved away")
		piece.forceMove(place)
		TEST_ASSERT(computer.part_scan(), "the computer did not find its [piece.type] again once it was put back")
		turn_on(computer, engineer)
		TEST_ASSERT(fires(computer, emitter), "the accelerator did not fire again once its [piece.type] was put back")

/datum/unit_test/accelerator_moved_parts/proc/turn_on(obj/machinery/particle_accelerator/control_box/computer, mob/user)
	usr = user
	computer.toggle_power()
	usr = null

/datum/unit_test/accelerator_moved_parts/proc/fires(obj/machinery/particle_accelerator/control_box/computer, obj/structure/particle_accelerator/particle_emitter/emitter)
	emitter.last_shot = -emitter.fire_delay
	computer.process()
	return emitter.last_shot >= 0
