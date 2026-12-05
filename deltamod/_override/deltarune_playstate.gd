extends PlayState
class_name DeltaPlayState
var muted_tracks: Array[int] = []

func mute_track(id: int) -> void:
	if muted_tracks.has(id):
		return
	
	muted_tracks.append(id)
	if vocal_track_ids.size() > id:
		vocals.stream.set_sync_stream_volume(id, linear_to_db(0.0))

func unmute_track(id: int) -> void:
	if not muted_tracks.has(id):
		return
	
	muted_tracks.erase(id)
	if vocals.stream.stream_count > id:
		vocals.stream.set_sync_stream_volume(id, linear_to_db(1.0))
			

func set_health(v: float) -> void:
	v = health_max
	
	Signals.play_health_changed.emit(v, v - health)
	health = v


func note_holding(note: Note, lane: int, hold_delta: float, strum_manager: StrumManager) -> void:
	var playback: AudioStreamSynchronized = vocals.stream
	if vocals.stream.stream_count > note.id and not muted_tracks.has(note.id):
		playback.set_sync_stream_volume(note.id,  linear_to_db(1.0))
	
	if !strum_manager.enemy_slot:
		health += hold_delta * Constants.HOLD_HEALTH_GAIN_PER_SECOND
		
		if note.scoreable:
			song_stats.score += hold_delta * Constants.HOLD_SCORE_GAIN_PER_SECOND
			Signals.play_stats_changed.emit(song_stats)

func note_hit(note: Note, lane: int, hit_time: float, strum_manager: StrumManager) -> void:
	var playback: AudioStreamSynchronized = vocals.stream
	if vocals.stream.stream_count == 1:
		playback.set_sync_stream_volume(0, linear_to_db(1.0))
	elif playback.stream_count > note.id and not muted_tracks.has(note.id):
		playback.set_sync_stream_volume(note.id, linear_to_db(1.0))
	elif muted_tracks.has(note.id):
		playback.set_sync_stream_volume(note.id, linear_to_db(0.0))
		
	
	if !strum_manager.enemy_slot:
		if SettingsManager.data.hit_sounds:
			SoundManager.hit.play()
		
		if note.mine:
			Signals.play_note_miss.emit(note, lane, strum_manager)
			return
		
		if note.scoreable:
			score_note(hit_time)
		
		song_stats.total_notes += 1
		match NoahStats.get_hit_rating(hit_time):
			NoahStats.HIT_RATING.SICK:
				song_stats.sicks += 1
				health += Constants.HEALTH_GAIN * note.health_mult
				strum_manager.create_splash(lane, note.splash_animation)
				if note.scoreable:
					add_combo()
			NoahStats.HIT_RATING.GOOD:
				song_stats.goods += 1
				health += Constants.HEALTH_GAIN * note.health_mult
				if note.scoreable:
					add_combo()
			NoahStats.HIT_RATING.BAD:
				song_stats.bads += 1
				health -= Constants.BAD_HIT_HEALTH_PENALTY * note.health_mult
				if note.scoreable:
					reset_combo()
			NoahStats.HIT_RATING.SHIT:
				song_stats.shits += 1
				health -= Constants.BAD_HIT_HEALTH_PENALTY * note.health_mult
				if note.scoreable:
					reset_combo()
			_:
				note_miss(note, lane, strum_manager)
				
	#if muted_tracks.has(strum_manager.id):
		#vocals.get_stream_playback().set_stream_volume(vocal_track_ids[strum_manager.id], -INF)
	

func note_miss(note: Note, lane: int, strum_manager: StrumManager) -> void:
	var playback: AudioStreamSynchronized = vocals.stream
	if playback.stream_count > note.id:
		if (note and !note.mine) or !note:
			playback.set_sync_stream_volume(note.id, linear_to_db(0.0))
	
	if !strum_manager.enemy_slot:
		# Ghost tapping
		if not note:
			song_stats.score -= Constants.SPAM_SCORE_PENALTY
			Signals.play_stats_changed.emit(song_stats)
			
			health -= Constants.SPAM_HEALTH_PENALTY
		elif note.scoreable:
			if note.mine and !note.hit:
				return
			
			song_stats.score -= Constants.SPAM_SCORE_PENALTY
			
			health -= min(Constants.MISS_BASE_HEALTH_PENALTY + (song_stats.combo / Constants.COMBO_SLOPE) + (note.length * Constants.HOLD_HEALTH_GAIN_PER_SECOND),
				Constants.MISS_MAX_HEALTH_PENALTY) * note.damage_mult
			reset_combo()
			
			song_stats.misses += 1
			song_stats.total_notes += 1
			
			Signals.play_stats_changed.emit(song_stats)
			Signals.play_combo_break.emit()
	
	#if muted_tracks.has(strum_manager.id):
		#vocals.get_stream_playback().set_stream_volume(vocal_track_ids[strum_manager.id], -INF)
