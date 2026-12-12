const Context = @import("context.zig").Context;
const std = @import("std");
const testing = @import("instruction_testing.zig");

/// Add 8-bit integers.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// The result wraps modulo 2^8.
pub fn add(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u8);
    const a = try stack.peekAt(u8, 1);
    try stack.replaceInt(2, u8, a +% b);
}

/// Subtract 8-bit integers.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// The result wraps modulo 2^8.
pub fn sub(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u8);
    const a = try stack.peekAt(u8, 1);
    try stack.replaceInt(2, u8, a -% b);
}

/// Multiply 8-bit integers.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// The result wraps modulo 2^8.
pub fn mul(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u8);
    const a = try stack.peekAt(u8, 1);
    try stack.replaceInt(2, u8, a *% b);
}

/// Divide unsigned 8-bit integers.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// The quotient truncates toward zero.
/// Returns `error.EDivisionByZero` if the divisor is zero.
pub fn div(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u8);
    const a = try stack.peekAt(u8, 1);
    if (b == 0) return error.EDivisionByZero;
    try stack.replaceInt(2, u8, @divTrunc(a, b));
}

/// Find the unsigned 8-bit remainder.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// Returns `error.EDivisionByZero` if the divisor is zero.
pub fn mod(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u8);
    const a = try stack.peekAt(u8, 1);
    if (b == 0) return error.EDivisionByZero;
    try stack.replaceInt(2, u8, @rem(a, b));
}

/// Divide signed 8-bit integers.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// The quotient truncates toward zero.
/// Returns `error.EDivisionByZero` if the divisor is zero.
/// Returns `error.Overflow` for the minimum signed value divided by -1.
pub fn divS(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i8);
    const a = try stack.peekAt(i8, 1);
    if (b == 0) return error.EDivisionByZero;
    // The minimum signed value has no positive counterpart at this width.
    if (a == std.math.minInt(i8) and b == -1) return error.Overflow;
    try stack.replaceInt(2, i8, @divTrunc(a, b));
}

/// Find the signed 8-bit remainder.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// The remainder takes the sign of the dividend.
/// Returns `error.EDivisionByZero` if the divisor is zero.
/// The minimum signed value modulo -1 gives zero.
pub fn modS(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i8);
    const a = try stack.peekAt(i8, 1);
    if (b == 0) return error.EDivisionByZero;
    // A divisor of -1 leaves zero even when the quotient would overflow.
    try stack.replaceInt(2, i8, if (b == -1) 0 else a - @divTrunc(a, b) * b);
}

/// Multiply unsigned 8-bit integers into a 16-bit product.
///
/// Stack: `[ a0 b0 ] ? [ c0 c1 ]`
pub fn mulWU(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u8);
    const a = try stack.peekAt(u8, 1);
    try stack.replaceInt(2, u16, @as(u16, a) * b);
}

/// Multiply signed 8-bit integers into a 16-bit product.
///
/// Stack: `[ a0 b0 ] ? [ c0 c1 ]`
pub fn mulWS(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i8);
    const a = try stack.peekAt(i8, 1);
    try stack.replaceInt(2, i16, @as(i16, a) * b);
}

/// Negate a 8-bit integer.
///
/// Stack: `[ a0 ] ? [ b0 ]`
///
/// The result wraps modulo 2^8.
pub fn neg(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peek(u8);
    try stack.replaceInt(1, u8, 0 -% a);
}

/// Add 8-bit integers with carry.
///
/// Stack: `[ a0 b0 c0 ] ? [ d0 e0 ]`
///
/// `c0` is the carry in, and `e0` is the carry out.
/// Returns `error.InvalidOperand` if `c0` is outside 0?1.
pub fn adc(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const carry = try stack.peek(u8);
    const b = try stack.peekAt(u8, 1);
    const a = try stack.peekAt(u8, 2);
    if (carry > 1) return error.InvalidOperand;
    // Either addition can produce the outgoing carry.
    const partial = @addWithOverflow(a, b);
    const result = @addWithOverflow(partial[0], @as(u8, carry));
    var bytes: [2]u8 = undefined;
    std.mem.writeInt(u8, bytes[0..1], result[0], .big);
    bytes[1] = partial[1] | result[1];
    try stack.replace(3, &bytes);
}

