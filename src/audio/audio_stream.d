module dulse_sdl.audio.audio_stream;

import dulse_core.audio;
import dulse_sdl.audio;
import dulse_sdl.core.util;
import sdl.audio;
import std.exception : enforce;

class AudioStream
{
	SDL_AudioStream* audio_stream_handle;
	SdlAudioSpec input_format;
	SdlAudioSpec output_format;
	bool last_result;

	typeof(this) initialize()
	{
		return this;
	}

	typeof(this) finalize()
	{
		this.release();
		return this;
	}

	typeof(this) process()
	{
		return this;
	}

	@property bool is_valid() inout pure nothrow @nogc @safe
	{
		return (this.audio_stream_handle !is null);
	}

	@property inout(SDL_AudioStream*) handle() inout pure nothrow @nogc @safe
	{
		return this.audio_stream_handle;
	}

	@property int channels() inout pure nothrow @nogc @safe
	{
		return this.input_format.channels;
	}

	@property int sample_rate() inout pure nothrow @nogc @safe
	{
		return this.input_format.freq;
	}

	typeof(this) create(in SdlAudioSpec src_spec, in SdlAudioSpec dst_spec) @trusted
	{
		this.audio_stream_handle = SDL_CreateAudioStream(
			cast(const SDL_AudioSpec*)&src_spec,
			cast(const SDL_AudioSpec*)&dst_spec,
		)
			.enforce_sdl();
		this.get_format(input_format, output_format);
		return this;
	}

	typeof(this) release() nothrow @nogc @trusted
	{
		SDL_DestroyAudioStream(this.audio_stream_handle);
		return this;
	}

	typeof(this) get_format(
		out SdlAudioSpec src_spec,
		out SdlAudioSpec dst_spec,
	) @trusted
	{
		last_result = SDL_GetAudioStreamFormat(
			this.audio_stream_handle,
			cast(SDL_AudioSpec*)&src_spec,
			cast(SDL_AudioSpec*)&dst_spec,
		);
		enforce(last_result == true);
		return this;
	}

	typeof(this) get_frequency(out float frequency_ratio) @trusted
	{
		frequency_ratio = SDL_GetAudioStreamFrequencyRatio(this.audio_stream_handle);
		enforce_sdl(frequency_ratio != 0.0f);
		return this;
	}
	// queue
	@property int queued() nothrow @nogc @trusted
	{
		return SDL_GetAudioStreamQueued(this.audio_stream_handle);
	}

	typeof(this) get_queued(out int queued_size) @trusted
	{
		queued_size = SDL_GetAudioStreamQueued(this.audio_stream_handle);
		enforce_sdl(queued_size != -1);
		return this;
	}

	typeof(this) set_format(
		in SdlAudioSpec src_spec, in SdlAudioSpec dst_spec
	) nothrow @nogc @trusted
	in (this.is_valid)
	{
		last_result = SDL_SetAudioStreamFormat(
			this.audio_stream_handle,
			cast(const SDL_AudioSpec*)&src_spec,
			cast(const SDL_AudioSpec*)&dst_spec,
		);
		return this;
	}

	typeof(this) set_frequency(in float ratio) nothrow @nogc @trusted
	{
		last_result = SDL_SetAudioStreamFrequencyRatio(this.audio_stream_handle, ratio);
		return this;
	}
	// gain
	@property float gain() @trusted
	{
		float gain;
		gain = SDL_GetAudioStreamGain(this.audio_stream_handle);
		enforce_sdl(gain != -1.0f);
		return gain;
	}

	typeof(this) get_gain(out float gain) @trusted
	{
		gain = SDL_GetAudioStreamGain(this.audio_stream_handle);
		enforce_sdl(gain != -1.0f);
		return this;
	}

	typeof(this) set_gain(float gain) @trusted
	in (this.is_valid)
	in (gain >= 0.0f && gain <= 1.5f)
	{
		SDL_SetAudioStreamGain(
			this.audio_stream_handle,
			gain,
		).expect_sdl();
		return this;
	}

	typeof(this) clear() nothrow @nogc @trusted
	in (this.is_valid)
	{
		SDL_ClearAudioStream(this.audio_stream_handle)
			.expect_sdl();
		return this;
	}
	// bind
	SDL_AudioDeviceID device_id() nothrow @nogc @trusted
	in (this.is_valid)
	{
		return SDL_GetAudioStreamDevice(this.audio_stream_handle);
	}

	typeof(this) get_binded(out SDL_AudioDeviceID device_id) nothrow @nogc @trusted
	{
		device_id = SDL_GetAudioStreamDevice(this.audio_stream_handle);
		return this;
	}

	typeof(this) unbind() nothrow @nogc @trusted
	in (this.is_valid)
	{
		SDL_UnbindAudioStream(this.audio_stream_handle);
		return this;
	}
	// data
	typeof(this) get(Type)(out Type[] data) nothrow @nogc @trusted
	in (this.is_valid)
	{
		scope float* buffer_ptr;
		scope int len;
		SDL_GetAudioStreamData(this.audio_stream_handle, buffer_ptr, len);
		data = cast(Type[]) buffer_ptr[0 .. len];
		return this;
	}

	typeof(this) put(in AudioFragment fragment) @trusted
	in (this.is_valid)
	in (fragment.size < int.max)
	{
		last_result = SDL_PutAudioStreamData(
			this.audio_stream_handle, //cast(const(void*))&data_buffer,
			fragment.buffer.ptr,
			cast(int)(fragment.size),
		);
		enforce(last_result == true);
		return this;
	}

	typeof(this) flush() nothrow @nogc @trusted
	in (this.is_valid)
	{
		SDL_FlushAudioStream(this.audio_stream_handle)
			.expect_sdl();
		return this;
	}

	typeof(this) resume() nothrow @nogc @trusted
	{
		last_result = SDL_ResumeAudioStreamDevice(this.audio_stream_handle)
			.expect_sdl();
		return this;
	}

	typeof(this) pause() nothrow @nogc @trusted
	{
		last_result = SDL_PauseAudioStreamDevice(this.audio_stream_handle)
			.expect_sdl();
		return this;
	}

	typeof(this) if_queueable(void delegate() dlg)
	{
		if (this.queued <= this.sample_rate * 0.05)
		{
			dlg();
		}
		return this;
	}
}
