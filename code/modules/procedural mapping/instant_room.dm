/proc/generate_room(var/turf/source, var/range, var/wall, var/floor, var/cardinal_atom, var/insidedoor, var/shape = "circle")
	var/list/outer_turfs
	var/list/internal_turfs
	switch(shape)
		if("circle")
			outer_turfs = circlerangeturfs(source, range)
			internal_turfs = circlerangeturfs(source, range-1)
		else
			outer_turfs = range(source, range)
			internal_turfs = range(source, range-1)
	outer_turfs -= internal_turfs
	for(var/turf/T in outer_turfs)
		if(!can_build_room_on(T))
			continue
		if(cardinal_atom && cardinal.Find(get_dir(T, source)))
			T.ChangeTurf(floor) //give it a floor
			new cardinal_atom(T) //place a door
			if(insidedoor) //add a doormat
				var/instep = get_step(T,get_dir(T,source))
				new insidedoor(instep)
		else if(ispath(wall, /turf))
			T.ChangeTurf(wall)
		else
			new wall(T)
	for(var/turf/T in internal_turfs)
		if(can_build_room_on(T))
			T.ChangeTurf(floor)
			T.make_air() //ChangeTurf keeps the air of a simulated turf, and asteroid floor has next to none
		else
			internal_turfs -= T //only send the ones we made

	return internal_turfs

//Rooms leave existing construction and solid rock alone. Natural asteroid floor is built over like space, since it is airless and would drain the room.
/proc/can_build_room_on(var/turf/T)
	if(istype(T, get_base_turf(T.z)))
		return TRUE
	return T.type in list(/turf/unsimulated/floor/asteroid, /turf/unsimulated/floor/asteroid/cave, /turf/simulated/floor/asteroid)
