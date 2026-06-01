const std = @import("std");

const width = 800;
const height = 600;

var framebuffer: [width * height]u32 = undefined;

// clear the screen with a color
fn clear(color: u32) void {
    // for each pixel in the frame buffer
    for (&framebuffer) |*pixel| {
        // fill the enitre framebuffer with a single color
        pixel.* = color;
    }
}

// put a single pixel with a rgb value
fn putPixel(x: i32, y: i32, color: u32) void {
    // outside of window size
    if (x < 0 or y < 0 or x >= width or y >= height) return;

    // pixel index and color it needs
    const idx = @as(usize, @intCast(y * width + x));
    framebuffer[idx] = color;
}

// save the created image as a ppm
fn writePPM(io: std.Io, filename: []const u8) !void {
    // create a file
    const file = try std.Io.Dir.cwd().createFile(io, filename, .{ .truncate = true });
    defer file.close(io);

    // buffer to hold file data to be written
    var buf: [4096]u8 = undefined;

    // init writer to write to created file
    var writer = file.writer(io, &buf);
    defer writer.end() catch {};

    // writ to file
    try writer.interface.print("P3\n{d} {d}\n255\n", .{ width, height });

    // for each pixel
    for (framebuffer) |pixel| {
        // unpack RGB channels from packed 0xRRGGBB format
        const r: u32 = (pixel >> 16) & 255;
        const g: u32 = (pixel >> 8) & 255;
        const b: u32 = pixel & 255;

        // print image
        try writer.interface.print("{d} {d} {d} ", .{ r, g, b });
    }
}

fn drawLine(x0: i32, y0: i32, x1: i32, y1: i32, color: u32) void {
    // horizontal distance from p0 to p1
    const dx = @as(f32, @floatFromInt(x1 - x0));
    // vertical distance from p0 to p1
    const dy = @as(f32, @floatFromInt(y1 - y0));
    // number of pixels to plot; use the dominant axis so there are no gaps
    const steps = if (@abs(dx) > @abs(dy)) @abs(dx) else @abs(dy);

    // walk t from 0.0 to 1.0, interpolating x and y along the line
    var i: f32 = 0;
    while (i <= steps) : (i += 1) {
        // interpolation factor from 0.0 to 1.0 along the line
        const t = i / steps;
        const x = @as(i32, @intFromFloat(@as(f32, @floatFromInt(x0)) + dx * t));
        const y = @as(i32, @intFromFloat(@as(f32, @floatFromInt(y0)) + dy * t));
        putPixel(x, y, color);
    }
}

fn drawTriangleWire(
    x0: i32,
    y0: i32,
    x1: i32,
    y1: i32,
    x2: i32,
    y2: i32,
    color: u32,
) void {
    drawLine(x0, y0, x1, y1, color);
    drawLine(x1, y1, x2, y2, color);
    drawLine(x2, y2, x0, y0, color);
}

fn edge(ax: i32, ay: i32, bx: i32, by: i32, cx: i32, cy: i32) i32 {
    // A and B define an edge
    // C is the point being tested against that edge

    // computes the signed area of triangle ABC
    // the sign tells us which side of edge AB point C is on
    return (cx - ax) * (by - ay) - (cy - ay) * (bx - ax);
}

fn fillTriangle(
    x0: i32,
    y0: i32,
    x1: i32,
    y1: i32,
    x2: i32,
    y2: i32,
    color: u32,
) void {
    // for all pixels in the rectangle that enclose the triangle
    const minX = @max(0, @min(@min(x0, x1), x2));
    const minY = @max(0, @min(@min(y0, y1), y2));
    const maxX = @min(width - 1, @max(@max(x0, x1), x2));
    const maxY = @min(height - 1, @max(@max(y0, y1), y2));

    var y = minY;
    while (y <= maxY) : (y += 1) {
        var x = minX;

        // for every pixel (x, y)
        while (x <= maxX) : (x += 1) {
            // is P on left side of v1->v2
            const w0 = edge(x1, y1, x2, y2, x, y);
            // is P on left side of v2->v0
            const w1 = edge(x2, y2, x0, y0, x, y);
            // is P on left side of v0->v1
            const w2 = edge(x0, y0, x1, y1, x, y);

            // a point is inside a triangle when it lies on the same side
            // of all three edges
            if ((w0 >= 0 and w1 >= 0 and w2 >= 0) or
                (w0 <= 0 and w1 <= 0 and w2 <= 0))
            {
                // inside the triangle so put a pixel
                putPixel(x, y, color);
            }
        }
    }
}

// allow io arguments - for write/read
pub fn main(args: std.process.Init) !void {
    const io = args.io;
    clear(0x89cff0); // sky blue

    // step 1 - draw a single pixel
    // putPixel(400, 300, 0x000000);

    // step 2 draw some line
    //       x0,  y0,  x1,   ,y1,   color
    // drawLine(100, 100, 700, 500, 0xFFFFFF);
    // drawLine(100, 500, 700, 100, 0xFF0000);

    // step 3 draw a triangle
    // drawTriangleWire(
    //     150,
    //     100,
    //     650,
    //     100,
    //     400,
    //     500,
    //     0xFFFFFF,
    // );

    // step 4
    // fillTriangle(
    //     200,
    //     150,
    //     600,
    //     150,
    //     400,
    //     450,
    //     0xFFAA00,
    // );

    // step 5
    fillTriangle(200, 100, 300, 400, 100, 400, 0xFF0000);
    fillTriangle(500, 100, 700, 400, 400, 400, 0x00FF00);
    fillTriangle(300, 200, 500, 500, 100, 500, 0x0000FF);

    try writePPM(io, "step5.ppm");
}
