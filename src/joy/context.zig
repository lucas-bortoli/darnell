const stack = @import("stack.zig");

/// Machine state and memory callbacks used by standalone instructions.
pub const Context = struct {
    /// Address of the next byte to read from the instruction stream.
    pc: *u32,
    /// Stack for instruction operands and results.
    data_stack: *stack.Stack,
    /// Stack for return addresses and values moved by return-stack instructions.
    return_stack: *stack.Stack,
    /// Read a byte at a 32-bit address, including instruction operands.
    read_byte: *const fn (u32) u8,
    /// Optional byte writer. Store instructions require this callback.
    write_byte: ?*const fn (u32, u8) void = null,
    /// Set by the halt instruction.
    halted: bool = false,
    /// Raw operand from the most recent trap, if one has occurred.
    trap_code: ?u8 = null,
    /// Maps a trap code to an error. Without a resolver, trap returns error.Trap.
    trap_error: ?*const fn (u8) anyerror = null,
};
