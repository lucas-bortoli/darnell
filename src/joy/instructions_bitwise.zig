const Context = @import("context.zig").Context;
const std = @import("std");
const testing = @import("instruction_testing.zig");

/// Compute bitwise AND on 8-bit values.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
pub fn @"and"(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u8);
    const a = try stack.peekAt(u8, 1);
    try stack.replaceInt(2, u8, a & b);
}

/// Compute bitwise OR on 8-bit values.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
pub fn @"or"(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u8);
    const a = try stack.peekAt(u8, 1);
    try stack.replaceInt(2, u8, a | b);
}

/// Compute bitwise XOR on 8-bit values.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
pub fn xor(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u8);
    const a = try stack.peekAt(u8, 1);
    try stack.replaceInt(2, u8, a ^ b);
}

/// Invert the bits of a byte.
///
/// Stack: `[ a0 ] ? [ b0 ]`
pub fn not(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peek(u8);
    try stack.replaceInt(1, u8, ~a);
}

/// Compute bitwise AND on 16-bit values.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 c1 ]`
pub fn and16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u16);
    const a = try stack.peekAt(u16, 2);
    try stack.replaceInt(4, u16, a & b);
}

/// Compute bitwise OR on 16-bit values.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 c1 ]`
pub fn or16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u16);
    const a = try stack.peekAt(u16, 2);
    try stack.replaceInt(4, u16, a | b);
}

/// Compute bitwise XOR on 16-bit values.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 c1 ]`
pub fn xor16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u16);
    const a = try stack.peekAt(u16, 2);
    try stack.replaceInt(4, u16, a ^ b);
}

/// Invert the bits of a 16-bit value.
///
/// Stack: `[ a0 a1 ] ? [ b0 b1 ]`
pub fn not16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peek(u16);
    try stack.replaceInt(2, u16, ~a);
}

/// Compute bitwise AND on 32-bit values.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 c1 c2 c3 ]`
pub fn and32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u32);
    const a = try stack.peekAt(u32, 4);
    try stack.replaceInt(8, u32, a & b);
}

/// Compute bitwise OR on 32-bit values.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 c1 c2 c3 ]`
pub fn or32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u32);
    const a = try stack.peekAt(u32, 4);
    try stack.replaceInt(8, u32, a | b);
}

/// Compute bitwise XOR on 32-bit values.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 c1 c2 c3 ]`
pub fn xor32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u32);
    const a = try stack.peekAt(u32, 4);
    try stack.replaceInt(8, u32, a ^ b);
}

/// Invert the bits of a 32-bit value.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 b2 b3 ]`
pub fn not32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const a = try stack.peek(u32);
    try stack.replaceInt(4, u32, ~a);
}

test "and" {
    try testing.data(@"and", &.{ 0x33, 0x55 }, &.{0x11});
}

test "or" {
    try testing.data(@"or", &.{ 0x33, 0x55 }, &.{0x77});
}

test "xor" {
    try testing.data(xor, &.{ 0x33, 0x55 }, &.{0x66});
}

test "not" {
    try testing.data(not, &.{0x67}, &.{0x98});
}

test "and16" {
    try testing.data(and16, &.{ 0x33, 0x33, 0x55, 0x55 }, &.{ 0x11, 0x11 });
}

test "or16" {
    try testing.data(or16, &.{ 0x33, 0x33, 0x55, 0x55 }, &.{ 0x77, 0x77 });
}

test "xor16" {
    try testing.data(xor16, &.{ 0x33, 0x33, 0x55, 0x55 }, &.{ 0x66, 0x66 });
}

test "not16" {
    try testing.data(not16, &.{ 0x45, 0x67 }, &.{ 0xba, 0x98 });
}

test "and32" {
    try testing.data(and32, &.{ 0x33, 0x33, 0x33, 0x33, 0x55, 0x55, 0x55, 0x55 }, &.{ 0x11, 0x11, 0x11, 0x11 });
}

test "or32" {
    try testing.data(or32, &.{ 0x33, 0x33, 0x33, 0x33, 0x55, 0x55, 0x55, 0x55 }, &.{ 0x77, 0x77, 0x77, 0x77 });
}

test "xor32" {
    try testing.data(xor32, &.{ 0x33, 0x33, 0x33, 0x33, 0x55, 0x55, 0x55, 0x55 }, &.{ 0x66, 0x66, 0x66, 0x66 });
}

test "not32" {
    try testing.data(not32, &.{ 0x81, 0x23, 0x45, 0x67 }, &.{ 0x7e, 0xdc, 0xba, 0x98 });
}
