// A machine placed by a map must give back its circuit board, and every part the board asks for, when it's taken apart.
/datum/unit_test/machine_parts/start()
	for(var/cb_type in subtypesof(/obj/item/weapon/circuitboard))
		var/obj/item/weapon/circuitboard/board = cb_type
		var/build_path = initial(board.build_path)
		if(!ispath(build_path, /obj/machinery) || ispath(build_path, /obj/machinery/computer)) // Computers keep their board in circuit
			continue
		var/obj/machinery/machine_type = build_path
		if(!(initial(machine_type.machine_flags) & CROWDESTROY))
			continue // Can't be pried apart, or has its own way that doesn't use component_parts

		board = allocate(cb_type)
		var/obj/machinery/machine = allocate(build_path)
		var/list/parts = machine.component_parts || list()
		if(!(locate(cb_type) in parts))
			TEST_FAIL("[build_path] doesn't have its board, [cb_type]")
		for(var/part in board.req_components)
			var/amount = 0
			for(var/obj/item/I in parts | machine.contents) // Some have their beaker loaded instead
				if(istype(I, part))
					var/obj/item/stack/stack = I
					amount += istype(stack) ? stack.amount : 1
			if(amount < board.req_components[part])
				TEST_FAIL("[build_path] has [amount] of the [board.req_components[part]] [part] that [cb_type] asks for")
		machine.component_parts = null // Destroy() doesn't delete them, and would take the better ones off the upgrades score
		qdel(machine)
		for(var/part in parts)
			qdel(part)
		qdel(board)
