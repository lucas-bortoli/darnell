const Context = @import("context.zig").Context;
const std = @import("std");
const testing = @import("instruction_testing.zig");

/// Add two floats.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 c1 c2 c3 ]`
///
/// Rounds to nearest, ties to even. Any NaN result is `CanonicalNaN`.
pub fn fadd(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b: f32 = @bitCast(try stack.peek(u32));
    const a: f32 = @bitCast(try stack.peekAt(u32, 4));
    try stack.replaceInt(8, u32, canonicalBits(a + b));
}

/// Subtract two floats.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 c1 c2 c3 ]`
///
/// Rounds to nearest, ties to even. Any NaN result is `CanonicalNaN`.
pub fn fsub(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b: f32 = @bitCast(try stack.peek(u32));
    const a: f32 = @bitCast(try stack.peekAt(u32, 4));
    try stack.replaceInt(8, u32, canonicalBits(a - b));
}

/// Multiply two floats.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 c1 c2 c3 ]`
///
/// Rounds to nearest, ties to even. Any NaN result is `CanonicalNaN`.
pub fn fmul(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b: f32 = @bitCast(try stack.peek(u32));
    const a: f32 = @bitCast(try stack.peekAt(u32, 4));
    try stack.replaceInt(8, u32, canonicalBits(a * b));
}

/// Divide two floats.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 c1 c2 c3 ]`
///
/// Rounds to nearest, ties to even. Any NaN result is `CanonicalNaN`.
/// A nonzero finite value divided by signed zero gives signed infinity. Zero divided by zero gives NaN.
pub fn fdiv(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b: f32 = @bitCast(try stack.peek(u32));
    const a: f32 = @bitCast(try stack.peekAt(u32, 4));
    try stack.replaceInt(8, u32, canonicalBits(a / b));
}

/// Flip the sign bit of a float.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 b2 b3 ]`
///
/// Preserves all other bits, including NaN payloads.
pub fn fneg(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const bits = try stack.peek(u32);
    try stack.replaceInt(4, u32, bits ^ 0x80000000);
}

/// Clear the sign bit of a float.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 b2 b3 ]`
///
/// Preserves all other bits, including NaN payloads.
pub fn fabs(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const bits = try stack.peek(u32);
    try stack.replaceInt(4, u32, bits & 0x7fffffff);
}

/// Test floats for equality.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 ]`
///
/// Pushes 0 for a NaN operand. Positive and negative zero compare equal.
pub fn feq(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b: f32 = @bitCast(try stack.peek(u32));
    const a: f32 = @bitCast(try stack.peekAt(u32, 4));
    try stack.replaceInt(8, u8, @intFromBool(a == b));
}

/// Test floats for inequality.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 ]`
///
/// Pushes 1 for a NaN operand. Positive and negative zero compare equal.
pub fn fne(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b: f32 = @bitCast(try stack.peek(u32));
    const a: f32 = @bitCast(try stack.peekAt(u32, 4));
    try stack.replaceInt(8, u8, @intFromBool(a != b));
}

/// Test whether a float is less than another.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 ]`
///
/// Pushes 0 for a NaN operand. Positive and negative zero compare equal.
pub fn flt(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b: f32 = @bitCast(try stack.peek(u32));
    const a: f32 = @bitCast(try stack.peekAt(u32, 4));
    try stack.replaceInt(8, u8, @intFromBool(a < b));
}

/// Test whether a float is less than or equal to another.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 ]`
///
/// Pushes 0 for a NaN operand. Positive and negative zero compare equal.
pub fn fle(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b: f32 = @bitCast(try stack.peek(u32));
    const a: f32 = @bitCast(try stack.peekAt(u32, 4));
    try stack.replaceInt(8, u8, @intFromBool(a <= b));
}

