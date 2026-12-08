module dulse_sdl.audio.audio_device;

import dulse_sdl.audio;
import sdl : SDL_free;
import sdl.audio;
import std.array : array;
import std.algorithm : map;
import std.exception : enforce;
import std.string : fromStringz;
import dulse_sdl.core.util.exception;

class AudioDevice
{
	SDL_AudioDeviceID audio_device_id;
	bool last_result;

	typeof(this) intialize()
	{
		return this;
	}

	typeof(this) finalize()
	{

		return this;
	}

	typeof(this) process()
	{
		return this;
	}

	@property bool is_valid() const pure nothrow @nogc @safe
	{
		return (this.audio_device_id != 0);
	}

	@property inout(SDL_AudioDeviceID) id() inout pure nothrow @nogc @safe
	{
		return this.audio_device_id;
	}

	@property int[] channel() @trusted
	in (this.is_valid)
	{
		scope int count;
		auto mapping_ref = SDL_GetAudioDeviceChannelMap(this.audio_device_id, &count);
		if (mapping_ref !is null)
		{
			return null;
		}
		scope (exit)
			SDL_free(mapping_ref);
		enforce(count >= 0);

		return mapping_ref[0 .. count].dup;
	}

	typeof(this) get_channel(out int[] channnel_mapping) @trusted
	in (this.is_valid)
	{
		scope int* mapping_ref;
		scope int count;
		mapping_ref = SDL_GetAudioDeviceChannelMap(this.audio_device_id, &count);
		enforce(mapping_ref !is null);
		channnel_mapping = mapping_ref[0 .. count].dup;
		return this;
	}

	typeof(this) open() @trusted
	{
		SdlAudioSpec spec = SdlAudioSpec(SdlAudioFormat.f32le, 1, 8_000);
		this.audio_device_id = SDL_OpenAudioDevice(
			SDL_AUDIO_DEVICE_DEFAULT_PLAYBACK,
			cast(SDL_AudioSpec*)&spec,
		);
		enforce(this.audio_device_id != 0);
		//writeln(this.gain());
		return this;
	}

	typeof(this) close() nothrow @nogc @trusted
	{
		SDL_CloseAudioDevice(this.audio_device_id);
		this.audio_device_id = 0;
		return this;
	}

	typeof(this) get_format(out SdlAudioSpec spec, out int sample_frame) nothrow @nogc @trusted
	in (this.is_valid)
	{
		last_result = SDL_GetAudioDeviceFormat(
			this.audio_device_id,
			cast(SDL_AudioSpec*)&spec,
			&sample_frame
		);
		return this;
	}

	@property float gain() nothrow @nogc @trusted
	{
		return SDL_GetAudioDeviceGain(this.audio_device_id);
	}

	typeof(this) get_gain(out float gain) @trusted
	in (this.is_valid)
	{
		gain = SDL_GetAudioDeviceGain(this.audio_device_id);
		enforce(gain != -1.0f);
		return this;
	}

	@property string name() nothrow @trusted
	{
		return SDL_GetAudioDeviceName(this.audio_device_id).fromStringz().dup;
	}

	typeof(this) get_name(out string name) nothrow @trusted
	in (this.is_valid)
	{
		name = SDL_GetAudioDeviceName(this.audio_device_id).fromStringz().dup;
		return this;
	}

	typeof(this) bind(in AudioStream[] audio_stream_list) @trusted
	in (this.is_valid)
	in (audio_stream_list.length < int.max)
	{
		auto handle_list = audio_stream_list.map!(stream => stream.handle)
			.array();
		SDL_BindAudioStreams(
			audio_device_id,
			handle_list.ptr,
			cast(int) audio_stream_list.length,
		).expect_sdl();
		return this;
	}

	typeof(this) resume() nothrow @nogc @trusted
	in (this.is_valid)
	{
		last_result = SDL_ResumeAudioDevice(this.audio_device_id);
		return this;
	}

	typeof(this) pause() nothrow @nogc @trusted
	in (this.is_valid)
	{
		last_result = SDL_PauseAudioDevice(this.audio_device_id);
		return this;
	}
}
