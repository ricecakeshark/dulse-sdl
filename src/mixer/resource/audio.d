module dulse_sdl.mixer.resource.audio;

import dulse_core.audio.desc;
import dulse_sdl.audio.desc;
import dulse_sdl.mixer;
import dulse_sdl.core.util;
import dulse_core.core.util;
import sdl.audio;
import sdl.iostream;
import sdl_mixer;
import std.exception : enforce;
import std.string : toStringz;

class Audio
{
	protected MIX_Audio* _handle;
	protected Mixer mixer;
	protected Track binded_track;

	this(Mixer mixer) pure nothrow @nogc @safe
	{
		this.mixer = mixer;
		return;
	}

	invariant
	{
		assert(this !is null, "this is null");
		assert(this.mixer !is null, "mixer is null");
		assert(this.mixer.is_valid, "mixer is some wrong");
	}

	@property inout(MIX_Audio*) handle() inout pure nothrow @nogc @safe
	{
		return this._handle;
	}

	@property bool is_valid() pure nothrow @nogc @safe
	{
		return this._handle !is null;
	}

	@property AudioSpec format() nothrow @nogc @safe
	{
		return this._format;
	}

	@property long duration() nothrow @nogc @trusted
	{
		return MIX_GetAudioDuration(this._handle);
	}

	typeof(this) load(string path) @trusted
	{
		if (this._handle !is null)
		{
			return this;
		}
		this._handle = MIX_LoadAudio(this.mixer.handle, path.toStringz, true);
		enforce(this._handle !is null, "failed to load audio file");
		return this;
	}

	/+typeof(this) load_buffer(ubyte[] data) @trusted
	{
		if (this._handle !is null)
		{
			return this;
		}
		scope io_stream = SDL_IOFromMem(cast(void*)data, data.length);

		this._handle = MIX_LoadAudio_IO(
			this.mixer.handle,
			io_stream, false, true,
		);
		enforce(this._handle !is null, "failed to load audio file");
		return this;
	}+/

	typeof(this) load_buffer(ubyte[] data, bool free_when_done = false) @trusted
	{
		if (this._handle !is null)
		{
			return this;
		}
		// causing crash when GC collect audio data, pay attention
		this._handle = MIX_LoadAudioNoCopy(
			this.mixer.handle,
			cast(void*) data, data.length, free_when_done,
		);
		enforce(this._handle !is null, "failed to load audio file");
		return this;
	}

	typeof(this) release() nothrow @nogc @trusted
	{
		if (this._handle is null)
		{
			return this;
		}
		MIX_DestroyAudio(this._handle);
		this._handle = null;
		return this;
	}

	typeof(this) play(ref Track track) @trusted
	{
		track.set(this);
		track.play();
		return this;
	}

	typeof(this) play() @trusted
	{
		MIX_PlayAudio(this.mixer.handle, this.handle)
			.expect_sdl("failed to play.");
		return this;
	}

protected:
	@property AudioSpec _format() nothrow @nogc @trusted
	{
		SDL_AudioSpec spec;
		MIX_GetAudioFormat(this._handle, &spec);
		return cast(AudioSpec) spec;
	}
}