/// Test whether a float is greater than another.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 ]`
///
/// Pushes 0 for a NaN operand. Positive and negative zero compare equal.
pub fn fgt(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b: f32 = @bitCast(try stack.peek(u32));
    const a: f32 = @bitCast(try stack.peekAt(u32, 4));
    try stack.replaceInt(8, u8, @intFromBool(a > b));
}

/// Test whether a float is greater than or equal to another.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 ]`
///
/// Pushes 0 for a NaN operand. Positive and negative zero compare equal.
pub fn fge(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b: f32 = @bitCast(try stack.peek(u32));
    const a: f32 = @bitCast(try stack.peekAt(u32, 4));
    try stack.replaceInt(8, u8, @intFromBool(a >= b));
}

/// Take the square root of a float.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 b2 b3 ]`
///
/// Rounds to nearest, ties to even. Any NaN result is `CanonicalNaN`.
/// Preserves negative zero. Other negative inputs give NaN.
pub fn fsqrt(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a: f32 = @bitCast(try stack.peek(u32));
    try stack.replaceInt(4, u32, canonicalBits(@sqrt(a)));
}

/// Round a float toward negative infinity.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 b2 b3 ]`
///
/// Preserves infinities and the sign of zero results. NaN gives `CanonicalNaN`.
pub fn ffloor(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a: f32 = @bitCast(try stack.peek(u32));
    try stack.replaceInt(4, u32, canonicalBits(@floor(a)));
}

/// Round a float toward positive infinity.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 b2 b3 ]`
///
/// Preserves infinities and the sign of zero results. NaN gives `CanonicalNaN`.
pub fn fceil(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a: f32 = @bitCast(try stack.peek(u32));
    try stack.replaceInt(4, u32, canonicalBits(@ceil(a)));
}

/// Round a float toward zero.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 b2 b3 ]`
///
/// Preserves infinities and the sign of zero results. NaN gives `CanonicalNaN`.
pub fn ftrunc(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a: f32 = @bitCast(try stack.peek(u32));
    try stack.replaceInt(4, u32, canonicalBits(@trunc(a)));
}

/// Round a float to the nearest integer, ties to even.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 b2 b3 ]`
///
/// Preserves infinities and the sign of zero results. NaN gives `CanonicalNaN`.
pub fn fround(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a: f32 = @bitCast(try stack.peek(u32));
    try stack.replaceInt(4, u32, canonicalBits(roundEven(a)));
}

/// Convert a signed 32-bit integer to a float.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 b2 b3 ]`
///
/// Rounds to nearest, ties to even.
pub fn itof(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const value: f32 = @floatFromInt(try stack.peek(i32));
    try stack.replaceInt(4, u32, @bitCast(value));
}

/// Convert a float to a signed 32-bit integer.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 b2 b3 s0 ]`
///
/// Truncates toward zero and pushes the conversion status `s0`.
/// Status is 0 for exact, 1 for fractional truncation, 2 for saturation, or 3 for NaN.
/// NaN gives an integer result of zero.
pub fn ftoi(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a: f32 = @bitCast(try stack.peek(u32));
    try floatToInt(i32, ctx, a);
}

/// Convert an unsigned 32-bit integer to a float.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 b2 b3 ]`
///
/// Rounds to nearest, ties to even.
pub fn utof(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const value: f32 = @floatFromInt(try stack.peek(u32));
    try stack.replaceInt(4, u32, @bitCast(value));
}

/// Convert a float to an unsigned 32-bit integer.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 b2 b3 s0 ]`
///
/// Truncates toward zero and pushes the conversion status `s0`.
/// Status is 0 for exact, 1 for fractional truncation, 2 for saturation, or 3 for NaN.
/// NaN gives an integer result of zero.
pub fn ftou(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a: f32 = @bitCast(try stack.peek(u32));
    try floatToInt(u32, ctx, a);
}

pub const CanonicalNaN: f32 = @bitCast(@as(u32, 0x7fc00000));
pub const ExactResult: u8 = 0;
pub const InexactResult: u8 = 1;
pub const OutOfRange: u8 = 2;
pub const NotANumber: u8 = 3;

