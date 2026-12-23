// SPDX-License-Identifier: MIT
/* Render directly into a linear X5 BT.1120 scanout buffer. */
#include <errno.h>
#include <fcntl.h>
#include <signal.h>
#include <stdbool.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <unistd.h>

#include <EGL/egl.h>
#include <EGL/eglext.h>
#include <GLES2/gl2.h>
#include <GLES2/gl2ext.h>
#include <gbm.h>
#include <xf86drm.h>
#include <xf86drmMode.h>
#include <drm_fourcc.h>

#define WIDTH 1280
#define HEIGHT 720

static void fail(const char *msg)
{
	fprintf(stderr, "%s\n", msg);
	exit(EXIT_FAILURE);
}

static void check_egl(int ok, const char *what)
{
	if (!ok) {
		fprintf(stderr, "%s: EGL error %#x\n", what, eglGetError());
		exit(EXIT_FAILURE);
	}
}

static void attach(GLuint program, GLenum type, const char *source)
{
	GLuint shader = glCreateShader(type);
	GLint ok;
	char log[512] = {0};

	glShaderSource(shader, 1, &source, NULL);
	glCompileShader(shader);
	glGetShaderiv(shader, GL_COMPILE_STATUS, &ok);
	if (!ok) {
		glGetShaderInfoLog(shader, sizeof(log), NULL, log);
		fail(log);
	}
	glAttachShader(program, shader);
	glDeleteShader(shader);
}

/* In packed mode ARGB8888 in little-endian memory is B G R A. Emit Y0 Cb Y1 Cr.
 * One invocation produces two pixels, with no intermediate RGB image.
 */
static void draw(bool rgb)
{
	static const GLfloat vertices[] = { -1, -1, 3, -1, -1, 3 };
	static const char fragment[] =
		"precision highp float;\n"
		"uniform bool rgb;\n"
		"void main() {\n"
		"  float i = floor(gl_FragCoord.x / (rgb ? 160.0 : 80.0));\n"
		"  vec3 c = 1.0 - mod(floor(i / vec3(2.,4.,1.)), 2.0);\n"
		"  c *= 1.0 - gl_FragCoord.y / 900.0;\n"
		"  if (rgb) { gl_FragColor = vec4(c,1.); return; }\n"
		"  float y = 16. + dot(c, vec3(65.481,128.553,24.966));\n"
		"  float u = 128. + dot(c, vec3(-37.797,-74.203,112.));\n"
		"  float v = 128. + dot(c, vec3(112.,-93.786,-18.214));\n"
		"  gl_FragColor = vec4(y,u,y,v) / 255.0;\n"
		"}\n";
	GLuint program = glCreateProgram();
	GLint ok;

	attach(program, GL_VERTEX_SHADER,
	       "attribute vec2 p; void main(){ gl_Position=vec4(p,0.,1.); }");
	attach(program, GL_FRAGMENT_SHADER, fragment);
	glBindAttribLocation(program, 0, "p");
	glLinkProgram(program);
	glGetProgramiv(program, GL_LINK_STATUS, &ok);
	if (!ok)
		fail("Shader link failed");
	glUseProgram(program);
	glUniform1i(glGetUniformLocation(program, "rgb"), rgb);
	glViewport(0, 0, rgb ? WIDTH : WIDTH / 2, HEIGHT);
	glDisable(GL_DITHER);
	glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 0, vertices);
	glEnableVertexAttribArray(0);
	glDrawArrays(GL_TRIANGLES, 0, 3);
	/* Finish GPU writes before legacy KMS reads the shared allocation. */
	glFinish();
	if (glGetError() != GL_NO_ERROR)
		fail("GLES draw failed");
	glDeleteProgram(program);
}

