// Whoever sits in a chair or vehicle can drive it on the floor, but not out of a disposal pipe, chute or locker it's in.
/datum/unit_test/chair_in_container/start()
	var/turf/start = get_test_centre()
	for(var/chair_type in list(/obj/structure/bed/chair/office/dark, /obj/structure/bed/chair/vehicle/clowncart, /obj/structure/bed/chair/vehicle/wheelchair/motorized))
		var/obj/structure/bed/chair/chair = allocate(chair_type, start)
		var/mob/living/carbon/human/rider = allocate(/mob/living/carbon/human, start)
		chair.lock_atom(rider, chair.mob_lock_type)
		if(istype(chair, /obj/structure/bed/chair/vehicle/clowncart))
			var/obj/structure/bed/chair/vehicle/clowncart/cart = chair
			cart.activated = 1

		for(var/container_type in list(/obj/structure/disposalholder, /obj/machinery/disposal/deliveryChute, /obj/structure/closet))
			var/atom/movable/container = allocate(container_type, start)
			chair.forceMove(container)
			rider.locked_to.relaymove(rider, chair.dir)
			TEST_ASSERT_EQUAL(chair.loc, container, "[chair_type] was driven out of [container_type]")
			chair.Move(get_step(start, WEST), WEST) // As the recoil of the rider's gun does
			TEST_ASSERT_EQUAL(chair.loc, container, "[chair_type] was pushed out of [container_type]")
			chair.forceMove(start)
			qdel(container)

		rider.locked_to.relaymove(rider, chair.dir)
		TEST_ASSERT_EQUAL(chair.loc, get_step(start, chair.dir), "[chair_type] couldn't be driven on the floor")
		TEST_ASSERT_EQUAL(rider.loc, chair.loc, "the rider was left behind by [chair_type]")
		qdel(rider)
		qdel(chair)