fn canonicalBits(value: f32) u32 {
    return @bitCast(if (std.math.isNan(value)) CanonicalNaN else value);
}

fn roundEven(value: f32) f32 {
    // All finite f32 values of this magnitude are already integral.
    if (!std.math.isFinite(value) or @abs(value) >= 0x1p23) return value;
    const integral = @trunc(value);
    const fraction = @abs(value - integral);
    const odd = @rem(@as(i32, @intFromFloat(integral)), 2) != 0;
    // At a tie, step away from zero only when truncation gave an odd integer.
    if (fraction > 0.5 or (fraction == 0.5 and odd)) {
        return integral + std.math.copysign(@as(f32, 1), value);
    }
    // Returning the truncated value preserves the sign when it is zero.
    return integral;
}

fn floatToInt(comptime T: type, ctx: *Context, value: f32) !void {
    var integer: T = 0;
    var status: u8 = NotANumber;
    if (!std.math.isNan(value)) {
        // f64 represents both 32-bit integer bounds exactly.
        // Check the truncated value so an unsigned conversion of -0.5 can produce zero.
        const truncated: f64 = @trunc(@as(f64, value));
        if (truncated < @as(f64, @floatFromInt(std.math.minInt(T)))) {
            integer = std.math.minInt(T);
            status = OutOfRange;
        } else if (truncated > @as(f64, @floatFromInt(std.math.maxInt(T)))) {
            integer = std.math.maxInt(T);
            status = OutOfRange;
        } else {
            integer = @intFromFloat(truncated);
            status = if (truncated == @as(f64, value)) ExactResult else InexactResult;
        }
    }

    // Replace the float with the integer and status in one stack update.
    var bytes: [5]u8 = undefined;
    std.mem.writeInt(T, bytes[0..4], integer, .big);
    bytes[4] = status;
    try ctx.data_stack.replace(4, &bytes);
}

test "fadd" {
    try testing.data(fadd, &.{ 0x3f, 0xc0, 0x00, 0x00, 0x40, 0x00, 0x00, 0x00 }, &.{ 0x40, 0x60, 0x00, 0x00 });
    try testing.data(fadd, &.{ 0xff, 0xc0, 0x01, 0x23, 0x40, 0x00, 0x00, 0x00 }, &.{ 0x7f, 0xc0, 0x00, 0x00 });
    try testing.data(fadd, &.{ 0x3f, 0x80, 0x00, 0x00, 0x33, 0x80, 0x00, 0x00 }, &.{ 0x3f, 0x80, 0x00, 0x00 });
    try testing.data(fadd, &.{ 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01 }, &.{ 0x00, 0x00, 0x00, 0x02 });
}

test "fsub" {
    try testing.data(fsub, &.{ 0x3f, 0xc0, 0x00, 0x00, 0x40, 0x00, 0x00, 0x00 }, &.{ 0xbf, 0x00, 0x00, 0x00 });
    try testing.data(fsub, &.{ 0xff, 0xc0, 0x01, 0x23, 0x40, 0x00, 0x00, 0x00 }, &.{ 0x7f, 0xc0, 0x00, 0x00 });
}

test "fmul" {
    try testing.data(fmul, &.{ 0x3f, 0xc0, 0x00, 0x00, 0xc0, 0x00, 0x00, 0x00 }, &.{ 0xc0, 0x40, 0x00, 0x00 });
    try testing.data(fmul, &.{ 0xff, 0xc0, 0x01, 0x23, 0xc0, 0x00, 0x00, 0x00 }, &.{ 0x7f, 0xc0, 0x00, 0x00 });
}

