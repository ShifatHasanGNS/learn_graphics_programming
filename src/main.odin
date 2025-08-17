package main

import dbg "Engine/Debugger"
import "base:runtime"
import "core:fmt"
import "core:log"
import "core:strings"
import gl "vendor:OpenGL"
import "vendor:glfw"

WINDOW_WIDTH :: 800
WINDOW_HEIGHT :: 600
WINDOW_TITLE :: "Odin | OpenGL | GLFW"

main :: proc() {
	context.logger = log.create_console_logger()

	if !glfw.Init() do log.panic("Failed to Initialize GLFW")
	defer glfw.Terminate()

	glfw.WindowHint(glfw.CONTEXT_VERSION_MAJOR, 3)
	glfw.WindowHint(glfw.CONTEXT_VERSION_MINOR, 3)
	glfw.WindowHint(glfw.RESIZABLE, glfw.TRUE)
	glfw.WindowHint(glfw.OPENGL_PROFILE, glfw.OPENGL_CORE_PROFILE)
	glfw.WindowHint(glfw.OPENGL_FORWARD_COMPAT, glfw.TRUE)
	glfw.WindowHint(glfw.OPENGL_DEBUG_CONTEXT, gl.TRUE)

	window := glfw.CreateWindow(WINDOW_WIDTH, WINDOW_HEIGHT, WINDOW_TITLE, nil, nil)
	if window == nil do log.panic("Failed to Create GLFW Window")

	defer glfw.DestroyWindow(window)
	glfw.MakeContextCurrent(window)

	glfw.SwapInterval(1) // for Smoother Refresh Rate

	gl.load_up_to(3, 3, glfw.gl_set_proc_address)
	gl.Viewport(0, 0, WINDOW_WIDTH, WINDOW_HEIGHT)

	dbg.GL_Clear_Errors()

	// fmt.eprintfln("\nOpenGL Version: %s", gl.GetString(gl.VERSION))
	// fmt.eprintfln("  GLFW Version: %s\n", glfw.GetVersionString())

	// _01_triangle(window)
	// _02_square(window)
	// _03_index_buffer(window)
	// _04_uniform_buffer(window)
	// _05_texture(window)
	// _06_blending(window)
	// _07_mvp(window)
	// _08_render_multiple_objects(window)
	_09_batch_rendering(window)
}
