package Texture

import dbg "../Debugger"
import "core:c"
import "core:fmt"
import "core:image/netpbm"
import "core:log"
import "core:path/filepath"
import "core:strings"
import gl "vendor:OpenGL"
import stbi "vendor:stb/image"

Texture :: struct {
	ImagePath:    string,
	RendererID:   u32,
	Buffer:       [^]byte,
	Height:       int,
	Width:        int,
	BitsPerPixel: int,
	Slot:         u32,
}

New :: proc(image_file_path: string, slot: u32 = 0) -> Texture {
	abs_path, ok := filepath.abs(image_file_path)
	if !ok {
		log.warn("Invalid Image Path")
		return {}
	}

	stbi.set_flip_vertically_on_load(1)

	img_width, img_height, n_color_channels: c.int
	bytes := stbi.load(
		strings.clone_to_cstring(abs_path),
		&img_width,
		&img_height,
		&n_color_channels,
		4,
	)
	defer stbi.image_free(bytes)

	texture_id: u32
	gl.GenTextures(1, &texture_id);dbg.GL_Check()
	gl.BindTexture(gl.TEXTURE_2D, texture_id);dbg.GL_Check()
	defer gl.BindTexture(gl.TEXTURE_2D, 0);dbg.GL_Check()

	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_MIN_FILTER, gl.LINEAR);dbg.GL_Check()
	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_MAG_FILTER, gl.LINEAR);dbg.GL_Check()
	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_S, gl.CLAMP_TO_EDGE);dbg.GL_Check()
	gl.TexParameteri(gl.TEXTURE_2D, gl.TEXTURE_WRAP_T, gl.CLAMP_TO_EDGE);dbg.GL_Check()

	gl.TexImage2D(
		gl.TEXTURE_2D,
		0,
		gl.RGBA,
		img_width,
		img_height,
		0,
		gl.RGBA,
		gl.UNSIGNED_BYTE,
		bytes,
	);dbg.GL_Check()

	texture := Texture {
		ImagePath    = abs_path,
		RendererID   = texture_id,
		Buffer       = bytes,
		Width        = int(img_height),
		Height       = int(img_width),
		BitsPerPixel = int(n_color_channels),
		Slot         = slot,
	}

	return texture
}

Delete :: proc(texture: ^Texture) {
	delete(texture.ImagePath)
	gl.DeleteTextures(1, &texture.RendererID);dbg.GL_Check()
}

Bind :: proc(texture: ^Texture) {
	gl.ActiveTexture(gl.TEXTURE0 + texture.Slot);dbg.GL_Check()
	gl.BindTexture(gl.TEXTURE_2D, texture.RendererID);dbg.GL_Check()
}

Unbind :: proc() {
	gl.BindTexture(gl.TEXTURE_2D, 0);dbg.GL_Check()
}
