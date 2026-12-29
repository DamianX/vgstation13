// A line with a station at each end, and a pod that rode to the west one
/datum/unit_test/transit_tube_launch
	abstract_type = /datum/unit_test/transit_tube_launch
	var/reverse_launch
	var/obj/structure/transit_tube/station/west_station
	var/obj/structure/transit_tube/station/east_station
	var/obj/structure/transit_tube_pod/pod

/datum/unit_test/transit_tube_launch/start()
	west_station = add_station(3)
	var/obj/structure/transit_tube/tube = allocate(/obj/structure/transit_tube, get_test_turf(4, 4))
	east_station = add_station(5)
	pod = allocate(/obj/structure/transit_tube_pod, tube.loc)
	pod.dir = WEST // It sets off by itself
	sleep(3 SECONDS)
	TEST_ASSERT_EQUAL(pod.loc, west_station.loc, "The pod didn't ride to the west station.")

	launch(WEST)
	TEST_ASSERT_EQUAL(pod.loc, west_station.loc, "The pod moved when launched towards the end of the line.")
	launch(EAST)
	TEST_ASSERT_EQUAL(pod.loc, east_station.loc, "The pod didn't go to the other station.")

/datum/unit_test/transit_tube_launch/proc/add_station(dx)
	var/obj/structure/transit_tube/station/station = allocate(/obj/structure/transit_tube/station, get_test_turf(dx, 4))
	station.reverse_launch = reverse_launch
	processing_objects -= station // No automatic launches
	return station

/datum/unit_test/transit_tube_launch/proc/launch(direction)
	west_station.launch_cooldown = 0
	west_station.launch_pod_towards(pod, direction)
	sleep(3 SECONDS)

/datum/unit_test/transit_tube_launch/plain
	reverse_launch = FALSE

/datum/unit_test/transit_tube_launch/reversing
	reverse_launch = TRUE
