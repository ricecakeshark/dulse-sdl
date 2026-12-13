module dulse_sdl.core.sdl.sdl_mixer;

import sdl_mixer;
import dulse_core.core.data.version_;
import dulse_sdl.core;

class LibrarySDLMixer
{
	Ver3 compiled_version;
	Ver3 linked_version;

	this() pure nothrow @nogc @safe
	{
		return;
	}

	void initialize() nothrow @nogc @trusted
	{
		MIX_Init().catch_sdl_error();
		get_version();
		return;
	}

	void finalize() nothrow @nogc @trusted
	{
		MIX_Quit();
		return;
	}

	void get_version() nothrow @nogc @trusted
	{
		compiled_version = from_sdl_version(SDL_MIXER_VERSION);
		linked_version = from_sdl_version(MIX_Version());
		return;
	}
}
