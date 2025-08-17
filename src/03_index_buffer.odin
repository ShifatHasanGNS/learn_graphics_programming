package main

import "Engine/Debugger"
import "core:log"
import "core:os"
import "core:strings"
import gl "vendor:OpenGL"
import "vendor:glfw"

_03_VERT_SHADER_FILE: string : "shaders/01_triangle/shader.vert.glsl"
_03_FRAG_SHADER_FILE: string : "shaders/01_triangle/shader.frag.glsl"

_03_index_buffer :: proc(window: glfw.WindowHandle) {
	// Vertex(2) = Position(2)
	vertex_array := [?]f32 {
		-0.5, -0.5, // 0
		 0.5, -0.5, // 1
		 0.5,  0.5, // 2
		-0.5,  0.5, // 3
	}

	index_array := [?]u32 {
		0, 1, 2, // 0
		2, 3, 0, // 1
	}

	n_triangles: i32 = 2
	n_per_vertex: i32 = 2
	n_vertices: i32 = 6


	vao, vbo, ibo: u32

	gl.GenVertexArrays(1, &vao)
	defer gl.DeleteVertexArrays(1, &vao)
	gl.BindVertexArray(vao)
	defer gl.BindVertexArray(0)

	gl.GenBuffers(1, &vbo)
	defer gl.DeleteBuffers(1, &vbo)
	gl.BindBuffer(gl.ARRAY_BUFFER, vbo)
	defer gl.BindBuffer(gl.ARRAY_BUFFER, 0)
	gl.BufferData(gl.ARRAY_BUFFER, size_of(vertex_array), &vertex_array, gl.STATIC_DRAW)

	gl.GenBuffers(1, &ibo)
	defer gl.DeleteBuffers(1, &ibo)
	gl.BindBuffer(gl.ELEMENT_ARRAY_BUFFER, ibo)
	defer gl.BindBuffer(gl.ELEMENT_ARRAY_BUFFER, 0)
	gl.BufferData(gl.ELEMENT_ARRAY_BUFFER, size_of(index_array), &index_array, gl.STATIC_DRAW)

	gl.VertexAttribPointer(
		0,
		n_per_vertex,
		gl.FLOAT,
		gl.FALSE,
		n_per_vertex * size_of(f32),
		0 * size_of(f32),
	)
	gl.EnableVertexAttribArray(0)


	vert_shader_src := load_shader_src(_03_VERT_SHADER_FILE)
	frag_shader_src := load_shader_src(_03_FRAG_SHADER_FILE)
	shader_program_id := create_shader_program(vert_shader_src, frag_shader_src)
	defer delete_shader_program(shader_program_id)
	gl.UseProgram(shader_program_id)


	for !glfw.WindowShouldClose(window) {
		gl.Clear(gl.COLOR_BUFFER_BIT)

		gl.DrawElements(gl.TRIANGLES, n_vertices, gl.UNSIGNED_INT, nil);Debugger.GL_Check()

		glfw.SwapBuffers(window)
		glfw.PollEvents()
	}
}

// Backward Compatible
@(private = "file")
load_shader_src :: proc(shader_file_src: string) -> (shader_data: string) {
	shader_data = ""
	shader_data_bytes, ok := os.read_entire_file(shader_file_src)
	if !ok do log.panic("Failed to Load Shader File or the File is Empty")
	shader_data = string(shader_data_bytes)
	return shader_data
}

@(private = "file")
compile_shader :: proc(shader_type: gl.Shader_Type, shader_src: string) -> (shader_id: u32) {
	shader_id = 0

	if shader_type != .VERTEX_SHADER && shader_type != .FRAGMENT_SHADER do log.panic("Invalid Shader Type")

	shader_id = gl.CreateShader(u32(shader_type))
	shader_data := strings.clone_to_cstring(shader_src)

	gl.ShaderSource(shader_id, 1, &shader_data, nil)
	gl.CompileShader(shader_id)

	result: i32
	gl.GetShaderiv(shader_id, gl.COMPILE_STATUS, &result)

	if result == 0 {
		length: i32
		gl.GetShaderiv(shader_id, gl.INFO_LOG_LENGTH, &length)
		message := make([^]u8, length)
		gl.GetShaderInfoLog(shader_id, length, &length, message)
		shader_name: string = "Vertex" if shader_type == .VERTEX_SHADER else "Fragment"
		log.panicf("Failed to Compile '%s Shader'\n%s", shader_name, message)
	}

	return shader_id
}

@(private = "file")
create_shader_program :: proc(
	vertex_shader_src: string,
	fragment_shader_src: string,
) -> (
	shader_program_id: u32,
) {
	shader_program_id = 0

	vert_shader_id := compile_shader(.VERTEX_SHADER, vertex_shader_src)
	defer gl.DeleteShader(vert_shader_id)
	frag_shader_id := compile_shader(.FRAGMENT_SHADER, fragment_shader_src)
	defer gl.DeleteShader(frag_shader_id)

	shader_program_id = gl.CreateProgram()

	gl.AttachShader(shader_program_id, vert_shader_id)
	gl.AttachShader(shader_program_id, frag_shader_id)

	gl.LinkProgram(shader_program_id)
	gl.ValidateProgram(shader_program_id)

	return shader_program_id
}

@(private = "file")
delete_shader_program :: proc(shader_program_id: u32) {
	gl.DeleteProgram(shader_program_id)
}
