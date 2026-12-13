class_name RetroAudio
extends Node

# Procedural 16-Bit Chiptune SFX + Dual Looping BGM Synthesizer (Overworld & Boss Battle)
# Zero external audio files needed — 100% self-contained AudioStreamWAV!

const MIX_RATE := 22050
var muted: bool = false
var bgm_muted: bool = false

var _sfx_players: Array = []   # small pool so overlapping SFX don't cut each other off
var _sfx_next: int = 0
var _bgm_player: AudioStreamPlayer
var _streams: Dictionary = {}
var _bgm_tracks: Dictionary = {}
var _current_bgm: String = ""


func _ready() -> void:
	for _i in range(4):
		var pl := AudioStreamPlayer.new()
		pl.volume_db = -5.0
		add_child(pl)
		_sfx_players.append(pl)

	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.volume_db = -12.0
	add_child(_bgm_player)

	_build_all_sfx()
	_build_all_bgm()


func _build_all_sfx() -> void:
	_streams["impact"] = _make_noise_hit(0.45, 70.0, 3000.0, 200.0, 0.9)
	_streams["whoosh"] = _make_noise_hit(0.35, 0.0, 400.0, 2500.0, 0.6)
	_streams["roar"] = _make_noise_hit(1.1, 55.0, 600.0, 150.0, 0.85)
	_streams["blip"] = _make_tones([[660.0, 0.045, "square", 0.35]])
	_streams["select"] = _make_tones([[520.0, 0.035, "square", 0.3], [780.0, 0.045, "square", 0.3]])
	_streams["attack"] = _make_tones([
		[440.0, 0.04, "square", 0.45],
		[660.0, 0.05, "square", 0.45],
		[880.0, 0.08, "square", 0.4]
	])
	_streams["crit"] = _make_tones([
		[523.25, 0.045, "square", 0.5],
		[659.25, 0.045, "square", 0.5],
		[783.99, 0.05, "square", 0.5],
		[1046.5, 0.14, "square", 0.5]
	])
	_streams["wrong"] = _make_tones([
		[220.0, 0.09, "square", 0.45],
		[155.0, 0.16, "square", 0.45]
	])
	_streams["victory"] = _make_tones([
		[523.25, 0.09, "square", 0.45],
		[659.25, 0.09, "square", 0.45],
		[783.99, 0.09, "square", 0.45],
		[1046.5, 0.24, "square", 0.5]
	])
	_streams["defeat"] = _make_tones([
		[392.0, 0.12, "square", 0.4],
		[349.23, 0.12, "square", 0.4],
		[311.13, 0.14, "square", 0.4],
		[261.63, 0.28, "square", 0.4]
	])


func _make_noise_hit(dur: float, thump_hz: float, cutoff_start: float, cutoff_end: float, amp: float) -> AudioStreamWAV:
	# Filtered noise burst + decaying low sine: heavier "real" impacts instead of chiptune beeps
	var count := int(dur * MIX_RATE)
	var pcm := PackedByteArray()
	pcm.resize(count)
	var lp := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		var cutoff := lerpf(cutoff_start, cutoff_end, t)
		var k := clampf(cutoff / float(MIX_RATE) * TAU, 0.0, 1.0)
		lp += (randf_range(-1.0, 1.0) - lp) * k
		var env := pow(1.0 - t, 2.0)
		var thump := sin(float(i) / MIX_RATE * TAU * thump_hz * (1.0 - t * 0.5)) * pow(1.0 - t, 4.0) if thump_hz > 0.0 else 0.0
		var v := (lp * 1.8 + thump) * env * amp
		pcm[i] = clampi(int(v * 127.0), -128, 127) & 0xFF
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = MIX_RATE
	wav.data = pcm
	return wav


