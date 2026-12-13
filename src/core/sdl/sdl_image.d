module dulse_sdl.core.sdl.sdl_image;

import sdl_image;
import dulse_core.core.data.version_;
import dulse_sdl.core.desc;

class LibrarySDLImage
{
	Ver3 compiled_version;
	Ver3 linked_version;

	this() pure nothrow @nogc @safe
	{
		return;
	}

	void initialize() nothrow @nogc @trusted
	{
		// no need IMG_Init() and more
		get_version();
		return;
	}

	void finalize() nothrow @nogc @trusted
	{
		// no need something
		return;
	}

	void get_version() nothrow @nogc @trusted
	{
		compiled_version = from_sdl_version(SDL_IMAGE_VERSION);
		linked_version = from_sdl_version(IMG_Version());
		return;
	}
}
