const Context = @import("context.zig").Context;
const std = @import("std");
const testing = @import("instruction_testing.zig");

/// Test 8-bit values for equality.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn eq(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u8);
    const a = try stack.peekAt(u8, 1);
    try stack.replaceInt(2, u8, @intFromBool(a == b));
}

/// Test 8-bit values for inequality.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn ne(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u8);
    const a = try stack.peekAt(u8, 1);
    try stack.replaceInt(2, u8, @intFromBool(a != b));
}

/// Test whether one signed 8-bit integer is less than another.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn ltS(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i8);
    const a = try stack.peekAt(i8, 1);
    try stack.replaceInt(2, u8, @intFromBool(a < b));
}

/// Test whether one unsigned 8-bit integer is less than another.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn ltU(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u8);
    const a = try stack.peekAt(u8, 1);
    try stack.replaceInt(2, u8, @intFromBool(a < b));
}

/// Test whether one signed 8-bit integer is less than or equal to another.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn leS(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i8);
    const a = try stack.peekAt(i8, 1);
    try stack.replaceInt(2, u8, @intFromBool(a <= b));
}

/// Test whether one unsigned 8-bit integer is less than or equal to another.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn leU(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u8);
    const a = try stack.peekAt(u8, 1);
    try stack.replaceInt(2, u8, @intFromBool(a <= b));
}

/// Test whether one signed 8-bit integer is greater than another.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn gtS(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i8);
    const a = try stack.peekAt(i8, 1);
    try stack.replaceInt(2, u8, @intFromBool(a > b));
}

/// Test whether one unsigned 8-bit integer is greater than another.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn gtU(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u8);
    const a = try stack.peekAt(u8, 1);
    try stack.replaceInt(2, u8, @intFromBool(a > b));
}

/// Test whether one signed 8-bit integer is greater than or equal to another.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn geS(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i8);
    const a = try stack.peekAt(i8, 1);
    try stack.replaceInt(2, u8, @intFromBool(a >= b));
}

/// Test whether one unsigned 8-bit integer is greater than or equal to another.
///
/// Stack: `[ a0 b0 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn geU(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u8);
    const a = try stack.peekAt(u8, 1);
    try stack.replaceInt(2, u8, @intFromBool(a >= b));
}

/// Test 16-bit values for equality.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn eq16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u16);
    const a = try stack.peekAt(u16, 2);
    try stack.replaceInt(4, u8, @intFromBool(a == b));
}

/// Test 16-bit values for inequality.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn ne16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u16);
    const a = try stack.peekAt(u16, 2);
    try stack.replaceInt(4, u8, @intFromBool(a != b));
}

/// Test whether one signed 16-bit integer is less than another.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn ltS16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i16);
    const a = try stack.peekAt(i16, 2);
    try stack.replaceInt(4, u8, @intFromBool(a < b));
}

/// Test whether one unsigned 16-bit integer is less than another.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn ltU16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u16);
    const a = try stack.peekAt(u16, 2);
    try stack.replaceInt(4, u8, @intFromBool(a < b));
}

/// Test whether one signed 16-bit integer is less than or equal to another.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn leS16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i16);
    const a = try stack.peekAt(i16, 2);
    try stack.replaceInt(4, u8, @intFromBool(a <= b));
}

/// Test whether one unsigned 16-bit integer is less than or equal to another.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn leU16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u16);
    const a = try stack.peekAt(u16, 2);
    try stack.replaceInt(4, u8, @intFromBool(a <= b));
}

/// Test whether one signed 16-bit integer is greater than another.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn gtS16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i16);
    const a = try stack.peekAt(i16, 2);
    try stack.replaceInt(4, u8, @intFromBool(a > b));
}

/// Test whether one unsigned 16-bit integer is greater than another.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn gtU16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u16);
    const a = try stack.peekAt(u16, 2);
    try stack.replaceInt(4, u8, @intFromBool(a > b));
}

/// Test whether one signed 16-bit integer is greater than or equal to another.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn geS16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i16);
    const a = try stack.peekAt(i16, 2);
    try stack.replaceInt(4, u8, @intFromBool(a >= b));
}

