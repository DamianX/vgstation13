// A pocket satellite unfolded over the edge of an asteroid holds its air: airless asteroid floor becomes part of
// the satellite, and solid rock and other kinds of floor stay as they are.

/datum/unit_test/pocket_satellite
	uses_test_area = FALSE

/datum/unit_test/pocket_satellite/start()
	var/datum/virtual_z/vz = map.addVLevel(30)
	var/turf/centre = locate(vz.x_min + 15, vz.y_min + 15, vz.z())
	var/turf/station_wall = locate(centre.x - 7, centre.y + 1, centre.z)
	station_wall.ChangeTurf(/turf/simulated/wall/r_wall)
	// Strips of rock, mined out rock and Roidstation's simulated kind of it, all across the satellite's east side
	for(var/turf/T in range(9, centre))
		if(T.x < centre.x + 3)
			continue
		if(T.y > centre.y + 2)
			T.ChangeTurf(/turf/unsimulated/mineral)
		else if(T.y > centre.y - 2)
			T.ChangeTurf(/turf/unsimulated/floor/asteroid)
		else
			T.ChangeTurf(/turf/simulated/floor/asteroid)
	// The cave generator leaves the tile it starts from like this when it is next to space
	var/turf/cave = locate(centre.x + 3, centre.y, centre.z)
	cave.ChangeTurf(/turf/unsimulated/floor/asteroid/cave)
	TEST_ASSERT_EQUAL(cave.type, /turf/unsimulated/floor/asteroid/cave, "The cave floor needed for this test turned into something else.")
	// In the satellite's hull, with rock all around it so that it can't let the air out
	var/turf/other_floor = locate(centre.x + 4, centre.y + 5, centre.z)
	other_floor.ChangeTurf(/turf/unsimulated/floor/asteroid/plating)

	var/obj/item/weapon/grenade/station/satellite = new(centre)
	satellite.prime()

	var/list/room = circlerangeturfs(centre, 7)
	for(var/turf/simulated/T in room)
		T.update_air_properties()

	var/turf/simulated/floor/floor = centre
	TEST_ASSERT(istype(floor) && floor.zone, "The satellite did not unfold")
	for(var/connection_edge/unsimulated/edge in floor.zone.edges)
		TEST_FAIL("The satellite's air leaks into [edge.B.type]")
	for(var/connection_edge/zone/edge in floor.zone.edges)
		TEST_FAIL("The satellite's air leaks into a zone outside it")
	var/problem = describe_unbreathable_air(floor.zone.air)
	if(problem)
		TEST_FAIL("The satellite's air is bad: [problem]")
	TEST_ASSERT(abs(floor.zone.air.return_pressure() - ONE_ATMOSPHERE) < 1, "The satellite unfolds with [floor.zone.air.return_pressure()] kPa of air")

	var/turf/rock = locate(centre.x + 4, centre.y + 4, centre.z)
	TEST_ASSERT_EQUAL(rock.type, /turf/unsimulated/mineral, "The satellite built over solid rock.")
	TEST_ASSERT_EQUAL(other_floor.type, /turf/unsimulated/floor/asteroid/plating, "The satellite built over another kind of asteroid floor.")
	TEST_ASSERT_EQUAL(station_wall.type, /turf/simulated/wall/r_wall, "The satellite built over a wall that was already there.")

	vz.remove(instant = TRUE)
