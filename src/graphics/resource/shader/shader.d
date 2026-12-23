module dulse_sdl.graphics.resource.shader.shader;

import sdl.error, sdl.gpu;
import dulse_sdl.graphics;
import std.array : join;
import std.exception : enforce;
import std.file : isFile, read;
import std.format : format;
import std.path : buildPath, extension;
import std.string : fromStringz, toStringz;

immutable shader_dir = "shader";
immutable build_dir = "build";
immutable dxil_dir = "dxil";
immutable spirv_dir = "spirv";
immutable msl_dir = "msl";

abstract class GpuShader(Derived) : GpuResource!(GpuShader)
{
	SDL_GPUShader* shader_handle;

	this(GpuDevice device) pure nothrow @nogc @safe
	{
		super(device);
		return;
	}

	~this()
	{
		return;
	}

	@property inout(SDL_GPUShader*) handle() inout pure nothrow @nogc @safe
	{
		return this.shader_handle;
	}

	protected Derived create(GpuShaderCreateInfo shader_create_info) @trusted
	{
		this.shader_handle = SDL_CreateGPUShader(
			this.device.handle, cast(const(SDL_GPUShaderCreateInfo)*)&shader_create_info
		);
		enforce(this.shader_handle !is null, SDL_GetError().fromStringz());
		return cast(Derived) this;
	}

	Derived release() nothrow @nogc @trusted
	{
		if (this.shader_handle is null || this.device.handle is null)
		{
			return cast(Derived) this;
		}
		SDL_ReleaseGPUShader(this.device.handle, this.shader_handle);
		this.shader_handle = null;
		return cast(Derived) this;
	}
}

final class GpuVertexShader : GpuShader!(GpuVertexShader)
{
	this(GpuDevice device) pure nothrow @nogc @safe
	{
		super(device);
		return;
	}

	typeof(this) create(
		ShaderFile shader_file,
		in GpuShaderArguments shader_args
	) @trusted
	{
		GpuShaderCreateInfo shader_create_info = GpuShaderCreateInfo(
			shader_file,
			shader_args,
		);
		super.create(shader_create_info);
		return this;
	}
}

final class GpuFragmentShader : GpuShader!(GpuVertexShader)
{
	this(GpuDevice device) pure nothrow @nogc @safe
	{
		super(device);
		return;
	}

	typeof(this) create(
		ShaderFile shader_file,
		in GpuShaderArguments shader_args
	) @trusted
	{
		GpuShaderCreateInfo shader_create_info = GpuShaderCreateInfo(
			shader_file,
			shader_args,
		);
		super.create(shader_create_info);
		return this;
	}
}

struct ShaderFile
{
	GpuShaderFormat frontend_format = GpuShaderFormat.invalid;
	GpuShaderStage shader_stage;
	public string entry_point;
	public ubyte[] code;

	this(string file_name, in GpuShaderFormat backend_formats) @safe
	{
		this.code = read_shader_binary(build_shader_path(file_name, backend_formats));
		return;
	}

	this(
		ubyte[] code,
		GpuShaderFormat frontend_format,
		GpuShaderStage shader_stage,
		string entry_point = "main",
	) @safe
	{
		this.code = code;
		this.frontend_format = frontend_format;
		this.shader_stage = shader_stage;
		this.entry_point = entry_point;
		return;
	}

	string build_shader_path(string file_name, in GpuShaderFormat backend_formats) @trusted
	{
		scope string shader_uri;
		scope string path_to_shader;
		scope string shader_ext;
		if (backend_formats & GpuShaderFormat.spirv)
		{
			path_to_shader = buildPath(shader_dir, build_dir, spirv_dir);
			shader_ext = ".spv";
			frontend_format = GpuShaderFormat.spirv;
			entry_point = "main";
		}
		else if (backend_formats & GpuShaderFormat.msl)
		{
			path_to_shader = buildPath(shader_dir, build_dir, msl_dir);
			shader_ext = ".msl";
			frontend_format = GpuShaderFormat.msl;
			entry_point = "main0";
		}
		else if (backend_formats & GpuShaderFormat.dxil)
		{
			path_to_shader = buildPath(shader_dir, build_dir, dxil_dir);
			shader_ext = ".dxil";
			frontend_format = GpuShaderFormat.dxil;
			entry_point = "main";
		}
		else
		{
			enforce(false, "unrecognized backend shader format");
		}
		shader_uri = buildPath(path_to_shader, file_name ~ shader_ext);

		switch (file_name.extension)
		{
		case ".vert":
			shader_stage = GpuShaderStage.vertex;
			break;
		case ".frag":
			shader_stage = GpuShaderStage.fragment;
			break;
		case ".comp":
			break;
		default:
			throw new Exception("cannot set shader_stage");
		}
		return shader_uri;
	}

	protected ubyte[] read_shader_binary(string shader_uri) @trusted
	{
		enforce(isFile(shader_uri));
		return cast(ubyte[]) read(shader_uri);
	}
}
