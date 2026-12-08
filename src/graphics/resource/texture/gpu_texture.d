module dulse_sdl.graphics.resource.texture.gpu_texture;

import sdl.gpu;
import dulse_sdl.graphics.core;
import dulse_sdl.graphics.desc;
import dulse_sdl.graphics.resource.texture;
import std.exception : enforce;
import std.file : isFile;
import std.string : toStringz;

class GpuTexture : GpuAbstractTexture
{
	this(GpuDevice device) pure nothrow @nogc @safe
	{
		super(device);
		return;
	}

	~this()
	{
		return;
	}

	typeof(this) create(in GpuTextureCreateInfo create_info) @trusted
	in
	{
		assert(create_info.width >= 1);
		assert(create_info.height >= 1);
		assert(create_info.format != GpuTextureFormat.invalid);
	}
	do
	{
		this.texture_handle = SDL_CreateGPUTexture(
			this.device.handle, cast(SDL_GPUTextureCreateInfo*)&create_info
		);
		enforce(this.texture_handle !is null);
		this._width = create_info.width;
		this._height = create_info.height;
		this._format = create_info.format;
		return this;
	}

	override typeof(this) release() nothrow @nogc @trusted
	{
		if (this.texture_handle is null || this.device.handle is null)
		{
			return this;
		}
		SDL_ReleaseGPUTexture(this.device.handle, this.handle);
		this.texture_handle = null;
		return this;
	}
}

class GpuRefTexture : GpuAbstractTexture
{
	this(GpuDevice device) pure nothrow @nogc @safe
	{
		super(device);
		return;
	}

	~this()
	{
		return;
	}

	override typeof(this) release() nothrow @nogc @trusted
	{
		this.texture_handle = null;
		return this;
	}

	typeof(this) refer(SDL_GPUTexture* texture_ref) pure nothrow @nogc @safe
	{
		this.texture_handle = texture_ref;
		return this;
	}

	typeof(this) unrefer() pure nothrow @nogc @safe
	{
		this.texture_handle = null;
		return this;
	}
}