/// Test whether one unsigned 16-bit integer is greater than or equal to another.
///
/// Stack: `[ a0 a1 b0 b1 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn geU16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u16);
    const a = try stack.peekAt(u16, 2);
    try stack.replaceInt(4, u8, @intFromBool(a >= b));
}

/// Test 32-bit values for equality.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn eq32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u32);
    const a = try stack.peekAt(u32, 4);
    try stack.replaceInt(8, u8, @intFromBool(a == b));
}

/// Test 32-bit values for inequality.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn ne32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u32);
    const a = try stack.peekAt(u32, 4);
    try stack.replaceInt(8, u8, @intFromBool(a != b));
}

/// Test whether one signed 32-bit integer is less than another.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn ltS32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i32);
    const a = try stack.peekAt(i32, 4);
    try stack.replaceInt(8, u8, @intFromBool(a < b));
}

/// Test whether one unsigned 32-bit integer is less than another.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn ltU32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u32);
    const a = try stack.peekAt(u32, 4);
    try stack.replaceInt(8, u8, @intFromBool(a < b));
}

/// Test whether one signed 32-bit integer is less than or equal to another.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn leS32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i32);
    const a = try stack.peekAt(i32, 4);
    try stack.replaceInt(8, u8, @intFromBool(a <= b));
}

/// Test whether one unsigned 32-bit integer is less than or equal to another.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn leU32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u32);
    const a = try stack.peekAt(u32, 4);
    try stack.replaceInt(8, u8, @intFromBool(a <= b));
}

/// Test whether one signed 32-bit integer is greater than another.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn gtS32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i32);
    const a = try stack.peekAt(i32, 4);
    try stack.replaceInt(8, u8, @intFromBool(a > b));
}

/// Test whether one unsigned 32-bit integer is greater than another.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn gtU32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u32);
    const a = try stack.peekAt(u32, 4);
    try stack.replaceInt(8, u8, @intFromBool(a > b));
}

/// Test whether one signed 32-bit integer is greater than or equal to another.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn geS32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(i32);
    const a = try stack.peekAt(i32, 4);
    try stack.replaceInt(8, u8, @intFromBool(a >= b));
}

/// Test whether one unsigned 32-bit integer is greater than or equal to another.
///
/// Stack: `[ a0 a1 a2 a3 b0 b1 b2 b3 ] ? [ c0 ]`
///
/// Pushes 1 when the comparison holds and 0 otherwise.
pub fn geU32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const b = try stack.peek(u32);
    const a = try stack.peekAt(u32, 4);
    try stack.replaceInt(8, u8, @intFromBool(a >= b));
}

test "eq" {
    try testing.data(eq, &.{ 0xff, 0x01 }, &.{0x00});
    try testing.data(eq, &.{ 0x01, 0x01 }, &.{0x01});
    try testing.data(eq, &.{ 0x01, 0xff }, &.{0x00});
}

test "ne" {
    try testing.data(ne, &.{ 0xff, 0x01 }, &.{0x01});
    try testing.data(ne, &.{ 0x01, 0x01 }, &.{0x00});
    try testing.data(ne, &.{ 0x01, 0xff }, &.{0x01});
}

test "ltS" {
    try testing.data(ltS, &.{ 0xff, 0x01 }, &.{0x01});
    try testing.data(ltS, &.{ 0x01, 0x01 }, &.{0x00});
    try testing.data(ltS, &.{ 0x01, 0xff }, &.{0x00});
}

test "ltU" {
    try testing.data(ltU, &.{ 0xff, 0x01 }, &.{0x00});
    try testing.data(ltU, &.{ 0x01, 0x01 }, &.{0x00});
    try testing.data(ltU, &.{ 0x01, 0xff }, &.{0x01});
}

test "leS" {
    try testing.data(leS, &.{ 0xff, 0x01 }, &.{0x01});
    try testing.data(leS, &.{ 0x01, 0x01 }, &.{0x01});
    try testing.data(leS, &.{ 0x01, 0xff }, &.{0x00});
}

test "leU" {
    try testing.data(leU, &.{ 0xff, 0x01 }, &.{0x00});
    try testing.data(leU, &.{ 0x01, 0x01 }, &.{0x01});
    try testing.data(leU, &.{ 0x01, 0xff }, &.{0x01});
}

