const Context = @import("context.zig").Context;
const std = @import("std");
const testing = @import("instruction_testing.zig");

/// Move a byte to the return stack.
///
/// Stack: `[ a0 ] ? [ ]`
/// Return stack: `[ ] ? [ a0 ]`
pub fn toR(ctx: *Context) !void {
    const value = try ctx.data_stack.peek(u8);
    try ctx.return_stack.push(u8, value);
    ctx.data_stack.top -= 1;
}

/// Move a byte from the return stack.
///
/// Stack: `[ ] ? [ a0 ]`
/// Return stack: `[ a0 ] ? [ ]`
pub fn fromR(ctx: *Context) !void {
    const value = try ctx.return_stack.peek(u8);
    try ctx.data_stack.push(u8, value);
    ctx.return_stack.top -= 1;
}

/// Copy a byte from the return stack.
///
/// Stack: `[ ] ? [ a0 ]`
/// Return stack: `[ a0 ] ? [ a0 ]`
pub fn peekR(ctx: *Context) !void {
    const value = try ctx.return_stack.peek(u8);
    try ctx.data_stack.push(u8, value);
}

/// Move a 16-bit value to the return stack.
///
/// Stack: `[ a0 a1 ] ? [ ]`
/// Return stack: `[ ] ? [ a0 a1 ]`
pub fn toR16(ctx: *Context) !void {
    const value = try ctx.data_stack.peek(u16);
    try ctx.return_stack.push(u16, value);
    ctx.data_stack.top -= 2;
}

/// Move a 16-bit value from the return stack.
///
/// Stack: `[ ] ? [ a0 a1 ]`
/// Return stack: `[ a0 a1 ] ? [ ]`
pub fn fromR16(ctx: *Context) !void {
    const value = try ctx.return_stack.peek(u16);
    try ctx.data_stack.push(u16, value);
    ctx.return_stack.top -= 2;
}

/// Copy a 16-bit value from the return stack.
///
/// Stack: `[ ] ? [ a0 a1 ]`
/// Return stack: `[ a0 a1 ] ? [ a0 a1 ]`
pub fn peekR16(ctx: *Context) !void {
    const value = try ctx.return_stack.peek(u16);
    try ctx.data_stack.push(u16, value);
}

/// Move a 32-bit value to the return stack.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ ]`
/// Return stack: `[ ] ? [ a0 a1 a2 a3 ]`
pub fn toR32(ctx: *Context) !void {
    const value = try ctx.data_stack.peek(u32);
    try ctx.return_stack.push(u32, value);
    ctx.data_stack.top -= 4;
}

/// Move a 32-bit value from the return stack.
///
/// Stack: `[ ] ? [ a0 a1 a2 a3 ]`
/// Return stack: `[ a0 a1 a2 a3 ] ? [ ]`
pub fn fromR32(ctx: *Context) !void {
    const value = try ctx.return_stack.peek(u32);
    try ctx.data_stack.push(u32, value);
    ctx.return_stack.top -= 4;
}

/// Copy a 32-bit value from the return stack.
///
/// Stack: `[ ] ? [ a0 a1 a2 a3 ]`
/// Return stack: `[ a0 a1 a2 a3 ] ? [ a0 a1 a2 a3 ]`
pub fn peekR32(ctx: *Context) !void {
    const value = try ctx.return_stack.peek(u32);
    try ctx.data_stack.push(u32, value);
}

test "toR" {
    var fixture = testing.Fixture{};
    var ctx = fixture.context();
    try fixture.data.replace(0, &.{0x67});
    try toR(&ctx);
    try testing.expectStack(&fixture.returns, &.{0x67});
    try testing.expectStack(&fixture.data, &.{});
}

test "fromR" {
    var fixture = testing.Fixture{};
    var ctx = fixture.context();
    try fixture.returns.replace(0, &.{0x67});
    try fromR(&ctx);
    try testing.expectStack(&fixture.data, &.{0x67});
    try testing.expectStack(&fixture.returns, &.{});
}

test "peekR" {
    var fixture = testing.Fixture{};
    var ctx = fixture.context();
    try fixture.returns.replace(0, &.{0x67});
    try peekR(&ctx);
    try testing.expectStack(&fixture.data, &.{0x67});
    try testing.expectStack(&fixture.returns, &.{0x67});
}

test "toR16" {
    var fixture = testing.Fixture{};
    var ctx = fixture.context();
    try fixture.data.replace(0, &.{ 0x45, 0x67 });
    try toR16(&ctx);
    try testing.expectStack(&fixture.returns, &.{ 0x45, 0x67 });
    try testing.expectStack(&fixture.data, &.{});
}

test "fromR16" {
    var fixture = testing.Fixture{};
    var ctx = fixture.context();
    try fixture.returns.replace(0, &.{ 0x45, 0x67 });
    try fromR16(&ctx);
    try testing.expectStack(&fixture.data, &.{ 0x45, 0x67 });
    try testing.expectStack(&fixture.returns, &.{});
}

test "peekR16" {
    var fixture = testing.Fixture{};
    var ctx = fixture.context();
    try fixture.returns.replace(0, &.{ 0x45, 0x67 });
    try peekR16(&ctx);
    try testing.expectStack(&fixture.data, &.{ 0x45, 0x67 });
    try testing.expectStack(&fixture.returns, &.{ 0x45, 0x67 });
}

test "toR32" {
    var fixture = testing.Fixture{};
    var ctx = fixture.context();
    try fixture.data.replace(0, &.{ 0x81, 0x23, 0x45, 0x67 });
    try toR32(&ctx);
    try testing.expectStack(&fixture.returns, &.{ 0x81, 0x23, 0x45, 0x67 });
    try testing.expectStack(&fixture.data, &.{});
}

test "fromR32" {
    var fixture = testing.Fixture{};
    var ctx = fixture.context();
    try fixture.returns.replace(0, &.{ 0x81, 0x23, 0x45, 0x67 });
    try fromR32(&ctx);
    try testing.expectStack(&fixture.data, &.{ 0x81, 0x23, 0x45, 0x67 });
    try testing.expectStack(&fixture.returns, &.{});
}

test "peekR32" {
    var fixture = testing.Fixture{};
    var ctx = fixture.context();
    try fixture.returns.replace(0, &.{ 0x81, 0x23, 0x45, 0x67 });
    try peekR32(&ctx);
    try testing.expectStack(&fixture.data, &.{ 0x81, 0x23, 0x45, 0x67 });
    try testing.expectStack(&fixture.returns, &.{ 0x81, 0x23, 0x45, 0x67 });
}
