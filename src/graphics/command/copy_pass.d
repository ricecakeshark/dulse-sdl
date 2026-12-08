module dulse_sdl.graphics.command.copy_pass;

import dulse_sdl.graphics.command;
import dulse_sdl.graphics.desc;
import dulse_sdl.graphics.resource.buffer;
import dulse_sdl.graphics.resource.texture;
import sdl.gpu;

struct GpuCopyPass
{
	private SDL_GPUCopyPass* pass_handle;
	private GpuCommandBuffer command_buffer;

	@disable this(this);

	this(GpuCommandBuffer command_buffer) pure nothrow @nogc @safe
	{
		this.command_buffer = command_buffer;
		return;
	}

	invariant
	{
		// this.pass_handle may be null
		assert(this.command_buffer !is null);
	}

	@property bool is_valid() pure nothrow @nogc @safe
	{
		return (this.pass_handle !is null);
	}

	@property inout(SDL_GPUCopyPass*) handle() inout pure nothrow @nogc @safe
	{
		return this.pass_handle;
	}

	ref typeof(this) begin() return scope nothrow @nogc @trusted
	in (command_buffer.handle !is null)
	{
		this.pass_handle = SDL_BeginGPUCopyPass(this.command_buffer.handle);
		return this;
	}

	ref typeof(this) end() return scope nothrow @nogc @trusted
	{
		SDL_EndGPUCopyPass(this.pass_handle);
		this.pass_handle = null;
		return this;
	}
	// upload buffer
	ref typeof(this) upload(
		in GpuTransferBufferLocation buffer_location,
		in GpuBufferRegion buffer_region,
	) return scope nothrow @nogc @trusted
	{
		SDL_UploadToGPUBuffer(
			this.handle,
			cast(SDL_GPUTransferBufferLocation*)&buffer_location,
			cast(SDL_GPUBufferRegion*)&buffer_region,
			false
		);
		return this;
	}
	// upload buffer list
	ref typeof(this) upload(
		GpuBufferTransferBuffer transfer_buffer,
		GpuBuffer[] buffer_list...
	) return scope nothrow @nogc @trusted
	{
		GpuTransferBufferLocation buffer_location;
		buffer_location = GpuTransferBufferLocation(transfer_buffer);
		foreach (ref buffer; buffer_list)
		{
			scope GpuBufferRegion buffer_region;
			buffer_region = GpuBufferRegion(buffer, 0u, buffer.size);
			SDL_UploadToGPUBuffer(
				this.handle,
				cast(SDL_GPUTransferBufferLocation*)&buffer_location,
				cast(SDL_GPUBufferRegion*)&buffer_region,
				false,
			);
			buffer_location.offset += buffer.size;
		}
		return this;
	}
	// upload texture list
	ref typeof(this) upload(
		GpuTextureTransferBuffer transfer_buffer,
		GpuTexture[] texture_list...
	) return scope nothrow @nogc @trusted
	{
		scope GpuTextureTransferInfo transfer_info;
		transfer_info = GpuTextureTransferInfo(transfer_buffer);
		foreach (ref texture; texture_list)
		{
			scope GpuTextureRegion texture_region;
			texture_region = GpuTextureRegion(texture);
			SDL_UploadToGPUTexture(
				this.handle,
				cast(SDL_GPUTextureTransferInfo*)&transfer_info,
				cast(SDL_GPUTextureRegion*)&texture_region,
				false,
			);
			transfer_info.offset += texture.size;
		}
		return this;
	}
	// upload texture
	ref typeof(this) upload(
		in GpuTextureTransferInfo transfer_info,
		in GpuTextureRegion texture_region,
	) return scope nothrow @nogc @trusted
	{
		SDL_UploadToGPUTexture(
			this.handle,
			cast(SDL_GPUTextureTransferInfo*)&transfer_info,
			cast(SDL_GPUTextureRegion*)&texture_region,
			false,
		);
		return this;
	}
}
