const Context = @import("context.zig").Context;
const std = @import("std");
const testing = @import("instruction_testing.zig");

/// Copy the second byte to the top.
///
/// Stack: `[ a0 b0 ] ? [ a0 b0 a0 ]`
pub fn over(ctx: *Context) !void {
    const stack = ctx.data_stack;
    try stack.push(u8, try stack.peekAt(u8, 1));
}

/// Rotate the top three 8-bit values.
///
/// Stack: `[ a0 b0 c0 ] ? [ b0 c0 a0 ]`
pub fn rot(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const c = try stack.peek(u8);
    const b = try stack.peekAt(u8, 1);
    const a = try stack.peekAt(u8, 2);
    // Write the deepest value last so it becomes the new top.
    var result: [3]u8 = undefined;
    std.mem.writeInt(u8, result[0..1], b, .big);
    std.mem.writeInt(u8, result[1..2], c, .big);
    std.mem.writeInt(u8, result[2..3], a, .big);
    try stack.replace(3, &result);
}

/// Discard the second byte.
///
/// Stack: `[ a0 b0 ] ? [ b0 ]`
pub fn nip(ctx: *Context) !void {
    const stack = ctx.data_stack;
    try stack.replaceInt(2, u8, try stack.peek(u8));
}

/// Copy a byte from depth.
///
/// Stack: `[ a0 ... n0 ] ? [ a0 ... a0 ]`
///
/// `n0` counts bytes above the value. Use `0` for `dup` or `1` for `over`.
/// Returns `error.Underflow` if the requested value extends below the stack.
pub fn pick(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const depth: usize = try stack.peek(u8);
    const value = try stack.peekAt(u8, depth + 1);
    try stack.replaceInt(1, u8, value);
}

/// Copy the second 16-bit value to the top.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ a0 a1 b0 b1 a0 a1 ]`
pub fn over16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    try stack.push(u16, try stack.peekAt(u16, 2));
}

/// Rotate the top three 16-bit values.
///
/// Stack: `[ a0 a1 b0 b1 c0 c1 ] ? [ b0 b1 c0 c1 a0 a1 ]`
pub fn rot16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const c = try stack.peek(u16);
    const b = try stack.peekAt(u16, 2);
    const a = try stack.peekAt(u16, 4);
    // Write the deepest value last so it becomes the new top.
    var result: [6]u8 = undefined;
    std.mem.writeInt(u16, result[0..2], b, .big);
    std.mem.writeInt(u16, result[2..4], c, .big);
    std.mem.writeInt(u16, result[4..6], a, .big);
    try stack.replace(6, &result);
}

/// Discard the second 16-bit value.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ b0 b1 ]`
pub fn nip16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    try stack.replaceInt(4, u16, try stack.peek(u16));
}

/// Copy a 16-bit value from depth.
///
/// Stack: `[ a0 a1 ... n0 ] ? [ a0 a1 ... a0 a1 ]`
///
/// `n0` counts bytes above the value. Use `0` for `dup16` or `2` for `over16`.
/// Returns `error.Underflow` if the requested value extends below the stack.
pub fn pick16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const depth: usize = try stack.peek(u8);
    const value = try stack.peekAt(u16, depth + 1);
    try stack.replaceInt(1, u16, value);
}

/// Copy the second 32-bit value to the top.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ a0 a1 a2 a3 b0 b1 b2 b3 a0 a1 a2 a3 ]`
pub fn over32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    try stack.push(u32, try stack.peekAt(u32, 4));
}

/// Rotate the top three 32-bit values.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 c0 c1 c2 c3 ] ? [ b0 b1 b2 b3 c0 c1 c2 c3 a0 a1 a2 a3 ]`
pub fn rot32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const c = try stack.peek(u32);
    const b = try stack.peekAt(u32, 4);
    const a = try stack.peekAt(u32, 8);
    // Write the deepest value last so it becomes the new top.
    var result: [12]u8 = undefined;
    std.mem.writeInt(u32, result[0..4], b, .big);
    std.mem.writeInt(u32, result[4..8], c, .big);
    std.mem.writeInt(u32, result[8..12], a, .big);
    try stack.replace(12, &result);
}