/// Subtract 8-bit integers with borrow.
///
/// Stack: `[ a0 b0 c0 ] ? [ d0 e0 ]`
///
/// `c0` is the borrow in, and `e0` is the borrow out.
/// Returns `error.InvalidOperand` if `c0` is outside 0?1.
pub fn sbb(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const carry = try stack.peek(u8);
    const b = try stack.peekAt(u8, 1);
    const a = try stack.peekAt(u8, 2);
    if (carry > 1) return error.InvalidOperand;
    // Either subtraction can produce the outgoing borrow.
    const partial = @subWithOverflow(a, b);
    const result = @subWithOverflow(partial[0], @as(u8, carry));
    var bytes: [2]u8 = undefined;
    std.mem.writeInt(u8, bytes[0..1], result[0], .big);
    bytes[1] = partial[1] | result[1];
    try stack.replace(3, &bytes);
}

/// Add 16-bit integers.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 c1 ]`
///
/// The result wraps modulo 2^16.
pub fn add16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u16);
    const a = try stack.peekAt(u16, 2);
    try stack.replaceInt(4, u16, a +% b);
}

/// Subtract 16-bit integers.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 c1 ]`
///
/// The result wraps modulo 2^16.
pub fn sub16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u16);
    const a = try stack.peekAt(u16, 2);
    try stack.replaceInt(4, u16, a -% b);
}

/// Multiply 16-bit integers.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 c1 ]`
///
/// The result wraps modulo 2^16.
pub fn mul16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u16);
    const a = try stack.peekAt(u16, 2);
    try stack.replaceInt(4, u16, a *% b);
}

/// Divide unsigned 16-bit integers.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 c1 ]`
///
/// The quotient truncates toward zero.
/// Returns `error.EDivisionByZero` if the divisor is zero.
pub fn div16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u16);
    const a = try stack.peekAt(u16, 2);
    if (b == 0) return error.EDivisionByZero;
    try stack.replaceInt(4, u16, @divTrunc(a, b));
}

/// Find the unsigned 16-bit remainder.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 c1 ]`
///
/// Returns `error.EDivisionByZero` if the divisor is zero.
pub fn mod16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u16);
    const a = try stack.peekAt(u16, 2);
    if (b == 0) return error.EDivisionByZero;
    try stack.replaceInt(4, u16, @rem(a, b));
}

/// Divide signed 16-bit integers.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 c1 ]`
///
/// The quotient truncates toward zero.
/// Returns `error.EDivisionByZero` if the divisor is zero.
/// Returns `error.Overflow` for the minimum signed value divided by -1.
pub fn divS16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i16);
    const a = try stack.peekAt(i16, 2);
    if (b == 0) return error.EDivisionByZero;
    // The minimum signed value has no positive counterpart at this width.
    if (a == std.math.minInt(i16) and b == -1) return error.Overflow;
    try stack.replaceInt(4, i16, @divTrunc(a, b));
}

/// Find the signed 16-bit remainder.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 c1 ]`
///
/// The remainder takes the sign of the dividend.
/// Returns `error.EDivisionByZero` if the divisor is zero.
/// The minimum signed value modulo -1 gives zero.
pub fn modS16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i16);
    const a = try stack.peekAt(i16, 2);
    if (b == 0) return error.EDivisionByZero;
    // A divisor of -1 leaves zero even when the quotient would overflow.
    try stack.replaceInt(4, i16, if (b == -1) 0 else a - @divTrunc(a, b) * b);
}

/// Multiply unsigned 16-bit integers into a 32-bit product.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 c1 c2 c3 ]`
pub fn mulWU16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u16);
    const a = try stack.peekAt(u16, 2);
    try stack.replaceInt(4, u32, @as(u32, a) * b);
}

/// Multiply signed 16-bit integers into a 32-bit product.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 c1 c2 c3 ]`
pub fn mulWS16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i16);
    const a = try stack.peekAt(i16, 2);
    try stack.replaceInt(4, i32, @as(i32, a) * b);
}

