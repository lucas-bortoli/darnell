const Context = @import("context.zig").Context;
const std = @import("std");
const testing = @import("instruction_testing.zig");

/// Shift a byte left logically.
///
/// Stack: `[ a0 n0 ] ? [ b0 ]`
///
/// `n0` is the bit count. Returns `error.InvalidOperand` if it is 8 or greater.
pub fn shl(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peekAt(u8, 1);
    const amount = try stack.peek(u8);
    if (amount >= 8) return error.InvalidOperand;
    const count: std.math.Log2Int(u8) = @intCast(amount);
    try stack.replaceInt(2, u8, a << count);
}

/// Shift a byte right logically.
///
/// Stack: `[ a0 n0 ] ? [ b0 ]`
///
/// `n0` is the bit count. Returns `error.InvalidOperand` if it is 8 or greater.
pub fn shr(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peekAt(u8, 1);
    const amount = try stack.peek(u8);
    if (amount >= 8) return error.InvalidOperand;
    const count: std.math.Log2Int(u8) = @intCast(amount);
    try stack.replaceInt(2, u8, a >> count);
}

/// Shift a byte right arithmetically.
///
/// Stack: `[ a0 n0 ] ? [ b0 ]`
///
/// `n0` is the bit count. Returns `error.InvalidOperand` if it is 8 or greater.
/// The high bits are filled with copies of the sign bit.
pub fn sar(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peekAt(u8, 1);
    const amount = try stack.peek(u8);
    if (amount >= 8) return error.InvalidOperand;
    const count: std.math.Log2Int(u8) = @intCast(amount);
    try stack.replaceInt(2, u8, @bitCast(@as(i8, @bitCast(a)) >> count));
}

/// Rotate a byte left.
///
/// Stack: `[ a0 n0 ] ? [ b0 ]`
///
/// `n0` is the bit count. Returns `error.InvalidOperand` if it is 8 or greater.
pub fn rotL(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peekAt(u8, 1);
    const amount = try stack.peek(u8);
    if (amount >= 8) return error.InvalidOperand;
    const count: std.math.Log2Int(u8) = @intCast(amount);
    try stack.replaceInt(2, u8, std.math.rotl(u8, a, count));
}

/// Rotate a byte right.
///
/// Stack: `[ a0 n0 ] ? [ b0 ]`
///
/// `n0` is the bit count. Returns `error.InvalidOperand` if it is 8 or greater.
pub fn rotR(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peekAt(u8, 1);
    const amount = try stack.peek(u8);
    if (amount >= 8) return error.InvalidOperand;
    const count: std.math.Log2Int(u8) = @intCast(amount);
    try stack.replaceInt(2, u8, std.math.rotr(u8, a, count));
}

/// Shift a 16-bit value left logically.
///
/// Stack: `[ a0 a1 n0 ] ? [ b0 b1 ]`
///
/// `n0` is the bit count. Returns `error.InvalidOperand` if it is 16 or greater.
pub fn shl16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peekAt(u16, 1);
    const amount = try stack.peek(u8);
    if (amount >= 16) return error.InvalidOperand;
    const count: std.math.Log2Int(u16) = @intCast(amount);
    try stack.replaceInt(3, u16, a << count);
}

/// Shift a 16-bit value right logically.
///
/// Stack: `[ a0 a1 n0 ] ? [ b0 b1 ]`
///
/// `n0` is the bit count. Returns `error.InvalidOperand` if it is 16 or greater.
pub fn shr16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peekAt(u16, 1);
    const amount = try stack.peek(u8);
    if (amount >= 16) return error.InvalidOperand;
    const count: std.math.Log2Int(u16) = @intCast(amount);
    try stack.replaceInt(3, u16, a >> count);
}

/// Shift a 16-bit value right arithmetically.
///
/// Stack: `[ a0 a1 n0 ] ? [ b0 b1 ]`
///
/// `n0` is the bit count. Returns `error.InvalidOperand` if it is 16 or greater.
/// The high bits are filled with copies of the sign bit.
pub fn sar16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peekAt(u16, 1);
    const amount = try stack.peek(u8);
    if (amount >= 16) return error.InvalidOperand;
    const count: std.math.Log2Int(u16) = @intCast(amount);
    try stack.replaceInt(3, u16, @bitCast(@as(i16, @bitCast(a)) >> count));
}

/// Rotate a 16-bit value left.
///
/// Stack: `[ a0 a1 n0 ] ? [ b0 b1 ]`
///
/// `n0` is the bit count. Returns `error.InvalidOperand` if it is 16 or greater.
pub fn rotL16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peekAt(u16, 1);
    const amount = try stack.peek(u8);
    if (amount >= 16) return error.InvalidOperand;
    const count: std.math.Log2Int(u16) = @intCast(amount);
    try stack.replaceInt(3, u16, std.math.rotl(u16, a, count));
}

