const Context = @import("context.zig").Context;
const std = @import("std");
const testing = @import("instruction_testing.zig");

/// Load a byte from memory.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 ]`
pub fn load(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const address = try stack.peek(u32);
    var bytes: [1]u8 = undefined;
    // Read in stack order, wrapping at the end of the address space.
    for (&bytes, 0..) |*byte, offset| {
        byte.* = ctx.read_byte(address +% @as(u32, @intCast(offset)));
    }
    try stack.replace(4, &bytes);
}

/// Store a byte in memory.
///
/// Stack: `[ b0 a0 a1 a2 a3 ] ? [ ]`
///
/// Returns `error.MissingWriteHandler` if the context has no writer.
pub fn store(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const address = try stack.peek(u32);
    const value = try stack.peekAt(u8, 4);
    // Resolve the writer before consuming either operand.
    const write = ctx.write_byte orelse return error.MissingWriteHandler;
    var bytes: [1]u8 = undefined;
    std.mem.writeInt(u8, &bytes, value, .big);
    stack.top -= 5;
    // Write the most significant byte first, wrapping at the end of the address space.
    for (bytes, 0..) |byte, offset| {
        write(address +% @as(u32, @intCast(offset)), byte);
    }
}

/// Load a 16-bit value from memory.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 ]`
pub fn load16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const address = try stack.peek(u32);
    var bytes: [2]u8 = undefined;
    // Read in stack order, wrapping at the end of the address space.
    for (&bytes, 0..) |*byte, offset| {
        byte.* = ctx.read_byte(address +% @as(u32, @intCast(offset)));
    }
    try stack.replace(4, &bytes);
}

/// Store a 16-bit value in memory.
///
/// Stack: `[ b0 b1 a0 a1 a2 a3 ] ? [ ]`
///
/// Returns `error.MissingWriteHandler` if the context has no writer.
pub fn store16(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const address = try stack.peek(u32);
    const value = try stack.peekAt(u16, 4);
    // Resolve the writer before consuming either operand.
    const write = ctx.write_byte orelse return error.MissingWriteHandler;
    var bytes: [2]u8 = undefined;
    std.mem.writeInt(u16, &bytes, value, .big);
    stack.top -= 6;
    // Write the most significant byte first, wrapping at the end of the address space.
    for (bytes, 0..) |byte, offset| {
        write(address +% @as(u32, @intCast(offset)), byte);
    }
}

/// Load a 32-bit value from memory.
///
/// Stack: `[ a0 a1 a2 a3 ] ? [ b0 b1 b2 b3 ]`
pub fn load32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const address = try stack.peek(u32);
    var bytes: [4]u8 = undefined;
    // Read in stack order, wrapping at the end of the address space.
    for (&bytes, 0..) |*byte, offset| {
        byte.* = ctx.read_byte(address +% @as(u32, @intCast(offset)));
    }
    try stack.replace(4, &bytes);
}

/// Store a 32-bit value in memory.
///
/// Stack: `[ b0 b1 b2 b3 a0 a1 a2 a3 ] ? [ ]`
///
/// Returns `error.MissingWriteHandler` if the context has no writer.
pub fn store32(ctx: *Context) !void {
    const stack = ctx.data_stack;
    const address = try stack.peek(u32);
    const value = try stack.peekAt(u32, 4);
    // Resolve the writer before consuming either operand.
    const write = ctx.write_byte orelse return error.MissingWriteHandler;
    var bytes: [4]u8 = undefined;
    std.mem.writeInt(u32, &bytes, value, .big);
    stack.top -= 8;
    // Write the most significant byte first, wrapping at the end of the address space.
    for (bytes, 0..) |byte, offset| {
        write(address +% @as(u32, @intCast(offset)), byte);
    }
}

const WriteProbe = struct {
    threadlocal var bytes: [4]u8 = undefined;
    threadlocal var addresses: [4]u32 = undefined;
    threadlocal var count: usize = 0;

    fn write(address: u32, byte: u8) void {
        addresses[count] = address;
        bytes[count] = byte;
        count += 1;
    }
};

test "load" {
    try testing.data(load, &.{ 0xff, 0xff, 0xff, 0xff }, &.{0xff});
}

test "store" {
    var fixture = testing.Fixture{};
    var ctx = fixture.context();
    WriteProbe.count = 0;
    ctx.write_byte = WriteProbe.write;
    try fixture.data.replace(0, &.{ 0x67, 0xff, 0xff, 0xff, 0xff });
    try store(&ctx);
    try testing.expectStack(&fixture.data, &.{});
    try std.testing.expectEqual(@as(usize, 1), WriteProbe.count);
    try std.testing.expectEqualSlices(u8, &.{0x67}, WriteProbe.bytes[0..1]);
    try std.testing.expectEqualSlices(u32, &.{0xffffffff}, WriteProbe.addresses[0..1]);
}

test "load16" {
    try testing.data(load16, &.{ 0xff, 0xff, 0xff, 0xff }, &.{ 0xff, 0x00 });
}

test "store16" {
    var fixture = testing.Fixture{};
    var ctx = fixture.context();
    WriteProbe.count = 0;
    ctx.write_byte = WriteProbe.write;
    try fixture.data.replace(0, &.{ 0x45, 0x67, 0xff, 0xff, 0xff, 0xff });
    try store16(&ctx);
    try testing.expectStack(&fixture.data, &.{});
    try std.testing.expectEqual(@as(usize, 2), WriteProbe.count);
    try std.testing.expectEqualSlices(u8, &.{ 0x45, 0x67 }, WriteProbe.bytes[0..2]);
    try std.testing.expectEqualSlices(u32, &.{ 0xffffffff, 0x00 }, WriteProbe.addresses[0..2]);
}

test "load32" {
    try testing.data(load32, &.{ 0xff, 0xff, 0xff, 0xff }, &.{ 0xff, 0x00, 0x01, 0x02 });
}

test "store32" {
    var fixture = testing.Fixture{};
    var ctx = fixture.context();
    WriteProbe.count = 0;
    ctx.write_byte = WriteProbe.write;
    try fixture.data.replace(0, &.{ 0x81, 0x23, 0x45, 0x67, 0xff, 0xff, 0xff, 0xff });
    try store32(&ctx);
    try testing.expectStack(&fixture.data, &.{});
    try std.testing.expectEqual(@as(usize, 4), WriteProbe.count);
    try std.testing.expectEqualSlices(u8, &.{ 0x81, 0x23, 0x45, 0x67 }, WriteProbe.bytes[0..4]);
    try std.testing.expectEqualSlices(u32, &.{ 0xffffffff, 0x00, 0x01, 0x02 }, WriteProbe.addresses[0..4]);
}
