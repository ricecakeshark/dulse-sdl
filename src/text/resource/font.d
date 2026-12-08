module dulse_sdl.text.resource.font;

import sdl_ttf;
import dulse_sdl.core.util : catch_sdl_error;
import dulse_sdl.text;

import std.exception : enforce;
import std.string : toStringz, fromStringz;
import std.file : exists;

class TextFont
{
	TTF_Font* font_handle;

	@property inout(TTF_Font*) handle() inout pure nothrow @nogc @safe
	{
		return this.font_handle;
	}

	typeof(this) create(in string font_uri, in float font_size) @trusted
	{
		enforce(font_uri.exists, "font file not exist");
		font_handle = TTF_OpenFont(toStringz(font_uri), font_size);
		enforce(font_handle !is null);
		return this;
	}

	typeof(this) release() nothrow @nogc @trusted
	{
		TTF_CloseFont(this.font_handle);
		this.font_handle = null;
		return this;
	}

	string style_name() nothrow @trusted
	in (this.font_handle !is null)
	{
		return TTF_GetFontStyleName(this.font_handle).fromStringz().dup;
	}

	string family_name() nothrow @trusted
	in (this.font_handle !is null)
	{
		return TTF_GetFontFamilyName(this.font_handle).fromStringz().dup;
	}

	// font wrap align
	@property TextAlign wrap_align() nothrow @nogc @trusted
	{
		return cast(TextAlign) TTF_GetFontWrapAlignment(this.font_handle);
	}

	typeof(this) set(in TextAlign font_align) nothrow @nogc @trusted
	{
		TTF_SetFontWrapAlignment(
			this.font_handle, cast(TTF_HorizontalAlignment) font_align
		);
		return this;
	}
	// Direction
	@property TextDirection direction() nothrow @nogc @trusted
	{
		return cast(TextDirection) TTF_GetFontDirection(this.font_handle);
	}

	typeof(this) set(in TextDirection font_direction) nothrow @nogc @trusted
	{
		TTF_SetFontDirection(this.font_handle, cast(TTF_Direction) font_direction)
			.catch_sdl_error();
		return this;
	}
	// Hinting
	@property FontHinting hinting() nothrow @nogc @trusted
	{
		return cast(FontHinting) TTF_GetFontHinting(this.font_handle);
	}

	typeof(this) set(in FontHinting font_hinting) nothrow @nogc @trusted
	{
		TTF_SetFontHinting(this.font_handle, cast(TTF_HintingFlags) font_hinting);
		return this;
	}
	// SDF
	@property bool SDF() nothrow @nogc @trusted
	{
		return TTF_GetFontSDF(this.font_handle);
	}

	typeof(this) set_SDF(in bool mode_SDF = true) nothrow @nogc @trusted
	{
		TTF_SetFontSDF(this.font_handle, mode_SDF)
			.catch_sdl_error();
		return this;
	}
	// Size
	@property float size() nothrow @nogc @trusted
	{
		return cast(FontHinting) TTF_GetFontSize(this.font_handle);
	}

	typeof(this) get_size(out float size) nothrow @nogc @trusted
	{
		size = TTF_GetFontSize(this.font_handle);
		return this;
	}

	typeof(this) set_size(in float font_size) nothrow @nogc @trusted
	{
		TTF_SetFontSize(this.font_handle, font_size)
			.catch_sdl_error();
		return this;
	}
	// string size
	typeof(this) get_string_size(string text, out int w, out int h) @trusted
	{
		enforce(text.length > 0);
		TTF_GetStringSize(
			this.font_handle,
			&text[0], text.length, &w, &h
		).catch_sdl_error();
		return this;
	}

	// Style
	@property FontStyle style() nothrow @nogc @trusted
	{
		return cast(FontStyle) TTF_GetFontStyle(this.font_handle);
	}

	typeof(this) set(in FontStyle font_style) nothrow @nogc @trusted
	{
		TTF_SetFontStyle(this.font_handle, font_style);
		return this;
	}
}
