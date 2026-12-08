module dulse_sdl.graphics.resource.texture.swapchain_texture;

import sdl.gpu;
import dulse_sdl.graphics.command;
import dulse_sdl.graphics.core;
import dulse_sdl.graphics.desc;
import dulse_sdl.graphics.resource.texture;
import dulse_sdl.video.window;
import dulse_sdl.core.util;

final class GpuSwapchainTexture : GpuAbstractTexture
{
	Window window;

	this(GpuDevice device, Window window) pure nothrow @nogc @safe
	{
		super(device);
		this.window = window;
		return;
	}

	typeof(this) acquire(GpuCommandBuffer command_buffer) @trusted
	{
		SDL_WaitAndAcquireGPUSwapchainTexture(
			command_buffer.handle,
			this.window.handle,
			&(this.texture_handle),
			&(this._width),
			&(this._height),
		)
			.expect_sdl("failed to acquire swapchain texture");
		this._format = this.get_format();
		return this;
	}

	override typeof(this) release() nothrow @nogc @safe
	{
		this.texture_handle = null;
		return this;
	}

	typeof(this) set(
		in GpuSwapchainComposition composition,
		in GpuPresentMode present_mode = GpuPresentMode.immediate,
	) @trusted
	in (this.device.is_valid)
	in (this.window.is_valid)
	{
		SDL_SetGPUSwapchainParameters(
			this.device.handle,
			this.window.handle,
			cast(SDL_GPUSwapchainComposition) composition,
			cast(SDL_GPUPresentMode) present_mode,
		)
			.expect_sdl("failed to get swapchain params");
		return this;
	}

	GpuTextureFormat get_format() nothrow @nogc @trusted
	in (this.device.is_valid)
	in (this.window.is_valid)
	{
		return cast(GpuTextureFormat) SDL_GetGPUSwapchainTextureFormat(
			this.device.handle, this.window.handle
		);
	}

	bool get_composition(in GpuSwapchainComposition composition) nothrow @nogc @trusted
	in (this.device.is_valid)
	in (this.window.is_valid)
	{
		return SDL_WindowSupportsGPUSwapchainComposition(
			this.device.handle,
			this.window.handle,
			cast(SDL_GPUSwapchainComposition) composition,
		);
	}
}