static void render(int gpu, int dma, int pitch, bool rgb)
{
	static const EGLint config_attrs[] = {
		EGL_SURFACE_TYPE, EGL_PBUFFER_BIT,
		EGL_RENDERABLE_TYPE, EGL_OPENGL_ES2_BIT, EGL_NONE
	};
	static const EGLint ctx_attrs[] = { EGL_CONTEXT_CLIENT_VERSION, 2, EGL_NONE };
	static const EGLint surface_attrs[] = { EGL_WIDTH, 1, EGL_HEIGHT, 1, EGL_NONE };
	const EGLint image_attrs[] = {
		EGL_WIDTH, rgb ? WIDTH : WIDTH / 2, EGL_HEIGHT, HEIGHT,
		EGL_LINUX_DRM_FOURCC_EXT, DRM_FORMAT_ARGB8888,
		EGL_DMA_BUF_PLANE0_FD_EXT, dma,
		EGL_DMA_BUF_PLANE0_OFFSET_EXT, 0,
		EGL_DMA_BUF_PLANE0_PITCH_EXT, pitch,
		EGL_NONE
	};
	struct gbm_device *gbm = gbm_create_device(gpu);
	PFNEGLCREATEIMAGEKHRPROC create_image;
	PFNEGLDESTROYIMAGEKHRPROC destroy_image;
	PFNGLEGLIMAGETARGETTEXTURE2DOESPROC bind_image;
	EGLDisplay dpy;
	EGLConfig config;
	EGLContext ctx;
	EGLSurface surface;
	EGLImageKHR image;
	EGLint count;
	GLuint tex, fbo;

	if (!gbm)
		fail("Cannot open GBM device on render node");
	dpy = eglGetDisplay((EGLNativeDisplayType)gbm);
	check_egl(eglInitialize(dpy, NULL, NULL), "eglInitialize");
	check_egl(eglChooseConfig(dpy, config_attrs, &config, 1, &count) && count,
		  "No GLES2 pbuffer configuration");
	ctx = eglCreateContext(dpy, config, EGL_NO_CONTEXT, ctx_attrs);
	check_egl(ctx != EGL_NO_CONTEXT, "eglCreateContext");
	surface = eglCreatePbufferSurface(dpy, config, surface_attrs);
	check_egl(surface != EGL_NO_SURFACE, "eglCreatePbufferSurface");
	check_egl(eglMakeCurrent(dpy, surface, surface, ctx), "eglMakeCurrent");
	printf("Renderer: %s\n", glGetString(GL_RENDERER));

	create_image = (PFNEGLCREATEIMAGEKHRPROC)eglGetProcAddress("eglCreateImageKHR");
	destroy_image = (PFNEGLDESTROYIMAGEKHRPROC)eglGetProcAddress("eglDestroyImageKHR");
	bind_image = (PFNGLEGLIMAGETARGETTEXTURE2DOESPROC)
		eglGetProcAddress("glEGLImageTargetTexture2DOES");
	if (!create_image || !destroy_image || !bind_image ||
	    !strstr(eglQueryString(dpy, EGL_EXTENSIONS), "EGL_EXT_image_dma_buf_import"))
		fail("DMA-BUF import unavailable");
	image = create_image(dpy, EGL_NO_CONTEXT, EGL_LINUX_DMA_BUF_EXT, NULL, image_attrs);
	check_egl(image != EGL_NO_IMAGE_KHR, "Linear ARGB8888 DMA-BUF import");
	glGenTextures(1, &tex);
	glBindTexture(GL_TEXTURE_2D, tex);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
	bind_image(GL_TEXTURE_2D, image);
	glGenFramebuffers(1, &fbo);
	glBindFramebuffer(GL_FRAMEBUFFER, fbo);
	glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, tex, 0);
	if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE)
		fail("Imported DMA-BUF is not renderable");
	draw(rgb);
	glDeleteFramebuffers(1, &fbo);
	glDeleteTextures(1, &tex);
	destroy_image(dpy, image);
	eglMakeCurrent(dpy, EGL_NO_SURFACE, EGL_NO_SURFACE, EGL_NO_CONTEXT);
	eglDestroySurface(dpy, surface);
	eglDestroyContext(dpy, ctx);
	eglTerminate(dpy);
	gbm_device_destroy(gbm);
}

