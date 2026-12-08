module dulse_sdl.graphics.resource.buffer.buffer_abstract;

import sdl.gpu;
import dulse_sdl.graphics.core;
import dulse_sdl.graphics.desc;
import dulse_sdl.graphics.resource;
import std.exception : enforce;

abstract class GpuBuffer : GpuResource!(GpuBuffer), IGpuResourceUpload
{
	private SDL_GPUBuffer* buffer_handle;
	protected size_t _count, _stride;

	this(GpuDevice device) pure nothrow @nogc @safe
	{
		super(device);
		return;
	}

	~this()
	{
		return;
	}

public:
	@property inout(SDL_GPUBuffer*) handle() inout pure nothrow @nogc @safe
	{
		return this.buffer_handle;
	}

	@property uint count() pure nothrow @nogc @safe
	{
		return cast(uint) this._count;
	}

	@property uint stride() pure nothrow @nogc @safe
	in (this._stride != 0)
	{
		return cast(uint) this._stride;
	}

	@property uint size() pure nothrow @nogc @safe
	{
		return cast(uint)(this._count * this._stride);
	}

	typeof(this) release() nothrow @nogc @trusted
	{
		if (this.buffer_handle is null || this.device.handle is null)
		{
			return this;
		}
		SDL_ReleaseGPUBuffer(this.device.handle, this.handle);
		this.buffer_handle = null;
		return this;
	}

protected:
	typeof(this) create_by_size(
		in GpuBufferUsageFlags usage_flags,
		in size_t size,
	) @trusted
	in (this.device.handle !is null)
	in (size <= uint.max)
	{
		SDL_GPUBufferCreateInfo buffer_create_info;
		//this._size = size;
		buffer_create_info = SDL_GPUBufferCreateInfo(
			cast(SDL_GPUBufferUsageFlags) usage_flags, cast(uint) size,
		);
		this.buffer_handle = SDL_CreateGPUBuffer(
			this.device.handle, &buffer_create_info
		);
		enforce(this.buffer_handle !is null);
		return this;
	}

	typeof(this) create(
		in GpuBufferUsageFlags usage_flags,
		in size_t count,
		in size_t stride,
	) @trusted
	{
		GpuBufferCreateInfo buffer_create_info;
		this._count = count;
		this._stride = stride;
		buffer_create_info = GpuBufferCreateInfo(
			usage_flags, cast(uint)(count * stride),
		);
		this.buffer_handle = SDL_CreateGPUBuffer(
			this.device.handle,
			cast(SDL_GPUBufferCreateInfo*)&buffer_create_info
		);
		enforce(this.buffer_handle !is null);
		return this;
	}
}
