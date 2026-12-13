module dulse_sdl.graphics.resource.buffer.transfer_buffer;

import sdl.gpu;
import dulse_core.core.meta;
import dulse_core.graphics.resource;
import dulse_sdl.graphics.core;
import dulse_sdl.graphics.desc;
import dulse_sdl.graphics.resource;
import dulse_sdl.video.surface;

import std.exception : enforce;
import std.algorithm : map, sum;
import std.traits : isArray;
import core.stdc.string : memcpy;

class GpuTransferBuffer(Derived) : GpuResource!(GpuTransferBuffer)
{
	SDL_GPUTransferBuffer* buffer_handle;
	uint _size;
	void* transfer_ptr;

	this(GpuDevice device) pure nothrow @nogc @safe
	{
		super(device);
		return;
	}

	~this()
	{
		this.release();
		return;
	}

	@property inout(SDL_GPUTransferBuffer*) handle() inout pure nothrow @nogc @safe
	{
		return this.buffer_handle;
	}

	@property inout(uint) size() inout pure nothrow @nogc @safe
	{
		return this._size;
	}

	Derived create_by_info(const ref GpuTransferBufferCreateInfo create_info) @trusted
	{
		this._size = create_info.size;
		this.buffer_handle = SDL_CreateGPUTransferBuffer(
			this.device.handle, cast(SDL_GPUTransferBufferCreateInfo*)&create_info
		);
		enforce(this.buffer_handle !is null);
		return cast(Derived) this;
	}

	Derived create_by_size(in uint size) @trusted
	{
		this._size = size;
		SDL_GPUTransferBufferCreateInfo create_info = {
			usage: SDL_GPU_TRANSFERBUFFERUSAGE_UPLOAD,
			size: size,
		};
		this.buffer_handle = SDL_CreateGPUTransferBuffer(this.device.handle, &create_info);
		enforce(this.buffer_handle !is null);
		return cast(Derived) this;
	}

	Derived release() nothrow @nogc @trusted
	{
		if (this.buffer_handle is null || this.device.handle is null)
		{
			return cast(Derived) this;
		}
		SDL_ReleaseGPUTransferBuffer(this.device.handle, this.handle);
		this.buffer_handle = null;
		return cast(Derived) this;
	}

	Derived map(in bool cycle = false) @trusted
	in (this.handle !is null)
	in (this.device.handle !is null)
	{
		this.transfer_ptr = cast(void*) SDL_MapGPUTransferBuffer(
			this.device.handle, this.handle, cycle,
		);
		enforce(this.transfer_ptr !is null);
		return cast(Derived) this;
	}

	Derived unmap() nothrow @nogc @trusted
	in (this.handle !is null)
	in (this.device.handle !is null)
	{
		SDL_UnmapGPUTransferBuffer(this.device.handle, this.handle,);
		this.transfer_ptr = null;
		return cast(Derived) this;
	}

	Derived set_data(Type)(
		Type[] set_data,
		in size_t write_offset = 0,
	) nothrow @nogc @trusted
	in (this.transfer_ptr !is null)
	in (Type.sizeof * set_data.length <= uint.max)
	in (write_offset + (Type.sizeof * set_data.length) <= this.size)
	{
		memcpy(
			transfer_ptr + write_offset,
			cast(void*) set_data,
			Type.sizeof * set_data.length
		);
		return cast(Derived) this;
	}

	Derived set_data(Type)(
		Type[] set_data,
		in size_t write_offset,
		in ulong set_size,
	) nothrow @nogc @trusted
	in (this.transfer_ptr !is null)
	in (Type.sizeof * set_data.length <= uint.max)
	in (set_size <= uint.max)
	in (set_size <= this.size)
	{
		memcpy(
			transfer_ptr + write_offset,
			cast(void*) set_data,
			set_size
		);
		return cast(Derived) this;
	}
}

class GpuBufferTransferBuffer : GpuTransferBuffer!(GpuBufferTransferBuffer)
{
	this(GpuDevice device) pure nothrow @nogc @safe
	{
		super(device);
		return;
	}

	typeof(this) create(in GpuTransferBufferCreateInfo create_info) @trusted
	{
		super.create_by_info(create_info);
		return this;
	}

	typeof(this) create(in size_t size) @trusted
	in (size <= uint.max)
	{
		this.create_by_size(cast(uint) size);
		return this;
	}
	/// Type[] -> length,(12-byte padding),array
	/// the function is temporal implement.
	typeof(this) set_array(Type)(
		Type[] array_data
	) nothrow @nogc @trusted
	in (this.transfer_ptr !is null)
	in (Type.sizeof * array_data.length <= this._size)
	{
		scope uint _count;
		_count = cast(uint) array_data.length;
		memcpy(
			transfer_ptr,
			&_count,
			4,
		);
		memcpy(
			transfer_ptr + 16,
			array_data.ptr,
			Type.sizeof * array_data.length,
		);
		return this;
	}

	typeof(this) set(Type)(Type[] data, in size_t write_offset) nothrow @nogc @trusted
	in (this !is null)
	in (this.buffer_handle !is null)
	in (write_offset + (Type.sizeof * data.length) <= this.size)
	{
		super.set_data(data, write_offset);
		return this;
	}

	typeof(this) set(Type)(
		Type[] data, in size_t write_offset, in size_t write_size
	) nothrow @nogc @trusted
	in (this !is null)
	in (this.buffer_handle !is null)
	in (write_offset + (Type.sizeof * data.length) <= this.size)
	{
		super.set_data(data, write_offset, write_size);
		return this;
	}
}

class GpuTextureTransferBuffer : GpuTransferBuffer!(GpuTextureTransferBuffer)
{
	this(GpuDevice device) pure nothrow @nogc @safe
	{
		super(device);
		return;
	}

	typeof(this) create(
		const ref GpuTransferBufferCreateInfo create_info
	) @trusted
	{
		super.create_by_info(create_info);
		return this;
	}

	typeof(this) create(in size_t size) @trusted
	in (size <= uint.max)
	{
		super.create_by_size(cast(uint) size);
		return this;
	}

	typeof(this) set(const ref Surface surface) nothrow @nogc @trusted
	in (this !is null)
	in (this.buffer_handle !is null)
	{
		memcpy(
			this.transfer_ptr,
			surface.handle.pixels,
			surface.size,
		);
		return this;
	}
}
