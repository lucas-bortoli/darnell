const Context = @import("context.zig").Context;
const Stack = @import("stack.zig").Stack;
const std = @import("std");

pub fn lit8(ctx: *Context) !void {
    try ctx.data_stack.push(u8, ctx.read_byte(ctx.pc.*));
    ctx.pc.* += 1;
}

test "lit8 pushes the next byte and advances pc" {
    const memory = [_]u8{0xaa};
    const Reader = struct {
        fn read(address: u32) u8 {
            return memory[address];
        }
    };

    var data_stack = Stack{};
    var return_stack = Stack{};
    var pc: u32 = 0;

    var context = Context{
        .pc = &pc,
        .data_stack = &data_stack,
        .return_stack = &return_stack,
        .read_byte = Reader.read,
    };

    try lit8(&context);

    try std.testing.expectEqual(@as(u32, 1), pc);
    try std.testing.expectEqual(@as(u8, 0xaa), try data_stack.peek(u8));
}