test "gtS" {
    try testing.data(gtS, &.{ 0xff, 0x01 }, &.{0x00});
    try testing.data(gtS, &.{ 0x01, 0x01 }, &.{0x00});
    try testing.data(gtS, &.{ 0x01, 0xff }, &.{0x01});
}

test "gtU" {
    try testing.data(gtU, &.{ 0xff, 0x01 }, &.{0x01});
    try testing.data(gtU, &.{ 0x01, 0x01 }, &.{0x00});
    try testing.data(gtU, &.{ 0x01, 0xff }, &.{0x00});
}

test "geS" {
    try testing.data(geS, &.{ 0xff, 0x01 }, &.{0x00});
    try testing.data(geS, &.{ 0x01, 0x01 }, &.{0x01});
    try testing.data(geS, &.{ 0x01, 0xff }, &.{0x01});
}

test "geU" {
    try testing.data(geU, &.{ 0xff, 0x01 }, &.{0x01});
    try testing.data(geU, &.{ 0x01, 0x01 }, &.{0x01});
    try testing.data(geU, &.{ 0x01, 0xff }, &.{0x00});
}

test "eq16" {
    try testing.data(eq16, &.{ 0xff, 0xff, 0x00, 0x01 }, &.{0x00});
    try testing.data(eq16, &.{ 0x00, 0x01, 0x00, 0x01 }, &.{0x01});
    try testing.data(eq16, &.{ 0x00, 0x01, 0xff, 0xff }, &.{0x00});
}

test "ne16" {
    try testing.data(ne16, &.{ 0xff, 0xff, 0x00, 0x01 }, &.{0x01});
    try testing.data(ne16, &.{ 0x00, 0x01, 0x00, 0x01 }, &.{0x00});
    try testing.data(ne16, &.{ 0x00, 0x01, 0xff, 0xff }, &.{0x01});
}

test "ltS16" {
    try testing.data(ltS16, &.{ 0xff, 0xff, 0x00, 0x01 }, &.{0x01});
    try testing.data(ltS16, &.{ 0x00, 0x01, 0x00, 0x01 }, &.{0x00});
    try testing.data(ltS16, &.{ 0x00, 0x01, 0xff, 0xff }, &.{0x00});
}

test "ltU16" {
    try testing.data(ltU16, &.{ 0xff, 0xff, 0x00, 0x01 }, &.{0x00});
    try testing.data(ltU16, &.{ 0x00, 0x01, 0x00, 0x01 }, &.{0x00});
    try testing.data(ltU16, &.{ 0x00, 0x01, 0xff, 0xff }, &.{0x01});
}

test "leS16" {
    try testing.data(leS16, &.{ 0xff, 0xff, 0x00, 0x01 }, &.{0x01});
    try testing.data(leS16, &.{ 0x00, 0x01, 0x00, 0x01 }, &.{0x01});
    try testing.data(leS16, &.{ 0x00, 0x01, 0xff, 0xff }, &.{0x00});
}

test "leU16" {
    try testing.data(leU16, &.{ 0xff, 0xff, 0x00, 0x01 }, &.{0x00});
    try testing.data(leU16, &.{ 0x00, 0x01, 0x00, 0x01 }, &.{0x01});
    try testing.data(leU16, &.{ 0x00, 0x01, 0xff, 0xff }, &.{0x01});
}

test "gtS16" {
    try testing.data(gtS16, &.{ 0xff, 0xff, 0x00, 0x01 }, &.{0x00});
    try testing.data(gtS16, &.{ 0x00, 0x01, 0x00, 0x01 }, &.{0x00});
    try testing.data(gtS16, &.{ 0x00, 0x01, 0xff, 0xff }, &.{0x01});
}

test "gtU16" {
    try testing.data(gtU16, &.{ 0xff, 0xff, 0x00, 0x01 }, &.{0x01});
    try testing.data(gtU16, &.{ 0x00, 0x01, 0x00, 0x01 }, &.{0x00});
    try testing.data(gtU16, &.{ 0x00, 0x01, 0xff, 0xff }, &.{0x00});
}

