module dulse_sdl.core.util.exception;

import sdl.error, sdl.log;
import std.stdio : writeln;
import std.string : fromStringz;
import std.exception : enforce;

void catch_sdl_error(in bool succeed) nothrow @nogc @trusted
{
	if (succeed == false)
	{
		SDL_LogError(
			SDL_LOG_CATEGORY_APPLICATION,
			"%s",
			SDL_GetError(),
		);
	}
	return;
}

T enforce_sdl(T)(lazy T arg, lazy string message = null) @trusted
{
	return enforce(arg, SDL_GetError().fromStringz().idup ~ message);
}

bool expect_sdl(in bool succeed, string message = null) nothrow @nogc @trusted
{
	if (succeed == false)
	{
		if (message !is null)
		{
			SDL_LogError(
				SDL_LOG_CATEGORY_APPLICATION,
				"%.*s: %s",
				message.length,
				message.ptr,
				SDL_GetError(),
			);
		}
		else
		{
			SDL_LogError(
				SDL_LOG_CATEGORY_APPLICATION,
				"%s",
				SDL_GetError(),
			);
		}
	}
	return succeed;
}

void write_sdl_error() nothrow @nogc @trusted
{
	SDL_LogError(
		SDL_LOG_CATEGORY_APPLICATION,
		"%s",
		SDL_GetError(),
	);
	return;
}
