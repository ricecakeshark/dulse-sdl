module dulse_sdl.core.sdl.sdl;

import sdl.init, sdl.version_;
import dulse_core.core;
import dulse_sdl.core;

class LibrarySDL
{
	immutable SDL_InitFlags init_flags = SDL_InitFlags.audio | SDL_InitFlags.video | SDL_InitFlags.events | SDL_InitFlags
		.gamepad;
	Ver3 compiled_version;
	Ver3 linked_version;

	this() pure nothrow @nogc @safe
	{
		return;
	}

	void initialize() nothrow @nogc @trusted
	{
		SDL_Init(init_flags).catch_sdl_error();
		get_version();
		return;
	}

	void finalize() nothrow @nogc @trusted
	{
		SDL_Quit();
		return;
	}

	void get_version() nothrow @nogc @trusted
	{
		compiled_version = from_sdl_version(SDL_VERSION);
		linked_version = from_sdl_version(SDL_GetVersion());
		return;
	}
}