/// Negate a 16-bit integer.
///
/// Stack: `[ a0 a1 ] ? [ b0 b1 ]`
///
/// The result wraps modulo 2^16.
pub fn neg16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peek(u16);
    try stack.replaceInt(2, u16, 0 -% a);
}

/// Add 16-bit integers with carry.
///
/// Stack: `[ a0 a1 b0 b1 c0 ] ? [ d0 d1 e0 ]`
///
/// `c0` is the carry in, and `e0` is the carry out.
/// Returns `error.InvalidOperand` if `c0` is outside 0?1.
pub fn adc16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const carry = try stack.peek(u8);
    const b = try stack.peekAt(u16, 1);
    const a = try stack.peekAt(u16, 3);
    if (carry > 1) return error.InvalidOperand;
    // Either addition can produce the outgoing carry.
    const partial = @addWithOverflow(a, b);
    const result = @addWithOverflow(partial[0], @as(u16, carry));
    var bytes: [3]u8 = undefined;
    std.mem.writeInt(u16, bytes[0..2], result[0], .big);
    bytes[2] = partial[1] | result[1];
    try stack.replace(5, &bytes);
}

/// Subtract 16-bit integers with borrow.
///
/// Stack: `[ a0 a1 b0 b1 c0 ] ? [ d0 d1 e0 ]`
///
/// `c0` is the borrow in, and `e0` is the borrow out.
/// Returns `error.InvalidOperand` if `c0` is outside 0?1.
pub fn sbb16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const carry = try stack.peek(u8);
    const b = try stack.peekAt(u16, 1);
    const a = try stack.peekAt(u16, 3);
    if (carry > 1) return error.InvalidOperand;
    // Either subtraction can produce the outgoing borrow.
    const partial = @subWithOverflow(a, b);
    const result = @subWithOverflow(partial[0], @as(u16, carry));
    var bytes: [3]u8 = undefined;
    std.mem.writeInt(u16, bytes[0..2], result[0], .big);
    bytes[2] = partial[1] | result[1];
    try stack.replace(5, &bytes);
}

/// Add 32-bit integers.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 c1 c2 c3 ]`
///
/// The result wraps modulo 2^32.
pub fn add32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u32);
    const a = try stack.peekAt(u32, 4);
    try stack.replaceInt(8, u32, a +% b);
}

/// Subtract 32-bit integers.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 c1 c2 c3 ]`
///
/// The result wraps modulo 2^32.
pub fn sub32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u32);
    const a = try stack.peekAt(u32, 4);
    try stack.replaceInt(8, u32, a -% b);
}

/// Multiply 32-bit integers.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 c1 c2 c3 ]`
///
/// The result wraps modulo 2^32.
pub fn mul32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u32);
    const a = try stack.peekAt(u32, 4);
    try stack.replaceInt(8, u32, a *% b);
}

/// Divide unsigned 32-bit integers.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 c1 c2 c3 ]`
///
/// The quotient truncates toward zero.
/// Returns `error.EDivisionByZero` if the divisor is zero.
pub fn div32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u32);
    const a = try stack.peekAt(u32, 4);
    if (b == 0) return error.EDivisionByZero;
    try stack.replaceInt(8, u32, @divTrunc(a, b));
}

/// Find the unsigned 32-bit remainder.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 c1 c2 c3 ]`
///
/// Returns `error.EDivisionByZero` if the divisor is zero.
pub fn mod32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u32);
    const a = try stack.peekAt(u32, 4);
    if (b == 0) return error.EDivisionByZero;
    try stack.replaceInt(8, u32, @rem(a, b));
}

/// Divide signed 32-bit integers.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 c1 c2 c3 ]`
///
/// The quotient truncates toward zero.
/// Returns `error.EDivisionByZero` if the divisor is zero.
/// Returns `error.Overflow` for the minimum signed value divided by -1.
pub fn divS32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i32);
    const a = try stack.peekAt(i32, 4);
    if (b == 0) return error.EDivisionByZero;
    // The minimum signed value has no positive counterpart at this width.
    if (a == std.math.minInt(i32) and b == -1) return error.Overflow;
    try stack.replaceInt(8, i32, @divTrunc(a, b));
}