/// Discard the second 32-bit value.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ b0 b1 b2 b3 ]`
pub fn nip32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    try stack.replaceInt(8, u32, try stack.peek(u32));
}

/// Copy a 32-bit value from depth.
///
/// Stack: `[ a0 a1 a2 a3 ... n0 ] ? [ a0 a1 a2 a3 ... a0 a1 a2 a3 ]`
///
/// `n0` counts bytes above the value. Use `0` for `dup32` or `4` for `over32`.
/// Returns `error.Underflow` if the requested value extends below the stack.
pub fn pick32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const depth: usize = try stack.peek(u8);
    const value = try stack.peekAt(u32, depth + 1);
    try stack.replaceInt(1, u32, value);
}

test "over" {
    try testing.data(over, &.{ 0x67, 0x98 }, &.{ 0x67, 0x98, 0x67 });
}

test "rot" {
    try testing.data(rot, &.{ 0x67, 0x98, 0xdf }, &.{ 0x98, 0xdf, 0x67 });
}

test "nip" {
    try testing.data(nip, &.{ 0x67, 0x98 }, &.{0x98});
}

test "pick" {
    try testing.data(pick, &.{ 0x67, 0xfe, 0x01 }, &.{ 0x67, 0xfe, 0x67 });
    try testing.failure(pick, &.{ 0x67, 0x01 }, error.Underflow);
}

test "over16" {
    try testing.data(over16, &.{ 0x45, 0x67, 0xba, 0x98 }, &.{ 0x45, 0x67, 0xba, 0x98, 0x45, 0x67 });
}

test "rot16" {
    try testing.data(rot16, &.{ 0x45, 0x67, 0xba, 0x98, 0x9b, 0xdf }, &.{ 0xba, 0x98, 0x9b, 0xdf, 0x45, 0x67 });
}

test "nip16" {
    try testing.data(nip16, &.{ 0x45, 0x67, 0xba, 0x98 }, &.{ 0xba, 0x98 });
}

test "pick16" {
    try testing.data(pick16, &.{ 0x45, 0x67, 0xfe, 0x01 }, &.{ 0x45, 0x67, 0xfe, 0x45, 0x67 });
    try testing.failure(pick16, &.{ 0x45, 0x67, 0x01 }, error.Underflow);
}

test "over32" {
    try testing.data(over32, &.{ 0x81, 0x23, 0x45, 0x67, 0xfe, 0xdc, 0xba, 0x98 }, &.{ 0x81, 0x23, 0x45, 0x67, 0xfe, 0xdc, 0xba, 0x98, 0x81, 0x23, 0x45, 0x67 });
}

test "rot32" {
    try testing.data(rot32, &.{ 0x81, 0x23, 0x45, 0x67, 0xfe, 0xdc, 0xba, 0x98, 0x13, 0x57, 0x9b, 0xdf }, &.{ 0xfe, 0xdc, 0xba, 0x98, 0x13, 0x57, 0x9b, 0xdf, 0x81, 0x23, 0x45, 0x67 });
}

test "nip32" {
    try testing.data(nip32, &.{ 0x81, 0x23, 0x45, 0x67, 0xfe, 0xdc, 0xba, 0x98 }, &.{ 0xfe, 0xdc, 0xba, 0x98 });
}

test "pick32" {
    try testing.data(pick32, &.{ 0x81, 0x23, 0x45, 0x67, 0xfe, 0x01 }, &.{ 0x81, 0x23, 0x45, 0x67, 0xfe, 0x81, 0x23, 0x45, 0x67 });
    try testing.failure(pick32, &.{ 0x81, 0x23, 0x45, 0x67, 0x01 }, error.Underflow);
}