func _build_all_bgm() -> void:
	# 1. Astral Net Station Theme (Dreamy cosmic 16-bit space hub loop — A minor / F / C / G)
	var ow_lead := [
		440.0, 0.0, 523.25, 659.25, 587.33, 523.25, 440.0, 0.0,
		349.23, 0.0, 440.0, 523.25, 493.88, 440.0, 392.0, 0.0,
		523.25, 0.0, 659.25, 783.99, 659.25, 587.33, 523.25, 0.0,
		587.33, 523.25, 493.88, 440.0, 392.0, 440.0, 493.88, 0.0
	]
	var ow_bass := [
		110.0, 110.0, 164.81, 110.0, 110.0, 110.0, 164.81, 110.0,
		87.31, 87.31, 130.81, 87.31, 87.31, 87.31, 130.81, 87.31,
		130.81, 130.81, 196.0, 130.81, 130.81, 130.81, 196.0, 130.81,
		98.0, 98.0, 146.83, 98.0, 98.0, 146.83, 196.0, 146.83
	]
	var ow_arp := [
		220.0, 261.63, 329.63, 261.63, 220.0, 261.63, 329.63, 261.63,
		174.61, 220.0, 261.63, 220.0, 174.61, 220.0, 261.63, 220.0,
		261.63, 329.63, 392.0, 329.63, 261.63, 329.63, 392.0, 329.63,
		196.0, 246.94, 293.66, 246.94, 196.0, 246.94, 293.66, 246.94
	]
	_bgm_tracks["overworld"] = _make_bgm_loop(ow_lead, ow_bass, ow_arp, 0.24)

	# 2. Boss Battle Theme (Energetic heroic 16-bit RPG battle loop — E minor)
	var bt_lead := [
		329.63, 329.63, 392.0, 493.88, 440.0, 392.0, 369.99, 329.63,
		392.0, 392.0, 440.0, 523.25, 493.88, 440.0, 392.0, 369.99,
		659.25, 0.0, 587.33, 523.25, 493.88, 523.25, 587.33, 493.88,
		440.0, 493.88, 523.25, 587.33, 493.88, 392.0, 369.99, 0.0
	]
	var bt_bass := [
		82.41, 164.81, 82.41, 164.81, 82.41, 164.81, 98.0, 110.0,
		130.81, 196.0, 130.81, 196.0, 110.0, 164.81, 98.0, 146.83,
		82.41, 164.81, 82.41, 164.81, 98.0, 196.0, 98.0, 196.0,
		110.0, 220.0, 130.81, 261.63, 123.47, 246.94, 123.47, 98.0
	]
	var bt_arp := [
		164.81, 196.0, 246.94, 196.0, 164.81, 196.0, 246.94, 196.0,
		196.0, 246.94, 293.66, 246.94, 174.61, 220.0, 261.63, 220.0,
		329.63, 392.0, 493.88, 392.0, 293.66, 369.99, 440.0, 369.99,
		220.0, 261.63, 329.63, 261.63, 246.94, 293.66, 369.99, 293.66
	]
	_bgm_tracks["battle"] = _make_bgm_loop(bt_lead, bt_bass, bt_arp, 0.16)


func _make_bgm_loop(lead: Array, bass: Array, arp: Array, step_dur: float) -> AudioStreamWAV:
	var steps: int = lead.size()
	var step_samples: int = int(step_dur * MIX_RATE)
	var total_samples: int = steps * step_samples
	var pcm := PackedByteArray()
	pcm.resize(total_samples)

	for s in range(steps):
		var f_lead: float = float(lead[s])
		var f_bass: float = float(bass[s])
		var f_arp: float = float(arp[s])
		var base_idx: int = s * step_samples
		for i in range(step_samples):
			var t: float = float(i) / float(MIX_RATE)
			var env: float = 1.0 - (float(i) / float(step_samples)) * 0.45
			var mix: float = 0.0
			# Lead (25% duty pulse wave for classic NES/SNES shimmer)
			if f_lead > 1.0:
				var pl := fmod(t * f_lead, 1.0)
				mix += (1.0 if pl < 0.25 else -1.0) * 0.24 * env
			# Bass (warm triangle wave)
			if f_bass > 1.0:
				var pb := fmod(t * f_bass, 1.0)
				var tri := 4.0 * absf(pb - 0.5) - 1.0
				mix += tri * 0.30
			# Arpeggio (soft sine/square shimmer)
			if f_arp > 1.0:
				mix += sin(t * f_arp * TAU) * 0.16 * env
			var val: int = clampi(int(mix * 127.0), -128, 127)
			pcm[base_idx + i] = val & 0xFF

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_begin = 0
	wav.loop_end = total_samples
	wav.data = pcm
	return wav


func _make_tones(notes: Array) -> AudioStreamWAV:
	var pcm := PackedByteArray()
	for note in notes:
		var freq: float = note[0]
		var dur: float = note[1]
		var wave_type: String = note[2]
		var amp: float = note[3]
		var count: int = int(dur * MIX_RATE)
		for i in range(count):
			var t: float = float(i) / float(MIX_RATE)
			var env: float = 1.0 - (float(i) / float(count)) * 0.65
			var phase: float = fmod(t * freq, 1.0)
			var sample: float = (1.0 if phase < 0.5 else -1.0) if wave_type == "square" else sin(t * freq * TAU)
			var val: int = clampi(int(sample * amp * env * 127.0), -128, 127)
			pcm.append(val & 0xFF)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_8_BITS
	wav.mix_rate = MIX_RATE
	wav.stereo = false
	wav.data = pcm
	return wav


func play_sfx(sfx_name: String) -> void:
	if muted or not _streams.has(sfx_name):
		return
	var pl: AudioStreamPlayer = _sfx_players[_sfx_next]
	_sfx_next = (_sfx_next + 1) % _sfx_players.size()
	pl.stream = _streams[sfx_name]
	pl.play()


func play_bgm(track_name: String) -> void:
	if track_name == _current_bgm and _bgm_player.playing:
		return
	_current_bgm = track_name
	if bgm_muted or muted or not _bgm_tracks.has(track_name):
		_bgm_player.stop()
		return
	_bgm_player.stream = _bgm_tracks[track_name]
	_bgm_player.play()


func set_muted(is_muted: bool) -> void:
	muted = is_muted
	if muted:
		_bgm_player.stop()
		for pl in _sfx_players:
			pl.stop()
	else:
		if _current_bgm != "" and not bgm_muted:
			_bgm_player.stream = _bgm_tracks[_current_bgm]
			_bgm_player.play()
