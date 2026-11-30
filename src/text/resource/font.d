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

	typeof(this) create(in string font_uri, in float font_size)
	{
		enforce(font_uri.exists, "font file not exist");
		font_handle = TTF_OpenFont(toStringz(font_uri), font_size);
		enforce(font_handle !is null);
		return this;
	}

	typeof(this) release()
	{
		TTF_CloseFont(this.font_handle);
		this.font_handle = null;
		return this;
	}

	string style_name()
	in (this.font_handle !is null)
	{
		return TTF_GetFontStyleName(this.font_handle).fromStringz().idup;
	}

	string family_name()
	in (this.font_handle !is null)
	{
		return TTF_GetFontFamilyName(this.font_handle).fromStringz().idup;
	}

	// font wrap align
	@property TextAlign wrap_align()
	{
		return cast(TextAlign) TTF_GetFontWrapAlignment(this.font_handle);
	}

	typeof(this) set(in TextAlign font_align)
	{
		TTF_SetFontWrapAlignment(
			this.font_handle, cast(TTF_HorizontalAlignment) font_align
		);
		return this;
	}
	// Direction
	@property TextDirection direction()
	{
		return cast(TextDirection) TTF_GetFontDirection(this.font_handle);
	}

	typeof(this) set(in TextDirection font_direction)
	{
		TTF_SetFontDirection(this.font_handle, cast(TTF_Direction) font_direction)
			.catch_sdl_error();
		return this;
	}
	// Hinting
	@property FontHinting hinting()
	{
		return cast(FontHinting) TTF_GetFontHinting(this.font_handle);
	}

	typeof(this) set(in FontHinting font_hinting)
	{
		TTF_SetFontHinting(this.font_handle, cast(TTF_HintingFlags) font_hinting);
		return this;
	}
	// SDF
	@property bool SDF()
	{
		return TTF_GetFontSDF(this.font_handle);
	}

	typeof(this) set_SDF(in bool mode_SDF = true)
	{
		TTF_SetFontSDF(this.font_handle, mode_SDF)
			.catch_sdl_error();
		return this;
	}
	// Size
	@property float size()
	{
		return cast(FontHinting) TTF_GetFontSize(this.font_handle);
	}

	typeof(this) get_size(out float size)
	{
		size = TTF_GetFontSize(this.font_handle);
		return this;
	}

	typeof(this) set_size(in float font_size)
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
	@property FontStyle style()
	{
		return cast(FontStyle) TTF_GetFontStyle(this.font_handle);
	}

	typeof(this) set(in FontStyle font_style)
	{
		TTF_SetFontStyle(this.font_handle, font_style);
		return this;
	}
}
