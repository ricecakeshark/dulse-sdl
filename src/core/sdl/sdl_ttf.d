module dulse_sdl.core.sdl.sdl_ttf;

import sdl_ttf;
import dulse_core.core;
import dulse_sdl.core;

class LibrarySDLTTF
{
	Ver3 compiled_version;
	Ver3 linked_version;

	this() pure nothrow @nogc @safe
	{
		return;
	}

	void initialize() nothrow @nogc @trusted
	{
		TTF_Init().catch_sdl_error();
		get_version();
		return;
	}

	void finalize() nothrow @nogc @trusted
	{
		TTF_Quit();
		return;
	}

	void get_version() nothrow @nogc @trusted
	{
		compiled_version = from_sdl_version(SDL_TTF_VERSION);
		linked_version = from_sdl_version(TTF_Version());
		return;
	}
}
