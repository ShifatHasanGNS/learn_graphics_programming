package main

// core
import la "core:math/linalg"
// vendor
import gl "vendor:OpenGL"
import "vendor:glfw"
// Engine
import dbg "Engine/Debugger"
import ib "Engine/IndexBuffer"
import rn "Engine/Renderer"
import sd "Engine/Shader"
import tx "Engine/Texture"
import va "Engine/VertexArray"
import vb "Engine/VertexBuffer"
import vbl "Engine/VertexBufferLayout"

_05_SHADER_FILE: string : "shaders/04_cat.shader"
_05_TEXTURE_FILE: string : "textures/cat.png"

_05_texture :: proc(window: glfw.WindowHandle) {
	// Vertex(4) = Position(2) + Texture(2)
	vertex_array := [?]f32 {
		-0.5,
		-0.5,
		0.0,
		0.0, // 0
		0.5,
		-0.5,
		1.0,
		0.0, // 1
		0.5,
		0.5,
		1.0,
		1.0, // 2
		-0.5,
		0.5,
		0.0,
		1.0, // 3
	}

	index_array := [?]u32 {
		0,
		1,
		2, // 0
		2,
		3,
		0, // 1
	}

	vao := va.New()

	vbo := vb.New(&vertex_array, size_of(vertex_array))
	defer vb.Delete(&vbo)

	layout := vbl.New()
	defer vbl.Delete(&layout)
	vbl.Push(&layout, f32, 2, false)
	vbl.Push(&layout, f32, 2, false)
	va.AddBuffer(&vao, &vbo, &layout)

	ibo := ib.New(&index_array, len(index_array))
	texture := tx.New(_05_TEXTURE_FILE, 0)
	shader := sd.New(_05_SHADER_FILE)

	sd.SetUniform(&shader, "u_Texture", 0)

	// Set MVP matrix to identity manually
	mvp: la.Matrix4f32
	mvp[0][0] = 1.0
	mvp[1][1] = 1.0
	mvp[2][2] = 1.0
	mvp[3][3] = 1.0
	sd.SetUniform(&shader, "u_MVP", &mvp)

	gl.BlendFunc(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA);dbg.GL_Check()
	gl.Enable(gl.BLEND);dbg.GL_Check()

	renderer := rn.New(&vao, &ibo, &texture, &shader)
	defer rn.Delete(&renderer)

	for !glfw.WindowShouldClose(window) {
		rn.Draw(&renderer)

		glfw.SwapBuffers(window)
		glfw.PollEvents()
	}
}
