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

_07_SHADER_FILE: string : "shaders/04_cat.shader"
_07_TEXTURE_FILE: string : "textures/cat.png"

_07_mvp :: proc(window: glfw.WindowHandle) {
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
	texture := tx.New(_07_TEXTURE_FILE, 0)
	shader := sd.New(_07_SHADER_FILE)

	gl.Enable(gl.BLEND);dbg.GL_Check()
	gl.BlendFunc(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA);dbg.GL_Check()

	proj := la.matrix_ortho3d_f32(-2, 2, -1.5, 1.5, -1, 1)
	view := la.matrix4_translate_f32({0.75, 0, 0})
	model := la.matrix4_translate_f32({0, 0.75, 0})

	mvp := proj * view * model

	sd.SetUniform(&shader, "u_MVP", &mvp)
	sd.SetUniform(&shader, "u_Texture", 0)

	renderer := rn.New(&vao, &ibo, &texture, &shader)
	defer rn.Delete(&renderer)

	for !glfw.WindowShouldClose(window) {
		rn.Draw(&renderer)

		glfw.SwapBuffers(window)
		glfw.PollEvents()
	}
}