test "fdiv" {
    try testing.data(fdiv, &.{ 0x3f, 0xc0, 0x00, 0x00, 0x40, 0x00, 0x00, 0x00 }, &.{ 0x3f, 0x40, 0x00, 0x00 });
    try testing.data(fdiv, &.{ 0xff, 0xc0, 0x01, 0x23, 0x40, 0x00, 0x00, 0x00 }, &.{ 0x7f, 0xc0, 0x00, 0x00 });
    try testing.data(fdiv, &.{ 0x3f, 0x80, 0x00, 0x00, 0x80, 0x00, 0x00, 0x00 }, &.{ 0xff, 0x80, 0x00, 0x00 });
    try testing.data(fdiv, &.{ 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 }, &.{ 0x7f, 0xc0, 0x00, 0x00 });
}

test "fneg" {
    try testing.data(fneg, &.{ 0xff, 0xc0, 0x01, 0x23 }, &.{ 0x7f, 0xc0, 0x01, 0x23 });
    try testing.data(fneg, &.{ 0x00, 0x00, 0x00, 0x00 }, &.{ 0x80, 0x00, 0x00, 0x00 });
}

test "fabs" {
    try testing.data(fabs, &.{ 0xff, 0xc0, 0x01, 0x23 }, &.{ 0x7f, 0xc0, 0x01, 0x23 });
    try testing.data(fabs, &.{ 0x80, 0x00, 0x00, 0x00 }, &.{ 0x00, 0x00, 0x00, 0x00 });
}

test "feq" {
    try testing.data(feq, &.{ 0x3f, 0x80, 0x00, 0x00, 0x40, 0x00, 0x00, 0x00 }, &.{0x00});
    try testing.data(feq, &.{ 0x40, 0x00, 0x00, 0x00, 0x3f, 0x80, 0x00, 0x00 }, &.{0x00});
    try testing.data(feq, &.{ 0xff, 0xc0, 0x01, 0x23, 0x3f, 0x80, 0x00, 0x00 }, &.{0x00});
    try testing.data(feq, &.{ 0x80, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 }, &.{0x01});
}

test "fne" {
    try testing.data(fne, &.{ 0x3f, 0x80, 0x00, 0x00, 0x40, 0x00, 0x00, 0x00 }, &.{0x01});
    try testing.data(fne, &.{ 0x40, 0x00, 0x00, 0x00, 0x3f, 0x80, 0x00, 0x00 }, &.{0x01});
    try testing.data(fne, &.{ 0xff, 0xc0, 0x01, 0x23, 0x3f, 0x80, 0x00, 0x00 }, &.{0x01});
    try testing.data(fne, &.{ 0x80, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 }, &.{0x00});
}

test "flt" {
    try testing.data(flt, &.{ 0x3f, 0x80, 0x00, 0x00, 0x40, 0x00, 0x00, 0x00 }, &.{0x01});
    try testing.data(flt, &.{ 0x40, 0x00, 0x00, 0x00, 0x3f, 0x80, 0x00, 0x00 }, &.{0x00});
    try testing.data(flt, &.{ 0xff, 0xc0, 0x01, 0x23, 0x3f, 0x80, 0x00, 0x00 }, &.{0x00});
    try testing.data(flt, &.{ 0x80, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 }, &.{0x00});
}

test "fle" {
    try testing.data(fle, &.{ 0x3f, 0x80, 0x00, 0x00, 0x40, 0x00, 0x00, 0x00 }, &.{0x01});
    try testing.data(fle, &.{ 0x40, 0x00, 0x00, 0x00, 0x3f, 0x80, 0x00, 0x00 }, &.{0x00});
    try testing.data(fle, &.{ 0xff, 0xc0, 0x01, 0x23, 0x3f, 0x80, 0x00, 0x00 }, &.{0x00});
    try testing.data(fle, &.{ 0x80, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 }, &.{0x01});
}

