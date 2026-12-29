// Two people with the same name must each keep their own records.
/datum/unit_test/record_namesakes
	var/list/general = list()
	var/list/medical = list()
	var/list/security = list()

/datum/unit_test/record_namesakes/Destroy()
	usr = null
	data_core.general -= general
	data_core.medical -= medical
	data_core.security -= security
	return ..()

/datum/unit_test/record_namesakes/proc/make_record(id, list/ours, list/datacore_list)
	var/datum/data/record/record = allocate(/datum/data/record)
	record.fields = list("name" = "Test Namesake", "id" = id, "criminal" = "None", "notes" = "Notes of [id]")
	ours += record
	datacore_list += record

/datum/unit_test/record_namesakes/start()
	for(var/id in list("namesake1", "namesake2"))
		make_record(id, general, data_core.general)
		make_record(id, medical, data_core.medical)
		make_record(id, security, data_core.security)

	var/mob/living/carbon/human/user = allocate(/mob/living/carbon/human)
	var/obj/machinery/computer/secure_data/security_console = allocate(/obj/machinery/computer/secure_data)
	security_console.authenticated = "Test"
	var/obj/machinery/computer/med_data/medical_console = allocate(/obj/machinery/computer/med_data)
	medical_console.authenticated = "Test"
	var/obj/item/device/pda/pda = allocate(/obj/item/device/pda, user)
	var/datum/pda_app/cart/security_records/security_app = allocate(/datum/pda_app/cart/security_records)
	security_app.pda_device = pda
	var/datum/pda_app/cart/medical_records/medical_app = allocate(/datum/pda_app/cart/medical_records)
	medical_app.pda_device = pda
	var/obj/item/device/paicard/card = allocate(/obj/item/device/paicard)
	var/mob/living/silicon/pai/pai = allocate(/mob/living/silicon/pai, card)
	card.setPersonality(pai)
	pai.software += list(SOFT_SS, SOFT_MS)

	for(var/i in 1 to 2)
		var/ref = "\ref[general[i]]"
		usr = user
		security_console.Topic("", list("choice" = "Browse Record", "d_rec" = ref))
		check("security console", i, security_console.active2, security)
		medical_console.Topic("", list("d_rec" = ref))
		check("medical console", i, medical_console.active2, medical)
		security_app.Topic("", list("Security Records" = ref))
		check("security PDA", i, security_app.active2, security)
		medical_app.Topic("", list("Medical Records" = ref))
		check("medical PDA", i, medical_app.active2, medical)
		usr = pai
		pai.Topic("", list("software" = SOFT_SS, "sub" = "1", "sec_rec" = ref))
		check("pAI security records", i, pai.securityActive2, security)
		pai.Topic("", list("software" = SOFT_MS, "sub" = "1", "med_rec" = ref))
		check("pAI medical records", i, pai.medicalActive2, medical)

	// The consoles can change the ID of a general record, but not of the records that go with it.
	usr = user
	var/datum/data/record/first = general[1]
	first.fields["id"] = "edited"
	for(var/i in 1 to 2)
		security_console.Topic("", list("choice" = "Browse Record", "d_rec" = "\ref[general[i]]"))
		check("security console after an ID change", i, security_console.active2, security)
	first.fields["id"] = "namesake1"

	// Without a security record of their own, someone must not get their namesake's.
	data_core.security -= security[1]
	security_console.Topic("", list("choice" = "Browse Record", "d_rec" = "\ref[first]"))
	if(security_console.active2)
		TEST_FAIL("The security console opened a namesake's record for someone without one")

	// Cabinets skip people without a record, and still hold their namesake's.
	data_core.medical -= medical[1]
	check_cabinet(allocate(/obj/structure/filingcabinet/security), user)
	check_cabinet(allocate(/obj/structure/filingcabinet/medical), user)
	data_core.medical += medical[1]

	security_console.Topic("", list("choice" = "Delete Record (ALL) Execute"))
	var/datum/data/record/deleted = medical[1]
	var/datum/data/record/kept = medical[2]
	if(!deleted.gcDestroyed)
		TEST_FAIL("Deleting all records of someone kept their medical record")
	if(kept.gcDestroyed)
		TEST_FAIL("Deleting all records of someone deleted their namesake's medical record")

/datum/unit_test/record_namesakes/proc/check(where, i, datum/data/record/opened, list/expected)
	if(opened != expected[i])
		TEST_FAIL("The [where] opened \"[opened?.fields["notes"]]\" for namesake[i]")

/datum/unit_test/record_namesakes/proc/check_cabinet(obj/structure/filingcabinet/cabinet, mob/user)
	cabinet.attack_hand(user)
	var/list/papers = list()
	for(var/obj/item/weapon/paper/paper in cabinet)
		if(!paper.info)
			TEST_FAIL("[cabinet.type] made a blank paper")
		else if(findtext(paper.info, "Test Namesake"))
			papers += paper.info
	if(papers.len != 1 || !findtext(papers[1], "Notes of namesake2"))
		TEST_FAIL("[cabinet.type] made [papers.len] papers for the namesakes instead of only the second one's")
