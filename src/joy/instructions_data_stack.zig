const Context = @import("context.zig").Context;
const std = @import("std");
const testing = @import("instruction_testing.zig");

/// Push a 8-bit literal.
///
/// Stack: `[ ] ? [ a0 ]`
/// Literal bytes: `a0`
///
/// Reads the literal at the program counter and advances past it.
pub fn lit(ctx: *Context) !void {
    // Check capacity before calling the memory reader.
    try ctx.data_stack.checkEffect(0, 1);
    var bytes: [1]u8 = undefined;
    // Read successive bytes in stack order, wrapping at the end of the address space.
    for (&bytes, 0..) |*byte, offset| {
        byte.* = ctx.read_byte(ctx.pc.* +% @as(u32, @intCast(offset)));
    }
    try ctx.data_stack.replace(0, &bytes);
    ctx.pc.* +%= 1;
}

/// Duplicate the top byte.
///
/// Stack: `[ a0 ] ? [ a0 a0 ]`
pub fn dup(ctx: *Context) !void {
    try ctx.data_stack.push(u8, try ctx.data_stack.peek(u8));
}

/// Discard the top byte.
///
/// Stack: `[ a0 ] ? [ ]`
pub fn drop(ctx: *Context) !void {
    _ = try ctx.data_stack.pop(u8);
}

/// Swap the top two 8-bit values.
///
/// Stack: `[ a0 b0 ] ? [ b0 a0 ]`
pub fn swap(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u8);
    const a = try stack.peekAt(u8, 1);
    // Write the top value first so it ends up below the other value.
    var result: [2]u8 = undefined;
    std.mem.writeInt(u8, result[0..1], b, .big);
    std.mem.writeInt(u8, result[1..2], a, .big);
    try stack.replace(2, &result);
}

/// Push a 16-bit literal.
///
/// Stack: `[ ] ? [ a0 a1 ]`
/// Literal bytes: `a0 a1`
///
/// Reads the literal at the program counter and advances past it.
pub fn lit16(ctx: *Context) !void {
    // Check capacity before calling the memory reader.
    try ctx.data_stack.checkEffect(0, 2);
    var bytes: [2]u8 = undefined;
    // Read successive bytes in stack order, wrapping at the end of the address space.
    for (&bytes, 0..) |*byte, offset| {
        byte.* = ctx.read_byte(ctx.pc.* +% @as(u32, @intCast(offset)));
    }
    try ctx.data_stack.replace(0, &bytes);
    ctx.pc.* +%= 2;
}

/// Duplicate the top 16-bit value.
///
/// Stack: `[ a0 a1 ] ? [ a0 a1 a0 a1 ]`
pub fn dup16(ctx: *Context) !void {
    try ctx.data_stack.push(u16, try ctx.data_stack.peek(u16));
}

/// Discard the top 16-bit value.
///
/// Stack: `[ a0 a1 ] ? [ ]`
pub fn drop16(ctx: *Context) !void {
    _ = try ctx.data_stack.pop(u16);
}

/// Swap the top two 16-bit values.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ b0 b1 a0 a1 ]`
pub fn swap16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u16);
    const a = try stack.peekAt(u16, 2);
    // Write the top value first so it ends up below the other value.
    var result: [4]u8 = undefined;
    std.mem.writeInt(u16, result[0..2], b, .big);
    std.mem.writeInt(u16, result[2..4], a, .big);
    try stack.replace(4, &result);
}

/// Push a 32-bit literal.
///
/// Stack: `[ ] ? [ a0 a1 a2 a3 ]`
/// Literal bytes: `a0 a1 a2 a3`
///
/// Reads the literal at the program counter and advances past it.
pub fn lit32(ctx: *Context) !void {
    // Check capacity before calling the memory reader.
    try ctx.data_stack.checkEffect(0, 4);
    var bytes: [4]u8 = undefined;
    // Read successive bytes in stack order, wrapping at the end of the address space.
    for (&bytes, 0..) |*byte, offset| {
        byte.* = ctx.read_byte(ctx.pc.* +% @as(u32, @intCast(offset)));
    }
    try ctx.data_stack.replace(0, &bytes);
    ctx.pc.* +%= 4;
}

/// Duplicate the top 32-bit value.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ a0 a1 a2 a3 a0 a1 a2 a3 ]`
pub fn dup32(ctx: *Context) !void {
    try ctx.data_stack.push(u32, try ctx.data_stack.peek(u32));
}

/// Discard the top 32-bit value.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ ]`
pub fn drop32(ctx: *Context) !void {
    _ = try ctx.data_stack.pop(u32);
}

/// Swap the top two 32-bit values.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ b0 b1 b2 b3 a0 a1 a2 a3 ]`
pub fn swap32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u32);
    const a = try stack.peekAt(u32, 4);
    // Write the top value first so it ends up below the other value.
    var result: [8]u8 = undefined;
    std.mem.writeInt(u32, result[0..4], b, .big);
    std.mem.writeInt(u32, result[4..8], a, .big);
    try stack.replace(8, &result);
}

// Existing standalone name for the byte literal.
pub const lit8 = lit;

test "lit" {
    var fixture = testing.Fixture{ .pc = 0xffffffff };
    var ctx = fixture.context();
    try lit(&ctx);
    try testing.expectStack(&fixture.data, &.{0xff});
    try std.testing.expectEqual(@as(u32, 0), fixture.pc);
}

test "dup" {
    try testing.data(dup, &.{0x67}, &.{ 0x67, 0x67 });
}

test "drop" {
    try testing.data(drop, &.{0x67}, &.{});
}

test "swap" {
    try testing.data(swap, &.{ 0x67, 0x98 }, &.{ 0x98, 0x67 });
}

test "lit16" {
    var fixture = testing.Fixture{ .pc = 0xffffffff };
    var ctx = fixture.context();
    try lit16(&ctx);
    try testing.expectStack(&fixture.data, &.{ 0xff, 0x00 });
    try std.testing.expectEqual(@as(u32, 1), fixture.pc);
}

test "dup16" {
    try testing.data(dup16, &.{ 0x45, 0x67 }, &.{ 0x45, 0x67, 0x45, 0x67 });
}

test "drop16" {
    try testing.data(drop16, &.{ 0x45, 0x67 }, &.{});
}

test "swap16" {
    try testing.data(swap16, &.{ 0x45, 0x67, 0xba, 0x98 }, &.{ 0xba, 0x98, 0x45, 0x67 });
}

test "lit32" {
    var fixture = testing.Fixture{ .pc = 0xffffffff };
    var ctx = fixture.context();
    try lit32(&ctx);
    try testing.expectStack(&fixture.data, &.{ 0xff, 0x00, 0x01, 0x02 });
    try std.testing.expectEqual(@as(u32, 3), fixture.pc);
}

test "dup32" {
    try testing.data(dup32, &.{ 0x81, 0x23, 0x45, 0x67 }, &.{ 0x81, 0x23, 0x45, 0x67, 0x81, 0x23, 0x45, 0x67 });
}

test "drop32" {
    try testing.data(drop32, &.{ 0x81, 0x23, 0x45, 0x67 }, &.{});
}

test "swap32" {
    try testing.data(swap32, &.{ 0x81, 0x23, 0x45, 0x67, 0xfe, 0xdc, 0xba, 0x98 }, &.{ 0xfe, 0xdc, 0xba, 0x98, 0x81, 0x23, 0x45, 0x67 });
}
