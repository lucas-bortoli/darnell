const Context = @import("context.zig").Context;
const std = @import("std");
const testing = @import("instruction_testing.zig");

/// Jump to the target address.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ ]`
pub fn jmp(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const address = try stack.peek(u32);
    stack.top -= 4;
    ctx.pc.* = address;
}

/// Jump if the condition is true.
///
/// Stack: `[ b0 a0 a1 a2 a3 ] ? [ ]`
///
/// Branches when `b0` is nonzero.
pub fn jt(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const address = try stack.peek(u32);
    const condition = try stack.peekAt(u8, 4);
    stack.top -= 5;
    if (condition != 0) ctx.pc.* = address;
}

/// Jump if the condition is false.
///
/// Stack: `[ b0 a0 a1 a2 a3 ] ? [ ]`
///
/// Branches when `b0` is zero.
pub fn jf(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const address = try stack.peek(u32);
    const condition = try stack.peekAt(u8, 4);
    stack.top -= 5;
    if (condition == 0) ctx.pc.* = address;
}

/// Call a subroutine.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ ]`
/// Return stack: `[ ] ? [ r0 r1 r2 r3 ]`
///
/// Saves the address of the next instruction on the return stack.
pub fn call(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const address = try stack.peek(u32);
    // Save the next instruction address before consuming the target or changing the PC.
    try ctx.return_stack.push(u32, ctx.pc.*);
    stack.top -= 4;
    ctx.pc.* = address;
}

/// Return from a subroutine.
///
/// Stack: `[ ] ? [ ]`
/// Return stack: `[ r0 r1 r2 r3 ] ? [ ]`
///
/// Returns `error.Underflow` if the return stack holds fewer than four bytes.
pub fn ret(ctx: *Context) !void {
    ctx.pc.* = try ctx.return_stack.pop(u32);
}

/// Halt the machine.
///
/// Stack: `[ ] ? [ ]`
pub fn halt(ctx: *Context) !void {
    ctx.halted = true;
}

/// Do nothing.
///
/// Stack: `[ ] ? [ ]`
pub fn nop(ctx: *Context) !void {
    _ = ctx;
}

/// Raise the error identified by a byte.
///
/// Stack: `[ a0 ] ? [ ]`
///
/// Records `a0` and resolves it through the context. Defaults to `error.Trap`.
pub fn trap(ctx: *Context) !void {
    const code = try ctx.data_stack.pop(u8);
    // Keep the original byte available when the resolved error is reported.
    ctx.trap_code = code;
    if (ctx.trap_error) |resolve| return resolve(code);
    return error.Trap;
}

test "jmp" {
    var fixture = testing.Fixture{ .pc = 0x12345678 };
    var ctx = fixture.context();
    try fixture.data.replace(0, &.{ 0xab, 0xcd, 0xef, 1 });
    try jmp(&ctx);
    try std.testing.expectEqual(@as(u32, 0xabcdef01), fixture.pc);
    try testing.expectStack(&fixture.data, &.{});
    try testing.expectStack(&fixture.returns, &.{});
}

test "jt" {
    var fixture = testing.Fixture{ .pc = 0x12345678 };
    var ctx = fixture.context();
    try fixture.data.replace(0, &.{ 0x80, 0xab, 0xcd, 0xef, 1 });
    try jt(&ctx);
    try std.testing.expectEqual(@as(u32, 0xabcdef01), fixture.pc);
    try testing.expectStack(&fixture.data, &.{});
    try testing.expectStack(&fixture.returns, &.{});
    try fixture.data.replace(0, &.{ 0, 0, 0, 0, 1 });
    try jt(&ctx);
    try std.testing.expectEqual(@as(u32, 0xabcdef01), fixture.pc);
    try testing.expectStack(&fixture.data, &.{});
}

test "jf" {
    var fixture = testing.Fixture{ .pc = 0x12345678 };
    var ctx = fixture.context();
    try fixture.data.replace(0, &.{ 0, 0xab, 0xcd, 0xef, 1 });
    try jf(&ctx);
    try std.testing.expectEqual(@as(u32, 0xabcdef01), fixture.pc);
    try testing.expectStack(&fixture.data, &.{});
    try testing.expectStack(&fixture.returns, &.{});
    try fixture.data.replace(0, &.{ 0x80, 0, 0, 0, 1 });
    try jf(&ctx);
    try std.testing.expectEqual(@as(u32, 0xabcdef01), fixture.pc);
    try testing.expectStack(&fixture.data, &.{});
}

test "call" {
    var fixture = testing.Fixture{ .pc = 0x12345678 };
    var ctx = fixture.context();
    try fixture.data.replace(0, &.{ 0xab, 0xcd, 0xef, 1 });
    try call(&ctx);
    try std.testing.expectEqual(@as(u32, 0xabcdef01), fixture.pc);
    try testing.expectStack(&fixture.data, &.{});
    try testing.expectStack(&fixture.returns, &.{ 0x12, 0x34, 0x56, 0x78 });
}

test "ret" {
    var fixture = testing.Fixture{};
    var ctx = fixture.context();
    try fixture.returns.replace(0, &.{ 0x12, 0x34, 0x56 });
    try std.testing.expectError(error.Underflow, ret(&ctx));
    try std.testing.expectEqual(@as(u32, 0), fixture.pc);
    try fixture.returns.push(u8, 0x78);
    try ret(&ctx);
    try std.testing.expectEqual(@as(u32, 0x12345678), fixture.pc);
    try testing.expectStack(&fixture.returns, &.{});
}

test "halt" {
    var fixture = testing.Fixture{};
    var ctx = fixture.context();
    try halt(&ctx);
    try std.testing.expect(ctx.halted);
}

test "nop" {
    try testing.data(nop, &.{1}, &.{1});
}

test "trap" {
    const Resolver = struct {
        fn resolve(code: u8) anyerror {
            return if (code == 0xa5) error.InvalidOperand else error.Trap;
        }
    };
    var fixture = testing.Fixture{};
    var ctx = fixture.context();
    try fixture.data.push(u8, 0xa5);
    try std.testing.expectError(error.Trap, trap(&ctx));
    try std.testing.expectEqual(@as(?u8, 0xa5), ctx.trap_code);
    try testing.expectStack(&fixture.data, &.{});
    ctx.trap_error = Resolver.resolve;
    try fixture.data.push(u8, 0xa5);
    try std.testing.expectError(error.InvalidOperand, trap(&ctx));
}
