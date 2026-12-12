const std = @import("std");

const joy = @import("joy");

pub fn main(init: std.process.Init) !void {
    const allocator = init.arena.allocator();
    const io = init.io;

    var cpu = joy.CPU{
        .read_handler = struct {
            pub fn read(_: u32) u8 {
                return 0x10;
            }
        }.read,
    };

    while (!cpu.halted) {
        try cpu.tick();

        //try init.io.sleep(.fromMilliseconds(1), .awake);
    }

    _ = allocator;
    _ = io;
}
