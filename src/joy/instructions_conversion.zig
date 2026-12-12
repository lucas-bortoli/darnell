const Context = @import("context.zig").Context;
const std = @import("std");
const testing = @import("instruction_testing.zig");

/// Sign-extend a byte to 16 bits.
///
/// Stack: `[ a0 ] ? [ b0 a0 ]`
pub fn extS(ctx: *Context) !void {
    const stack = ctx.data_stack;
    try stack.replaceInt(1, i16, try stack.peek(i8));
}

/// Zero-extend a byte to 16 bits.
///
/// Stack: `[ a0 ] ? [ b0 a0 ]`
pub fn extU(ctx: *Context) !void {
    const stack = ctx.data_stack;
    try stack.replaceInt(1, u16, try stack.peek(u8));
}

/// Sign-extend a 16-bit value to 32 bits.
///
/// Stack: `[ a0 a1 ] ? [ b0 b1 a0 a1 ]`
pub fn extS16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    try stack.replaceInt(2, i32, try stack.peek(i16));
}

/// Zero-extend a 16-bit value to 32 bits.
///
/// Stack: `[ a0 a1 ] ? [ b0 b1 a0 a1 ]`
pub fn extU16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    try stack.replaceInt(2, u32, try stack.peek(u16));
}

/// Sign-extend a 32-bit value to 64 bits.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 b2 b3 a0 a1 a2 a3 ]`
pub fn extS32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    try stack.replaceInt(4, i64, try stack.peek(i32));
}

/// Zero-extend a 32-bit value to 64 bits.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 b2 b3 a0 a1 a2 a3 ]`
pub fn extU32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    try stack.replaceInt(4, u64, try stack.peek(u32));
}

test "extS" {
    try testing.data(extS, &.{0xfe}, &.{ 0xff, 0xfe });
}

test "extU" {
    try testing.data(extU, &.{0xfe}, &.{ 0x00, 0xfe });
}

test "extS16" {
    try testing.data(extS16, &.{ 0xff, 0xfe }, &.{ 0xff, 0xff, 0xff, 0xfe });
}

test "extU16" {
    try testing.data(extU16, &.{ 0xff, 0xfe }, &.{ 0x00, 0x00, 0xff, 0xfe });
}

test "extS32" {
    try testing.data(extS32, &.{ 0xff, 0xff, 0xff, 0xfe }, &.{ 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xff, 0xfe });
}

test "extU32" {
    try testing.data(extU32, &.{ 0xff, 0xff, 0xff, 0xfe }, &.{ 0x00, 0x00, 0x00, 0x00, 0xff, 0xff, 0xff, 0xfe });
}