/// Rotate a 16-bit value right.
///
/// Stack: `[ a0 a1 n0 ] ? [ b0 b1 ]`
///
/// `n0` is the bit count. Returns `error.InvalidOperand` if it is 16 or greater.
pub fn rotR16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peekAt(u16, 1);
    const amount = try stack.peek(u8);
    if (amount >= 16) return error.InvalidOperand;
    const count: std.math.Log2Int(u16) = @intCast(amount);
    try stack.replaceInt(3, u16, std.math.rotr(u16, a, count));
}

/// Shift a 32-bit value left logically.
///
/// Stack: `[ a0 a1 a2 a3 n0 ] ? [ b0 b1 b2 b3 ]`
///
/// `n0` is the bit count. Returns `error.InvalidOperand` if it is 32 or greater.
pub fn shl32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peekAt(u32, 1);
    const amount = try stack.peek(u8);
    if (amount >= 32) return error.InvalidOperand;
    const count: std.math.Log2Int(u32) = @intCast(amount);
    try stack.replaceInt(5, u32, a << count);
}

/// Shift a 32-bit value right logically.
///
/// Stack: `[ a0 a1 a2 a3 n0 ] ? [ b0 b1 b2 b3 ]`
///
/// `n0` is the bit count. Returns `error.InvalidOperand` if it is 32 or greater.
pub fn shr32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peekAt(u32, 1);
    const amount = try stack.peek(u8);
    if (amount >= 32) return error.InvalidOperand;
    const count: std.math.Log2Int(u32) = @intCast(amount);
    try stack.replaceInt(5, u32, a >> count);
}

/// Shift a 32-bit value right arithmetically.
///
/// Stack: `[ a0 a1 a2 a3 n0 ] ? [ b0 b1 b2 b3 ]`
///
/// `n0` is the bit count. Returns `error.InvalidOperand` if it is 32 or greater.
/// The high bits are filled with copies of the sign bit.
pub fn sar32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peekAt(u32, 1);
    const amount = try stack.peek(u8);
    if (amount >= 32) return error.InvalidOperand;
    const count: std.math.Log2Int(u32) = @intCast(amount);
    try stack.replaceInt(5, u32, @bitCast(@as(i32, @bitCast(a)) >> count));
}

/// Rotate a 32-bit value left.
///
/// Stack: `[ a0 a1 a2 a3 n0 ] ? [ b0 b1 b2 b3 ]`
///
/// `n0` is the bit count. Returns `error.InvalidOperand` if it is 32 or greater.
pub fn rotL32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peekAt(u32, 1);
    const amount = try stack.peek(u8);
    if (amount >= 32) return error.InvalidOperand;
    const count: std.math.Log2Int(u32) = @intCast(amount);
    try stack.replaceInt(5, u32, std.math.rotl(u32, a, count));
}

/// Rotate a 32-bit value right.
///
/// Stack: `[ a0 a1 a2 a3 n0 ] ? [ b0 b1 b2 b3 ]`
///
/// `n0` is the bit count. Returns `error.InvalidOperand` if it is 32 or greater.
pub fn rotR32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peekAt(u32, 1);
    const amount = try stack.peek(u8);
    if (amount >= 32) return error.InvalidOperand;
    const count: std.math.Log2Int(u32) = @intCast(amount);
    try stack.replaceInt(5, u32, std.math.rotr(u32, a, count));
}

test "shl" {
    try testing.data(shl, &.{ 0x81, 0x01 }, &.{0x02});
    try testing.data(shl, &.{ 0x81, 0x00 }, &.{0x81});
    try testing.failure(shl, &.{ 0x67, 0x08 }, error.InvalidOperand);
}

test "shr" {
    try testing.data(shr, &.{ 0x81, 0x01 }, &.{0x40});
    try testing.data(shr, &.{ 0x81, 0x00 }, &.{0x81});
    try testing.failure(shr, &.{ 0x67, 0x08 }, error.InvalidOperand);
}

test "sar" {
    try testing.data(sar, &.{ 0x81, 0x01 }, &.{0xc0});
    try testing.data(sar, &.{ 0x81, 0x00 }, &.{0x81});
    try testing.failure(sar, &.{ 0x67, 0x08 }, error.InvalidOperand);
}

test "rotL" {
    try testing.data(rotL, &.{ 0x81, 0x01 }, &.{0x03});
    try testing.data(rotL, &.{ 0x81, 0x00 }, &.{0x81});
    try testing.failure(rotL, &.{ 0x67, 0x08 }, error.InvalidOperand);
}