/// Find the signed 32-bit remainder.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 c1 c2 c3 ]`
///
/// The remainder takes the sign of the dividend.
/// Returns `error.EDivisionByZero` if the divisor is zero.
/// The minimum signed value modulo -1 gives zero.
pub fn modS32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i32);
    const a = try stack.peekAt(i32, 4);
    if (b == 0) return error.EDivisionByZero;
    // A divisor of -1 leaves zero even when the quotient would overflow.
    try stack.replaceInt(8, i32, if (b == -1) 0 else a - @divTrunc(a, b) * b);
}

/// Multiply unsigned 32-bit integers into a 64-bit product.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 c1 c2 c3 c4 c5 c6 c7 ]`
pub fn mulWU32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u32);
    const a = try stack.peekAt(u32, 4);
    try stack.replaceInt(8, u64, @as(u64, a) * b);
}

/// Multiply signed 32-bit integers into a 64-bit product.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 c1 c2 c3 c4 c5 c6 c7 ]`
pub fn mulWS32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i32);
    const a = try stack.peekAt(i32, 4);
    try stack.replaceInt(8, i64, @as(i64, a) * b);
}

/// Negate a 32-bit integer.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 b2 b3 ]`
///
/// The result wraps modulo 2^32.
pub fn neg32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peek(u32);
    try stack.replaceInt(4, u32, 0 -% a);
}

/// Add 32-bit integers with carry.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 c0 ] ? [ d0 d1 d2 d3 e0 ]`
///
/// `c0` is the carry in, and `e0` is the carry out.
/// Returns `error.InvalidOperand` if `c0` is outside 0?1.
pub fn adc32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const carry = try stack.peek(u8);
    const b = try stack.peekAt(u32, 1);
    const a = try stack.peekAt(u32, 5);
    if (carry > 1) return error.InvalidOperand;
    // Either addition can produce the outgoing carry.
    const partial = @addWithOverflow(a, b);
    const result = @addWithOverflow(partial[0], @as(u32, carry));
    var bytes: [5]u8 = undefined;
    std.mem.writeInt(u32, bytes[0..4], result[0], .big);
    bytes[4] = partial[1] | result[1];
    try stack.replace(9, &bytes);
}

/// Subtract 32-bit integers with borrow.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 c0 ] ? [ d0 d1 d2 d3 e0 ]`
///
/// `c0` is the borrow in, and `e0` is the borrow out.
/// Returns `error.InvalidOperand` if `c0` is outside 0?1.
pub fn sbb32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const carry = try stack.peek(u8);
    const b = try stack.peekAt(u32, 1);
    const a = try stack.peekAt(u32, 5);
    if (carry > 1) return error.InvalidOperand;
    // Either subtraction can produce the outgoing borrow.
    const partial = @subWithOverflow(a, b);
    const result = @subWithOverflow(partial[0], @as(u32, carry));
    var bytes: [5]u8 = undefined;
    std.mem.writeInt(u32, bytes[0..4], result[0], .big);
    bytes[4] = partial[1] | result[1];
    try stack.replace(9, &bytes);
}

test "add" {
    try testing.data(add, &.{ 0xff, 0x02 }, &.{0x01});
}

test "sub" {
    try testing.data(sub, &.{ 0x00, 0x01 }, &.{0xff});
}

test "mul" {
    try testing.data(mul, &.{ 0xff, 0x02 }, &.{0xfe});
}

test "div" {
    try testing.data(div, &.{ 0x0b, 0x03 }, &.{0x03});
    try testing.failure(div, &.{ 0x67, 0x00 }, error.EDivisionByZero);
}

test "mod" {
    try testing.data(mod, &.{ 0x0b, 0x03 }, &.{0x02});
    try testing.failure(mod, &.{ 0x67, 0x00 }, error.EDivisionByZero);
}

test "divS" {
    try testing.data(divS, &.{ 0xf5, 0x03 }, &.{0xfd});
    try testing.failure(divS, &.{ 0x67, 0x00 }, error.EDivisionByZero);
    try testing.failure(divS, &.{ 0x80, 0xff }, error.Overflow);
}

