/// Called whenever a mob 'hears' a noise from spookynoise()
#define COMSIG_MOB_HEARD_SPOOKY_NOISE "heard_spooky_noise"

/**
 * spookynoise is not a proc that produces a sound. It is used to make certain noises scary for horses,
 * and is designed to be used in conjunction with playsound(). This proc mirrors several arguments from
 * playsound for ease of use. The chances that
 *
 * Arguments:
 * * source - origin of the noise
 * * extrarange - modifier for sound range. This gets added on top of SOUND_RANGE.
 * * ignore_walls - Whether or not the sound can pass through walls.
 * * spookiness - how scary the sound is. See SPOOKINESS_*.
 */
/proc/spookynoise(atom/source, extrarange as num, ignore_walls = TRUE, spookiness = SPOOKINESS_MODERATE)
	if(isarea(source))
		CRASH("playsound(): source is an area")

	var/turf/turf_source = get_turf(source)
	if (!turf_source)
		return

	var/list/listeners
	var/maxdistance = SOUND_RANGE + extrarange
	var/turf/above_turf = GET_TURF_ABOVE(turf_source)
	var/turf/below_turf = GET_TURF_BELOW(turf_source)

	if(ignore_walls)
		listeners = get_hearers_in_range(maxdistance, turf_source)
		if(above_turf && istransparentturf(above_turf))
			listeners += get_hearers_in_range(maxdistance, above_turf)

		if(below_turf && istransparentturf(turf_source))
			listeners += get_hearers_in_range(maxdistance, below_turf)
	else //these sounds don't carry through walls
		listeners = get_hearers_in_view(maxdistance, turf_source)

		if(above_turf && istransparentturf(above_turf))
			listeners += get_hearers_in_view(maxdistance, above_turf)

		if(below_turf && istransparentturf(turf_source))
			listeners += get_hearers_in_view(maxdistance, below_turf)

	for(var/mob/listening_mob in listeners)//had nulls sneak in here, hence the typecheck
		var/turf/mob_turf = get_turf(listening_mob)
		if(!mob_turf)
			continue
		if(get_dist_euclidean(mob_turf, turf_source) <= maxdistance)
			SEND_SIGNAL(listening_mob, COMSIG_MOB_HEARD_SPOOKY_NOISE, source, spookiness)
	return
