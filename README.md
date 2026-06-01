A software rasterizer using zig.

The goal is to learn graphics programming from first principles by implementing the render pipeline manually on the cpu before moving onto GPU APIs.

current features

FrameBuffer - manual pizel storage using packed rgb format

pixel operations - clear framebuffer to a solid color - plot individual pixels

Image output - export framebuffer contents to PPM image file

Line Rasterization - draw lines using interpolation - handle horizontal, verticle, and diagonal

trianlge rendering - bound box optimization - edge function based inside/outside testing - support for both clockwise ans anti-clockwise winding orders

Example Progression

Implemented in the following order:

Framebuffer
Clear screen
Draw pixel
Draw line
Draw wireframe triangle
Fill triangle
Render multiple triangles


more to come....
