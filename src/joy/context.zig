const stack = @import("stack.zig");

pub const Context = struct {
    pc: *u32,
    data_stack: *stack.Stack,
    return_stack: *stack.Stack,
    read_byte: *const fn (u32) u8,
};
