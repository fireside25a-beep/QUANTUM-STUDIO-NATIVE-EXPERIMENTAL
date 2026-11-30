#ifndef VINE_GRAPHICS_H
#define VINE_GRAPHICS_H
#include "../01_VINE_IR/vine_ir.h"
#include <stddef.h>
#include <stdint.h>
#define VINE_FRAME_W 96
#define VINE_FRAME_H 64
#define VINE_MAX_TRIANGLES 16

typedef struct { int16_t x0,y0,x1,y1,x2,y2; uint8_t r,g,b; } vine_triangle;
typedef struct { vine_triangle tri[VINE_MAX_TRIANGLES]; uint32_t count; uint8_t background[3]; } vine_scene;
typedef struct { uint8_t rgb[VINE_FRAME_W*VINE_FRAME_H*3]; uint64_t frame_id; } vine_frame;
void vine_scene_init(vine_scene *s, uint8_t r, uint8_t g, uint8_t b);
int vine_scene_add_triangle(vine_scene *s, const vine_triangle *t);
int vine_forward_render(const vine_scene *s, uint64_t frame_id, vine_frame *out);
int vine_frame_write_ppm(const vine_frame *f, const char *path);
int vine_frame_hash(const vine_frame *f, uint8_t digest[32]);
int vine_host_graphics_probe(int *sdl2_available, int *vulkan_available);
#endif