test "modS" {
    try testing.data(modS, &.{ 0xf5, 0x03 }, &.{0xfe});
    try testing.data(modS, &.{ 0xf5, 0xfd }, &.{0xfe});
    try testing.failure(modS, &.{ 0x67, 0x00 }, error.EDivisionByZero);
    try testing.data(modS, &.{ 0x80, 0xff }, &.{0x00});
}

test "mulWU" {
    try testing.data(mulWU, &.{ 0xff, 0x02 }, &.{ 0x01, 0xfe });
}

test "mulWS" {
    try testing.data(mulWS, &.{ 0xf9, 0x03 }, &.{ 0xff, 0xeb });
}

test "neg" {
    try testing.data(neg, &.{0x03}, &.{0xfd});
}

test "adc" {
    try testing.data(adc, &.{ 0xff, 0x00, 0x01 }, &.{ 0x00, 0x01 });
    try testing.failure(adc, &.{ 0x67, 0x98, 0x02 }, error.InvalidOperand);
}

test "sbb" {
    try testing.data(sbb, &.{ 0x00, 0x00, 0x01 }, &.{ 0xff, 0x01 });
    try testing.failure(sbb, &.{ 0x67, 0x98, 0x02 }, error.InvalidOperand);
}

test "add16" {
    try testing.data(add16, &.{ 0xff, 0xff, 0x00, 0x02 }, &.{ 0x00, 0x01 });
}

test "sub16" {
    try testing.data(sub16, &.{ 0x00, 0x00, 0x00, 0x01 }, &.{ 0xff, 0xff });
}

test "mul16" {
    try testing.data(mul16, &.{ 0xff, 0xff, 0x00, 0x02 }, &.{ 0xff, 0xfe });
}

test "div16" {
    try testing.data(div16, &.{ 0x00, 0x0b, 0x00, 0x03 }, &.{ 0x00, 0x03 });
    try testing.failure(div16, &.{ 0x45, 0x67, 0x00, 0x00 }, error.EDivisionByZero);
}

test "mod16" {
    try testing.data(mod16, &.{ 0x00, 0x0b, 0x00, 0x03 }, &.{ 0x00, 0x02 });
    try testing.failure(mod16, &.{ 0x45, 0x67, 0x00, 0x00 }, error.EDivisionByZero);
}

test "divS16" {
    try testing.data(divS16, &.{ 0xff, 0xf5, 0x00, 0x03 }, &.{ 0xff, 0xfd });
    try testing.failure(divS16, &.{ 0x45, 0x67, 0x00, 0x00 }, error.EDivisionByZero);
    try testing.failure(divS16, &.{ 0x80, 0x00, 0xff, 0xff }, error.Overflow);
}

test "modS16" {
    try testing.data(modS16, &.{ 0xff, 0xf5, 0x00, 0x03 }, &.{ 0xff, 0xfe });
    try testing.failure(modS16, &.{ 0x45, 0x67, 0x00, 0x00 }, error.EDivisionByZero);
    try testing.data(modS16, &.{ 0x80, 0x00, 0xff, 0xff }, &.{ 0x00, 0x00 });
}

test "mulWU16" {
    try testing.data(mulWU16, &.{ 0xff, 0xff, 0x00, 0x02 }, &.{ 0x00, 0x01, 0xff, 0xfe });
}

test "mulWS16" {
    try testing.data(mulWS16, &.{ 0xff, 0xf9, 0x00, 0x03 }, &.{ 0xff, 0xff, 0xff, 0xeb });
}

test "neg16" {
    try testing.data(neg16, &.{ 0x00, 0x03 }, &.{ 0xff, 0xfd });
}

test "adc16" {
    try testing.data(adc16, &.{ 0xff, 0xff, 0x00, 0x00, 0x01 }, &.{ 0x00, 0x00, 0x01 });
    try testing.failure(adc16, &.{ 0x45, 0x67, 0xba, 0x98, 0x02 }, error.InvalidOperand);
}