static void interrupted(int sig)
{
	(void)sig;
}

int main(int argc, char **argv)
{
	drmModeRes *res;
	drmModeConnector *conn;
	drmModeCrtc *old;
	drmModeModeInfo *mode = NULL;
	uint32_t handles[4] = {0}, pitches[4] = {0}, offsets[4] = {0}, fb;
	uint64_t size;
	drmVersion *version;
	int kms, gpu, dma, i, ret;
	bool rgb = argc == 4 && !strcmp(argv[3], "--rgb");
	unsigned int cpp = rgb ? 4 : 2;
	uint32_t format = rgb ? DRM_FORMAT_XRGB8888 : DRM_FORMAT_YUYV;

	if (argc != 3 && !rgb)
		fail("Usage: x5-scanout /dev/dri/cardN /dev/dri/renderD128 [--rgb]");
	kms = open(argv[1], O_RDWR | O_CLOEXEC);
	gpu = open(argv[2], O_RDWR | O_CLOEXEC);
	if (kms < 0 || gpu < 0)
		fail("Cannot open KMS and render devices");
	version = drmGetVersion(kms);
	if (!version || strcmp(version->name, "x5-bt1120"))
		fail("Expected the x5-bt1120 KMS node");
	drmFreeVersion(version);
	res = drmModeGetResources(kms);
	if (!res || res->count_crtcs != 1 || res->count_connectors != 1)
		fail("Expected one X5 CRTC and connector");
	conn = drmModeGetConnector(kms, res->connectors[0]);
	old = drmModeGetCrtc(kms, res->crtcs[0]);
	if (!conn || conn->connection != DRM_MODE_CONNECTED || !old)
		fail("Connect an HDMI display");
	for (i = 0; i < conn->count_modes; i++) {
		drmModeModeInfo *m = &conn->modes[i];

		if (m->hdisplay == WIDTH && m->vdisplay == HEIGHT &&
		    m->clock == 74250 && !(m->flags & DRM_MODE_FLAG_INTERLACE)) {
			mode = m;
			break;
		}
	}
	if (!mode)
		fail("No 720p mode at 74.25 MHz");
	if (drmModeCreateDumbBuffer(kms, WIDTH, HEIGHT, cpp * 8, 0, handles, pitches, &size) ||
	    pitches[0] != WIDTH * cpp || size < WIDTH * HEIGHT * cpp)
		fail("Cannot allocate linear scanout buffer");
	if (drmPrimeHandleToFD(kms, handles[0], DRM_CLOEXEC | DRM_RDWR, &dma))
		fail("Cannot export KMS buffer");
	render(gpu, dma, pitches[0], rgb);
	close(dma);
	if (drmModeAddFB2(kms, WIDTH, HEIGHT, format, handles,
			  pitches, offsets, &fb, 0))
		fail("Cannot register scanout framebuffer");
	signal(SIGINT, interrupted);
	signal(SIGTERM, interrupted);
	if (drmModeSetCrtc(kms, old->crtc_id, fb, 0, 0, &conn->connector_id, 1, mode))
		fail("Cannot set mode (check DRM master ownership)");
	printf("Displaying eight shaded colour bars in %s for five seconds\n",
	       rgb ? "XRGB8888" : "YUYV");
	sleep(5);
	if (old->mode_valid)
		ret = drmModeSetCrtc(kms, old->crtc_id, old->buffer_id, old->x, old->y,
				     &conn->connector_id, 1, &old->mode);
	else
		ret = drmModeSetCrtc(kms, old->crtc_id, 0, 0, 0, NULL, 0, NULL);
	drmModeRmFB(kms, fb);
	drmModeDestroyDumbBuffer(kms, handles[0]);
	drmModeFreeConnector(conn);
	drmModeFreeCrtc(old);
	drmModeFreeResources(res);
	close(gpu);
	close(kms);
	if (ret)
		fail("Failed to restore the previous CRTC");
	return 0;
}