test "geS16" {
    try testing.data(geS16, &.{ 0xff, 0xff, 0x00, 0x01 }, &.{0x00});
    try testing.data(geS16, &.{ 0x00, 0x01, 0x00, 0x01 }, &.{0x01});
    try testing.data(geS16, &.{ 0x00, 0x01, 0xff, 0xff }, &.{0x01});
}

test "geU16" {
    try testing.data(geU16, &.{ 0xff, 0xff, 0x00, 0x01 }, &.{0x01});
    try testing.data(geU16, &.{ 0x00, 0x01, 0x00, 0x01 }, &.{0x01});
    try testing.data(geU16, &.{ 0x00, 0x01, 0xff, 0xff }, &.{0x00});
}

test "eq32" {
    try testing.data(eq32, &.{ 0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x01 }, &.{0x00});
    try testing.data(eq32, &.{ 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01 }, &.{0x01});
    try testing.data(eq32, &.{ 0x00, 0x00, 0x00, 0x01, 0xff, 0xff, 0xff, 0xff }, &.{0x00});
}

test "ne32" {
    try testing.data(ne32, &.{ 0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x01 }, &.{0x01});
    try testing.data(ne32, &.{ 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01 }, &.{0x00});
    try testing.data(ne32, &.{ 0x00, 0x00, 0x00, 0x01, 0xff, 0xff, 0xff, 0xff }, &.{0x01});
}

test "ltS32" {
    try testing.data(ltS32, &.{ 0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x01 }, &.{0x01});
    try testing.data(ltS32, &.{ 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01 }, &.{0x00});
    try testing.data(ltS32, &.{ 0x00, 0x00, 0x00, 0x01, 0xff, 0xff, 0xff, 0xff }, &.{0x00});
}

test "ltU32" {
    try testing.data(ltU32, &.{ 0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x01 }, &.{0x00});
    try testing.data(ltU32, &.{ 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01 }, &.{0x00});
    try testing.data(ltU32, &.{ 0x00, 0x00, 0x00, 0x01, 0xff, 0xff, 0xff, 0xff }, &.{0x01});
}

test "leS32" {
    try testing.data(leS32, &.{ 0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x01 }, &.{0x01});
    try testing.data(leS32, &.{ 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01 }, &.{0x01});
    try testing.data(leS32, &.{ 0x00, 0x00, 0x00, 0x01, 0xff, 0xff, 0xff, 0xff }, &.{0x00});
}

test "leU32" {
    try testing.data(leU32, &.{ 0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x01 }, &.{0x00});
    try testing.data(leU32, &.{ 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01 }, &.{0x01});
    try testing.data(leU32, &.{ 0x00, 0x00, 0x00, 0x01, 0xff, 0xff, 0xff, 0xff }, &.{0x01});
}

test "gtS32" {
    try testing.data(gtS32, &.{ 0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x01 }, &.{0x00});
    try testing.data(gtS32, &.{ 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01 }, &.{0x00});
    try testing.data(gtS32, &.{ 0x00, 0x00, 0x00, 0x01, 0xff, 0xff, 0xff, 0xff }, &.{0x01});
}

test "gtU32" {
    try testing.data(gtU32, &.{ 0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x01 }, &.{0x01});
    try testing.data(gtU32, &.{ 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01 }, &.{0x00});
    try testing.data(gtU32, &.{ 0x00, 0x00, 0x00, 0x01, 0xff, 0xff, 0xff, 0xff }, &.{0x00});
}

test "geS32" {
    try testing.data(geS32, &.{ 0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x01 }, &.{0x00});
    try testing.data(geS32, &.{ 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01 }, &.{0x01});
    try testing.data(geS32, &.{ 0x00, 0x00, 0x00, 0x01, 0xff, 0xff, 0xff, 0xff }, &.{0x01});
}

test "geU32" {
    try testing.data(geU32, &.{ 0xff, 0xff, 0xff, 0xff, 0x00, 0x00, 0x00, 0x01 }, &.{0x01});
    try testing.data(geU32, &.{ 0x00, 0x00, 0x00, 0x01, 0x00, 0x00, 0x00, 0x01 }, &.{0x01});
    try testing.data(geU32, &.{ 0x00, 0x00, 0x00, 0x01, 0xff, 0xff, 0xff, 0xff }, &.{0x00});
}