test "fgt" {
    try testing.data(fgt, &.{ 0x3f, 0x80, 0x00, 0x00, 0x40, 0x00, 0x00, 0x00 }, &.{0x00});
    try testing.data(fgt, &.{ 0x40, 0x00, 0x00, 0x00, 0x3f, 0x80, 0x00, 0x00 }, &.{0x01});
    try testing.data(fgt, &.{ 0xff, 0xc0, 0x01, 0x23, 0x3f, 0x80, 0x00, 0x00 }, &.{0x00});
    try testing.data(fgt, &.{ 0x80, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 }, &.{0x00});
}

test "fge" {
    try testing.data(fge, &.{ 0x3f, 0x80, 0x00, 0x00, 0x40, 0x00, 0x00, 0x00 }, &.{0x00});
    try testing.data(fge, &.{ 0x40, 0x00, 0x00, 0x00, 0x3f, 0x80, 0x00, 0x00 }, &.{0x01});
    try testing.data(fge, &.{ 0xff, 0xc0, 0x01, 0x23, 0x3f, 0x80, 0x00, 0x00 }, &.{0x00});
    try testing.data(fge, &.{ 0x80, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00 }, &.{0x01});
}

test "fsqrt" {
    try testing.data(fsqrt, &.{ 0x41, 0x10, 0x00, 0x00 }, &.{ 0x40, 0x40, 0x00, 0x00 });
    try testing.data(fsqrt, &.{ 0xff, 0xc0, 0x01, 0x23 }, &.{ 0x7f, 0xc0, 0x00, 0x00 });
    try testing.data(fsqrt, &.{ 0x80, 0x00, 0x00, 0x00 }, &.{ 0x80, 0x00, 0x00, 0x00 });
    try testing.data(fsqrt, &.{ 0x7f, 0x80, 0x00, 0x00 }, &.{ 0x7f, 0x80, 0x00, 0x00 });
    try testing.data(fsqrt, &.{ 0xbf, 0x80, 0x00, 0x00 }, &.{ 0x7f, 0xc0, 0x00, 0x00 });
}

test "ffloor" {
    try testing.data(ffloor, &.{ 0xbf, 0x00, 0x00, 0x00 }, &.{ 0xbf, 0x80, 0x00, 0x00 });
    try testing.data(ffloor, &.{ 0xff, 0xc0, 0x01, 0x23 }, &.{ 0x7f, 0xc0, 0x00, 0x00 });
    try testing.data(ffloor, &.{ 0x80, 0x00, 0x00, 0x00 }, &.{ 0x80, 0x00, 0x00, 0x00 });
    try testing.data(ffloor, &.{ 0x7f, 0x80, 0x00, 0x00 }, &.{ 0x7f, 0x80, 0x00, 0x00 });
}

test "fceil" {
    try testing.data(fceil, &.{ 0xbf, 0x00, 0x00, 0x00 }, &.{ 0x80, 0x00, 0x00, 0x00 });
    try testing.data(fceil, &.{ 0xff, 0xc0, 0x01, 0x23 }, &.{ 0x7f, 0xc0, 0x00, 0x00 });
    try testing.data(fceil, &.{ 0x80, 0x00, 0x00, 0x00 }, &.{ 0x80, 0x00, 0x00, 0x00 });
    try testing.data(fceil, &.{ 0x7f, 0x80, 0x00, 0x00 }, &.{ 0x7f, 0x80, 0x00, 0x00 });
}

test "ftrunc" {
    try testing.data(ftrunc, &.{ 0xbf, 0x00, 0x00, 0x00 }, &.{ 0x80, 0x00, 0x00, 0x00 });
    try testing.data(ftrunc, &.{ 0xff, 0xc0, 0x01, 0x23 }, &.{ 0x7f, 0xc0, 0x00, 0x00 });
    try testing.data(ftrunc, &.{ 0x80, 0x00, 0x00, 0x00 }, &.{ 0x80, 0x00, 0x00, 0x00 });
    try testing.data(ftrunc, &.{ 0x7f, 0x80, 0x00, 0x00 }, &.{ 0x7f, 0x80, 0x00, 0x00 });
}

