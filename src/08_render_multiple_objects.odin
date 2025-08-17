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

_08_SHADER_FILE: string : "shaders/04_cat.shader"
_08_TEXTURE_FILE: string : "textures/cat.png"

_08_render_multiple_objects :: proc(window: glfw.WindowHandle) {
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
	texture := tx.New(_08_TEXTURE_FILE, 0)
	shader := sd.New(_08_SHADER_FILE)

	sd.SetUniform(&shader, "u_Texture", 0)

	gl.Enable(gl.BLEND);dbg.GL_Check()
	gl.BlendFunc(gl.SRC_ALPHA, gl.ONE_MINUS_SRC_ALPHA);dbg.GL_Check()

	renderer := rn.New(&vao, &ibo, &texture, &shader)
	defer rn.Delete(&renderer)

	proj := la.matrix_ortho3d_f32(-4, 4, -3, 3, -1, 1)
	view := la.matrix4_translate_f32({0, 0, 0})

	for !glfw.WindowShouldClose(window) {
		rn.Clear()

		{
			model := la.matrix4_translate_f32({0.75, 0, 0})
			mvp := proj * view * model
			sd.SetUniform(&shader, "u_MVP", &mvp)
			rn.Draw(&renderer)
		}

		{
			model := la.matrix4_translate_f32({-0.75, 0, 0})
			mvp := proj * view * model
			sd.SetUniform(&shader, "u_MVP", &mvp)
			rn.Draw(&renderer)
		}

		glfw.SwapBuffers(window)
		glfw.PollEvents()
	}
}
