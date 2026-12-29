// Bartenders and detectives always spawn with the Sober gene, and it doesn't wake a dormant gene they have.
/datum/unit_test/job_genes/start()
	for(var/rank in list("Bartender", "Detective"))
		var/datum/job/job = job_master.GetJob(rank)
		TEST_ASSERT_NOTNULL(job, "there is no [rank] job")
		// Several of each, since a gene that isn't forced may still activate by chance.
		for(var/i in 1 to 10)
			var/mob/living/carbon/human/H = allocate(/mob/living/carbon/human)
			H.mind_initialize()
			H.job = rank
			H.dna.dormant_genes += "[CLUMSYBLOCK]"
			H.dna.SetSEState(CLUMSYBLOCK, 1)
			job.equip(H)
			H.Life()
			TEST_ASSERT(M_SOBER in H.mutations, "[rank] number [i] did not get the Sober gene")
			TEST_ASSERT(!(M_CLUMSY in H.mutations), "[rank] number [i] had a dormant gene woken")
