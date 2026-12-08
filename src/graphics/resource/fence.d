module dulse_sdl.graphics.resource.fence;

import sdl.gpu;
import dulse_sdl.core;
import dulse_sdl.graphics.core.device;
import dulse_sdl.graphics.resource.resource;
import std.exception : enforce;

class GpuFence : GpuResource!(GpuFence)
{
	private SDL_GPUFence* fence_handle;

	this(GpuDevice device)
	{
		super(device);
		return;
	}

	~this()
	{
		return;
	}

	@property SDL_GPUFence* handle()
	{
		return this.fence_handle;
	}

	typeof(this) wrap(SDL_GPUFence* fence_handle) nothrow @nogc @trusted
	in (this.device !is null)
	{
		this.fence_handle = fence_handle;
		return this;
	}

	typeof(this) release()
	{
		if (this.device.handle is null)
		{
			return this;
		}
		if (this.device.handle !is null)
		{
			SDL_ReleaseGPUFence(this.device.handle, this.fence_handle);
			this.fence_handle = null;
		}
		return this;
	}

	bool query()
	{
		enforce(this.fence_handle !is null);
		return SDL_QueryGPUFence(this.device.handle, this.fence_handle);
	}

	typeof(this) wait()
	{
		SDL_WaitForGPUFences(
			this.device.handle,
			true,
			&[this.fence_handle][0],
			1u,
		).catch_sdl_error();
		return this;
	}
}