test "fround" {
    try testing.data(fround, &.{ 0x40, 0x20, 0x00, 0x00 }, &.{ 0x40, 0x00, 0x00, 0x00 });
    try testing.data(fround, &.{ 0xff, 0xc0, 0x01, 0x23 }, &.{ 0x7f, 0xc0, 0x00, 0x00 });
    try testing.data(fround, &.{ 0x80, 0x00, 0x00, 0x00 }, &.{ 0x80, 0x00, 0x00, 0x00 });
    try testing.data(fround, &.{ 0x7f, 0x80, 0x00, 0x00 }, &.{ 0x7f, 0x80, 0x00, 0x00 });
    try testing.data(fround, &.{ 0xbf, 0x00, 0x00, 0x00 }, &.{ 0x80, 0x00, 0x00, 0x00 });
    try testing.data(fround, &.{ 0xc0, 0x60, 0x00, 0x00 }, &.{ 0xc0, 0x80, 0x00, 0x00 });
    try testing.data(fround, &.{ 0x40, 0x50, 0x00, 0x00 }, &.{ 0x40, 0x40, 0x00, 0x00 });
    try testing.data(fround, &.{ 0x40, 0x70, 0x00, 0x00 }, &.{ 0x40, 0x80, 0x00, 0x00 });
}

test "itof" {
    try testing.data(itof, &.{ 0xfe, 0xff, 0xff, 0xff }, &.{ 0xcb, 0x80, 0x00, 0x00 });
    try testing.data(itof, &.{ 0x80, 0x00, 0x00, 0x00 }, &.{ 0xcf, 0x00, 0x00, 0x00 });
}

test "ftoi" {
    try testing.data(ftoi, &.{ 0xbf, 0x00, 0x00, 0x00 }, &.{ 0x00, 0x00, 0x00, 0x00, 0x01 });
    try testing.data(ftoi, &.{ 0xc0, 0xe0, 0x00, 0x00 }, &.{ 0xff, 0xff, 0xff, 0xf9, 0x00 });
    try testing.data(ftoi, &.{ 0x4f, 0x00, 0x00, 0x00 }, &.{ 0x7f, 0xff, 0xff, 0xff, 0x02 });
    try testing.data(ftoi, &.{ 0xff, 0x80, 0x00, 0x00 }, &.{ 0x80, 0x00, 0x00, 0x00, 0x02 });
    try testing.data(ftoi, &.{ 0xff, 0xc0, 0x01, 0x23 }, &.{ 0x00, 0x00, 0x00, 0x00, 0x03 });
}

test "utof" {
    try testing.data(utof, &.{ 0x01, 0x00, 0x00, 0x01 }, &.{ 0x4b, 0x80, 0x00, 0x00 });
    try testing.data(utof, &.{ 0xff, 0xff, 0xff, 0xff }, &.{ 0x4f, 0x80, 0x00, 0x00 });
}

test "ftou" {
    try testing.data(ftou, &.{ 0xbf, 0x00, 0x00, 0x00 }, &.{ 0x00, 0x00, 0x00, 0x00, 0x01 });
    try testing.data(ftou, &.{ 0x40, 0xe0, 0x00, 0x00 }, &.{ 0x00, 0x00, 0x00, 0x07, 0x00 });
    try testing.data(ftou, &.{ 0x4f, 0x80, 0x00, 0x00 }, &.{ 0xff, 0xff, 0xff, 0xff, 0x02 });
    try testing.data(ftou, &.{ 0xbf, 0x80, 0x00, 0x00 }, &.{ 0x00, 0x00, 0x00, 0x00, 0x02 });
    try testing.data(ftou, &.{ 0xff, 0xc0, 0x01, 0x23 }, &.{ 0x00, 0x00, 0x00, 0x00, 0x03 });
}
