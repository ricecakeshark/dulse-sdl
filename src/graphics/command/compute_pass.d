module dulse_sdl.graphics.command.compute_pass;

import sdl.gpu;
import dulse_sdl.graphics.command;
import dulse_sdl.graphics.desc;
import dulse_sdl.graphics.resource.buffer.storage_buffer;
import dulse_sdl.graphics.resource.pipeline;
import dulse_sdl.graphics.resource.texture;

import std.array : array;
import std.algorithm : map;
import std.exception : enforce;
import std.string : fromStringz;

struct GpuComputePass
{
	private SDL_GPUComputePass* pass_handle;
	private GpuCommandBuffer command_buffer;

	//@disable this(this);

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

	@property inout(SDL_GPUComputePass*) handle() inout pure nothrow @nogc @safe
	{
		return this.pass_handle;
	}

	ref typeof(this) begin() return @trusted
	in (this.command_buffer.is_valid)
	in (command_buffer.handle !is null)
	{
		this.pass_handle = SDL_BeginGPUComputePass(
			this.command_buffer.handle,
			null,
			cast(uint) 0u,
			null,
			cast(uint) 0u,
		);
		enforce(this.pass_handle !is null);
		return this;
	}

	ref typeof(this) begin(
		in GpuStorageTextureReadWriteBinding[] texture_binding_list,
	) return @trusted
	in (this.command_buffer.is_valid)
	in (command_buffer.handle !is null)
	in (texture_binding_list.length < uint.max)
	{
		this.pass_handle = SDL_BeginGPUComputePass(
			this.command_buffer.handle,
			cast(SDL_GPUStorageTextureReadWriteBinding*) texture_binding_list.ptr,
			cast(uint) texture_binding_list.length,
			null,
			cast(uint) 0u,
		);
		enforce(this.pass_handle !is null);
		return this;
	}

	ref typeof(this) begin(
		in GpuStorageTextureReadWriteBinding[] texture_binding_list,
		in GpuStorageBufferReadWriteBinding[] buffer_binding_list,
	) return @trusted
	in (this.command_buffer.is_valid)
	in (texture_binding_list.length < uint.max)
	in (buffer_binding_list.length < uint.max)
	{
		this.pass_handle = SDL_BeginGPUComputePass(
			this.command_buffer.handle,
			cast(SDL_GPUStorageTextureReadWriteBinding*) texture_binding_list.ptr,
			cast(uint) texture_binding_list.length,
			cast(SDL_GPUStorageBufferReadWriteBinding*) buffer_binding_list.ptr,
			cast(uint) buffer_binding_list.length,
		);
		enforce(this.pass_handle !is null);
		return this;
	}

	ref typeof(this) end() return
	{
		SDL_EndGPUComputePass(this.pass_handle);
		this.pass_handle = null;
		return this;
	}
	// bind compute pipeline
	ref typeof(this) bind(GpuComputePipeline compute_pipeline) return nothrow @nogc @trusted
	in (this.handle !is null)
	in (compute_pipeline.handle !is null)
	{
		SDL_BindGPUComputePipeline(this.pass_handle, compute_pipeline.handle);
		return this;
	}
	// bind Storage Buffer
	ref typeof(this) bind(
		in uint first_slot,
		in GpuStorageBuffer[] storage_buffer_list...
	) return nothrow @trusted
	in (this.handle !is null)
	{
		SDL_BindGPUComputeStorageBuffers(
			this.handle,
			first_slot,
			cast(SDL_GPUBuffer**) storage_buffer_list
				.map!(buffer => buffer.handle)
				.array.ptr,
			cast(uint) storage_buffer_list.length,
		);
		return this;
	}
	// bind texture sampler
	ref typeof(this) bind(
		in uint first_slot = 0,
		in GpuTextureSamplerBinding[] texture_sampler_binding...
	) return nothrow @nogc @trusted
	in (this.handle !is null)
	in (texture_sampler_binding.length >= 1)
	{
		SDL_BindGPUComputeSamplers(
			this.handle, first_slot,
			cast(SDL_GPUTextureSamplerBinding*) texture_sampler_binding.ptr,
			cast(uint) texture_sampler_binding.length,
		);
		return this;
	}
	// bind texture sampler without slot num
	ref typeof(this) bind(
		in GpuTextureSamplerBinding[] texture_sampler_binding...
	) return nothrow @nogc @trusted
	in (this.handle !is null)
	in (texture_sampler_binding.length >= 1)
	{
		this.bind(0, texture_sampler_binding);
		return this;
	}
	// push uniform data list to compute shader
	ref typeof(this) push(TypeList...)(
		in uint first_slot,
		in TypeList uniform_data_list,
	) return nothrow @nogc @trusted
	in
	{
		assert(this.handle !is null);
		assert(this.command_buffer !is null);
		assert(this.command_buffer.handle !is null);
		// SDL3 limitation (maybe)
		assert(first_slot + uniform_data_list.length <= 4);
	}
	do
	{
		foreach (uint index, uniform_data; uniform_data_list)
		{
			this.push(uniform_data, first_slot + index);
		}
		return this;
	}
	// push uniform data to compute shader
	ref typeof(this) push(Type)(
		in Type compute_uniform_data,
		in uint slot_index = 0
	) nothrow @nogc @trusted
	in
	{
		assert(this.is_valid);
		assert(this.is_valid);
	}
	do
	{
		SDL_PushGPUComputeUniformData(
			this.command_buffer.handle, slot_index,
			cast(const(void*))&compute_uniform_data, Type.sizeof,
		);
		return this;
	}

	ref typeof(this) dispatch(
		in int[3] group_count_list...
	) return nothrow @nogc @trusted
	in (this.handle !is null)
	{
		SDL_DispatchGPUCompute(
			this.handle,
			group_count_list[0],
			group_count_list[1],
			group_count_list[2],
		);
		return this;
	}
}