test "rotR" {
    try testing.data(rotR, &.{ 0x81, 0x01 }, &.{0xc0});
    try testing.data(rotR, &.{ 0x81, 0x00 }, &.{0x81});
    try testing.failure(rotR, &.{ 0x67, 0x08 }, error.InvalidOperand);
}

test "shl16" {
    try testing.data(shl16, &.{ 0x80, 0x01, 0x01 }, &.{ 0x00, 0x02 });
    try testing.data(shl16, &.{ 0x80, 0x01, 0x00 }, &.{ 0x80, 0x01 });
    try testing.failure(shl16, &.{ 0x45, 0x67, 0x10 }, error.InvalidOperand);
}

test "shr16" {
    try testing.data(shr16, &.{ 0x80, 0x01, 0x01 }, &.{ 0x40, 0x00 });
    try testing.data(shr16, &.{ 0x80, 0x01, 0x00 }, &.{ 0x80, 0x01 });
    try testing.failure(shr16, &.{ 0x45, 0x67, 0x10 }, error.InvalidOperand);
}

test "sar16" {
    try testing.data(sar16, &.{ 0x80, 0x01, 0x01 }, &.{ 0xc0, 0x00 });
    try testing.data(sar16, &.{ 0x80, 0x01, 0x00 }, &.{ 0x80, 0x01 });
    try testing.failure(sar16, &.{ 0x45, 0x67, 0x10 }, error.InvalidOperand);
}

test "rotL16" {
    try testing.data(rotL16, &.{ 0x80, 0x01, 0x01 }, &.{ 0x00, 0x03 });
    try testing.data(rotL16, &.{ 0x80, 0x01, 0x00 }, &.{ 0x80, 0x01 });
    try testing.failure(rotL16, &.{ 0x45, 0x67, 0x10 }, error.InvalidOperand);
}

test "rotR16" {
    try testing.data(rotR16, &.{ 0x80, 0x01, 0x01 }, &.{ 0xc0, 0x00 });
    try testing.data(rotR16, &.{ 0x80, 0x01, 0x00 }, &.{ 0x80, 0x01 });
    try testing.failure(rotR16, &.{ 0x45, 0x67, 0x10 }, error.InvalidOperand);
}

test "shl32" {
    try testing.data(shl32, &.{ 0x80, 0x00, 0x00, 0x01, 0x01 }, &.{ 0x00, 0x00, 0x00, 0x02 });
    try testing.data(shl32, &.{ 0x80, 0x00, 0x00, 0x01, 0x00 }, &.{ 0x80, 0x00, 0x00, 0x01 });
    try testing.failure(shl32, &.{ 0x81, 0x23, 0x45, 0x67, 0x20 }, error.InvalidOperand);
}

test "shr32" {
    try testing.data(shr32, &.{ 0x80, 0x00, 0x00, 0x01, 0x01 }, &.{ 0x40, 0x00, 0x00, 0x00 });
    try testing.data(shr32, &.{ 0x80, 0x00, 0x00, 0x01, 0x00 }, &.{ 0x80, 0x00, 0x00, 0x01 });
    try testing.failure(shr32, &.{ 0x81, 0x23, 0x45, 0x67, 0x20 }, error.InvalidOperand);
}

test "sar32" {
    try testing.data(sar32, &.{ 0x80, 0x00, 0x00, 0x01, 0x01 }, &.{ 0xc0, 0x00, 0x00, 0x00 });
    try testing.data(sar32, &.{ 0x80, 0x00, 0x00, 0x01, 0x00 }, &.{ 0x80, 0x00, 0x00, 0x01 });
    try testing.failure(sar32, &.{ 0x81, 0x23, 0x45, 0x67, 0x20 }, error.InvalidOperand);
}

test "rotL32" {
    try testing.data(rotL32, &.{ 0x80, 0x00, 0x00, 0x01, 0x01 }, &.{ 0x00, 0x00, 0x00, 0x03 });
    try testing.data(rotL32, &.{ 0x80, 0x00, 0x00, 0x01, 0x00 }, &.{ 0x80, 0x00, 0x00, 0x01 });
    try testing.failure(rotL32, &.{ 0x81, 0x23, 0x45, 0x67, 0x20 }, error.InvalidOperand);
}

test "rotR32" {
    try testing.data(rotR32, &.{ 0x80, 0x00, 0x00, 0x01, 0x01 }, &.{ 0xc0, 0x00, 0x00, 0x00 });
    try testing.data(rotR32, &.{ 0x80, 0x00, 0x00, 0x01, 0x00 }, &.{ 0x80, 0x00, 0x00, 0x01 });
    try testing.failure(rotR32, &.{ 0x81, 0x23, 0x45, 0x67, 0x20 }, error.InvalidOperand);
}