test "sbb16" {
    try testing.data(sbb16, &.{ 0x00, 0x00, 0x00, 0x00, 0x01 }, &.{ 0xff, 0xff, 0x01 });
    try testing.failure(sbb16, &.{ 0x45, 0x67, 0xba, 0x98, 0x02 }, error.InvalidOperand);
}

test "add32" {
    try testing.data(add32, &.{ 0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x02 }, &.{ 0x00, 0x00, 0x00, 0x01 });
}

test "sub32" {
    try testing.data(sub32, &.{ 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01 }, &.{ 0xff, 0xff, 0xff, 0xff });
}

test "mul32" {
    try testing.data(mul32, &.{ 0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x02 }, &.{ 0xff, 0xff, 0xff, 0xfe });
}

test "div32" {
    try testing.data(div32, &.{ 0x00, 0x00, 0x00, 0x0b, 0x00, 0x00, 0x00, 0x03 }, &.{ 0x00, 0x00, 0x00, 0x03 });
    try testing.failure(div32, &.{ 0x81, 0x23, 0x45, 0x67, 0x00, 0x00, 0x00, 0x00 }, error.EDivisionByZero);
}

test "mod32" {
    try testing.data(mod32, &.{ 0x00, 0x00, 0x00, 0x0b, 0x00, 0x00, 0x00, 0x03 }, &.{ 0x00, 0x00, 0x00, 0x02 });
    try testing.failure(mod32, &.{ 0x81, 0x23, 0x45, 0x67, 0x00, 0x00, 0x00, 0x00 }, error.EDivisionByZero);
}

test "divS32" {
    try testing.data(divS32, &.{ 0xff, 0xff, 0xff, 0xf5, 0x00, 0x00, 0x00, 0x03 }, &.{ 0xff, 0xff, 0xff, 0xfd });
    try testing.failure(divS32, &.{ 0x81, 0x23, 0x45, 0x67, 0x00, 0x00, 0x00, 0x00 }, error.EDivisionByZero);
    try testing.failure(divS32, &.{ 0x80, 0x00, 0x00, 0x00, 0xff, 0xff, 0xff, 0xff }, error.Overflow);
}

test "modS32" {
    try testing.data(modS32, &.{ 0xff, 0xff, 0xff, 0xf5, 0x00, 0x00, 0x00, 0x03 }, &.{ 0xff, 0xff, 0xff, 0xfe });
    try testing.failure(modS32, &.{ 0x81, 0x23, 0x45, 0x67, 0x00, 0x00, 0x00, 0x00 }, error.EDivisionByZero);
    try testing.data(modS32, &.{ 0x80, 0x00, 0x00, 0x00, 0xff, 0xff, 0xff, 0xff }, &.{ 0x00, 0x00, 0x00, 0x00 });
}

test "mulWU32" {
    try testing.data(mulWU32, &.{ 0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x02 }, &.{ 0x00, 0x00, 0x00, 0x01, 0xff, 0xff, 0xff, 0xfe });
}

test "mulWS32" {
    try testing.data(mulWS32, &.{ 0xff, 0xff, 0xff, 0xf9, 0x00, 0x00, 0x00, 0x03 }, &.{ 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xeb });
}

test "neg32" {
    try testing.data(neg32, &.{ 0x00, 0x00, 0x00, 0x03 }, &.{ 0xff, 0xff, 0xff, 0xfd });
}

test "adc32" {
    try testing.data(adc32, &.{ 0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x00, 0x01 }, &.{ 0x00, 0x00, 0x00, 0x00, 0x01 });
    try testing.failure(adc32, &.{ 0x81, 0x23, 0x45, 0x67, 0xfe, 0xdc, 0xba, 0x98, 0x02 }, error.InvalidOperand);
}

test "sbb32" {
    try testing.data(sbb32, &.{ 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x01 }, &.{ 0xff, 0xff, 0xff, 0xff, 0x01 });
    try testing.failure(sbb32, &.{ 0x81, 0x23, 0x45, 0x67, 0xfe, 0xdc, 0xba, 0x98, 0x02 }, error.InvalidOperand);
}
