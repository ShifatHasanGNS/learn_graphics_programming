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

_09_SHADER_FILE: string : "shaders/05_triangle.shader"

_09_batch_rendering :: proc(window: glfw.WindowHandle) {
	// Vertex(4) = Position(2) + Color(4)
	vertex_array := [?]f32 {
	  // Triangle 0
	  -0.75, -0.25, 0.5, 0.4, 0.1, 1.0,
	  -0.25, -0.25, 0.5, 0.4, 0.1, 1.0,
	  -0.50,  0.25, 0.5, 0.4, 0.1, 1.0,
    // Triangle 1
	   0.25,  0.25, 0.1, 0.5, 0.4, 1.0,
	   0.75,  0.25, 0.1, 0.5, 0.4, 1.0,
	   0.50, -0.25, 0.1, 0.5, 0.4, 1.0,
	}

	index_array := [?]u32 {
		0, 1, 2, // 0                   
		3, 4, 5, // 1
	}
               
	vao := va.New()

	vbo := vb.New(&vertex_array, size_of(vertex_array))
	defer vb.Delete(&vbo)

	layout := vbl.New()
	defer vbl.Delete(&layout)
	vbl.Push(&layout, f32, 2, false)
	vbl.Push(&layout, f32, 4, false)
	va.AddBuffer(&vao, &vbo, &layout)

	ibo := ib.New(&index_array, len(index_array))
	shader := sd.New(_09_SHADER_FILE)

	renderer := rn.New(&vao, &ibo, nil, &shader)
	defer rn.Delete(&renderer)
                            
	for !glfw.WindowShouldClose(window) {
		rn.Clear()

		rn.Draw(&renderer)

		glfw.SwapBuffers(window)
		glfw.PollEvents()
	}
}
