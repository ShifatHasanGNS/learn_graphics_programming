package main

import ib "Engine/IndexBuffer"
import "Engine/Renderer"
import sd "Engine/Shader"
import va "Engine/VertexArray"
import vb "Engine/VertexBuffer"
import vbl "Engine/VertexBufferLayout"
import gl "vendor:OpenGL"
import "vendor:glfw"

_04_SHADER_FILE: string : "shaders/03_square.shader"

_04_uniform_buffer :: proc(window: glfw.WindowHandle) {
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

	vao := va.New()

	vbo := vb.New(&vertex_array, size_of(vertex_array))
	defer vb.Delete(&vbo)

	layout := vbl.New()
	defer vbl.Delete(&layout)
	vbl.Push(&layout, f32, 2, false)
	va.AddBuffer(&vao, &vbo, &layout)

	ibo := ib.New(&index_array, len(index_array))
	shader := sd.New(_04_SHADER_FILE)

	red: f32 = 0
	inc: f32 = 0.05

	renderer := Renderer.New(&vao, &ibo, nil, &shader)
	defer Renderer.Delete(&renderer)

	for !glfw.WindowShouldClose(window) {
		if red > 1.0 do inc = -0.01
		else if red < 0.0 do inc = 0.01
		red += inc

		sd.SetUniform(&shader, "u_Color", red, 0.3, 0.8, 1.0)

		Renderer.Draw(&renderer)

		glfw.SwapBuffers(window)
		glfw.PollEvents()
	}
}
