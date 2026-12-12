const std = @import("std");

const joy = @import("joy");

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    const io = init.io;

    _ = allocator;
    _ = io;
}
