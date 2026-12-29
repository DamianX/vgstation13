// Every member of a faction is set up once, by the one-click antagonist buttons too, and never again when somebody else joins.

/datum/admins/antag_setup_test
	var/list/test_candidates

/datum/admins/antag_setup_test/get_candidates(var/role, var/source, var/role_name) // The real one only takes players with a client
	return test_candidates

/datum/role/antag_setup_test
	name = "antag setup test role"
	id = "antag setup test role"
	var/times_set_up = 0
	var/times_given_objectives = 0

/datum/role/antag_setup_test/OnPostSetup(var/laterole = FALSE)
	. = ..()
	times_set_up++

/datum/role/antag_setup_test/ForgeObjectives()
	times_given_objectives++

/datum/faction/antag_setup_test
	name = "antag setup test faction"
	ID = "antag setup test faction"
	initial_role = "antag setup test role"
	late_role = "antag setup test role"
	initroletype = /datum/role/antag_setup_test
	roletype = /datum/role/antag_setup_test
	var/times_set_up = 0

/datum/faction/antag_setup_test/OnPostSetup()
	times_set_up++
	..()

/datum/faction/antag_setup_test/forgeObjectives()
	for(var/datum/role/R in members)
		R.ForgeObjectives()

/datum/unit_test/antag_setup/start()
	var/datum/admins/antag_setup_test/admin = allocate(/datum/admins/antag_setup_test, "Unit Test", 0, "antagsetuptest")
	recruit(admin, 3)
	var/datum/faction/antag_setup_test/faction = find_active_faction_by_type(/datum/faction/antag_setup_test)
	TEST_ASSERT_NOTNULL(faction, "makeAntag() made no faction")
	check_members(faction, 3)
	recruit(admin, 1)
	check_members(faction, 4)

	var/datum/role/member = faction.members[1]
	faction.HandleRecruitedRole(member)
	TEST_ASSERT_EQUAL(faction.members.len, 4, "Recruiting somebody who is already a member listed them twice")

/datum/unit_test/antag_setup/proc/recruit(var/datum/admins/antag_setup_test/admin, var/amount)
	admin.test_candidates = list()
	for(var/i = 1 to amount)
		var/mob/living/carbon/human/H = allocate(/mob/living/carbon/human)
		H.mind = new /datum/mind("antag_setup_unit_test") // Not allocate()d: minds must never be deleted
		H.mind.current = H
		admin.test_candidates += H
	TEST_ASSERT_EQUAL(admin.makeAntag(null, /datum/faction/antag_setup_test, amount), amount, "Wrong number of people recruited")

/datum/unit_test/antag_setup/proc/check_members(var/datum/faction/antag_setup_test/faction, var/expected)
	if(faction.members.len != expected)
		TEST_FAIL("The faction lists [faction.members.len] members instead of [expected]")
	if(faction.times_set_up != 1)
		TEST_FAIL("The faction was set up [faction.times_set_up] times with [expected] members")
	for(var/datum/role/antag_setup_test/R in uniquelist(faction.members))
		if(R.times_set_up != 1 || R.times_given_objectives != 1)
			TEST_FAIL("One of [expected] members was set up [R.times_set_up] times and given objectives [R.times_given_objectives] times")

/datum/unit_test/antag_setup/delete_allocated() // The roles have to go before their mobs do
	var/datum/faction/faction = find_active_faction_by_type(/datum/faction/antag_setup_test)
	if(faction)
		for(var/datum/role/R in uniquelist(faction.members))
			R.Drop()
		faction.Dismantle()
	admin_datums -= "antagsetuptest"
	..()
