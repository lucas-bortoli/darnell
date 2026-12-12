const std = @import("std");
const Context = @import("context.zig").Context;
const Stack = @import("stack.zig").Stack;

/// Holds fresh stacks and a program counter for a standalone instruction test.
pub const Fixture = struct {
    data: Stack = .{},
    returns: Stack = .{},
    pc: u32 = 0,

    /// Gives the instruction access to the fixture's mutable state.
    pub fn context(self: *Fixture) Context {
        return .{
            .pc = &self.pc,
            .data_stack = &self.data,
            .return_stack = &self.returns,
            .read_byte = read,
        };
    }

    // Use the low address byte as test data so reads need no backing memory.
    fn read(address: u32) u8 {
        return @truncate(address);
    }
};

/// Compare the live stack bytes in bottom-to-top order.
pub fn expectStack(stack: *const Stack, expected: []const u8) !void {
    try std.testing.expectEqualSlices(u8, expected, stack.contents[0..stack.top]);
}

/// Check a successful instruction's data stack effect, with the return stack
/// empty and the program counter still at zero.
pub fn data(instruction: anytype, input: []const u8, expected: []const u8) !void {
    var fixture = Fixture{};
    var ctx = fixture.context();
    // Place a sentinel below the operands to catch writes outside the stack effect.
    try fixture.data.push(u8, 0x5a);
    try fixture.data.replace(0, input);
    try instruction(&ctx);
    try std.testing.expectEqual(@as(u8, 0x5a), fixture.data.contents[0]);
    try std.testing.expectEqualSlices(u8, expected, fixture.data.contents[1..fixture.data.top]);
    try expectStack(&fixture.returns, &.{});
    try std.testing.expectEqual(@as(u32, 0), fixture.pc);
}

/// Check the expected error and verify that every input byte remains on the stack.
pub fn failure(instruction: anytype, input: []const u8, expected: anyerror) !void {
    var fixture = Fixture{};
    var ctx = fixture.context();
    try fixture.data.replace(0, input);
    try std.testing.expectError(expected, instruction(&ctx));
    try expectStack(&fixture.data, input);
}
