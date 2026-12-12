const std = @import("std");

const opcode = @import("opcode.zig");
const stack = @import("stack.zig");

const Address = u32;

pub const CPU = struct {
    pc: Address = 0x00000000,

    data_stack: stack.Stack = stack.Stack{},
    return_stack: stack.Stack = stack.Stack{},

    read_handler: *const fn (Address) u8,

    fn memPeek8(cpu: *const CPU, address: Address) u8 {
        return cpu.read_handler(address);
    }

    fn memPeek16(cpu: *const CPU, address: Address) u16 {
        const a = @as(u16, cpu.memPeek8(address));
        const b = @as(u16, cpu.memPeek8(address + 1));
        return (a << 8) | b;
    }

    fn memPeek32(cpu: *const CPU, address: Address) u32 {
        const a = @as(u32, cpu.memPeek8(address));
        const b = @as(u32, cpu.memPeek8(address + 1));
        const c = @as(u32, cpu.memPeek8(address + 2));
        const d = @as(u32, cpu.memPeek8(address + 3));
        return (a << 24) | (b << 16) | (c << 8) | d;
    }

    /// lit8     a0 a1
    fn instructionLit8(cpu: *CPU) !void {
        try cpu.data_stack.push(u8, cpu.memPeek8(cpu.pc));
        cpu.pc += 1;
    }

    /// lit16    a0 a1
    fn instructionLit16(cpu: *CPU) !void {
        try cpu.data_stack.push(u8, cpu.memPeek8(cpu.pc));
        try cpu.data_stack.push(u8, cpu.memPeek8(cpu.pc + 1));
        cpu.pc += 2;
    }

    /// lit32    a0 a1 a2 a3
    fn instructionLit32(cpu: *CPU) !void {
        try cpu.data_stack.push(u8, cpu.memPeek8(cpu.pc));
        try cpu.data_stack.push(u8, cpu.memPeek8(cpu.pc + 1));
        try cpu.data_stack.push(u8, cpu.memPeek8(cpu.pc + 2));
        try cpu.data_stack.push(u8, cpu.memPeek8(cpu.pc + 3));
        cpu.pc += 4;
    }

    pub fn tick(cpu: *CPU) !void {
        // fetch instruction and decode it according to Joy documentation
        const instruction: opcode.Opcode = @fromBackingInt(@intCast(cpu.memPeek8(cpu.pc)));
        cpu.pc += 1;

        switch (instruction) {
            .lit8 => try cpu.instructionLit8(),
            .lit16 => try cpu.instructionLit16(),
            .lit32 => try cpu.instructionLit32(),
            else => return error.InvalidInstruction,
        }
    }
};

test "basic memory reads" {
    const handlers = struct {
        fn read(address: Address) u8 {
            return if (address % 2 == 0) 0xaa else 0xbb;
        }
    };

    const cpu = CPU{
        .read_handler = handlers.read,
    };

    // endianess test
    try std.testing.expect(cpu.memPeek8(0x000000) == 0xaa);
    try std.testing.expect(cpu.memPeek16(0x000000) == 0xaabb);
    try std.testing.expect(cpu.memPeek32(0x000000) == 0xaabbaabb);

    try std.testing.expectEqual(@as(u8, 0xbb), cpu.memPeek8(1));
    try std.testing.expectEqual(@as(u16, 0xbbaa), cpu.memPeek16(1));
    try std.testing.expectEqual(@as(u32, 0xbbaabbaa), cpu.memPeek32(1));
}

test "literal instructions" {
    const handlers = struct {
        const memory = [_]u8{
            @backingInt(Opcode.lit8),  0xaa,
            @backingInt(Opcode.lit16), 0xbb,
            0xcc,                      @backingInt(Opcode.lit32),
            0x11,                      0x22,
            0x33,                      0x44,
        };

        fn read(address: Address) u8 {
            return memory[address];
        }
    };

    var cpu = CPU{
        .read_handler = handlers.read,
    };

    // lit8
    try cpu.tick();
    try std.testing.expectEqual(@as(Address, 2), cpu.pc);
    try std.testing.expectEqual(@as(usize, 1), cpu.data_stack.top);
    try std.testing.expectEqualSlices(
        u8,
        &.{0xaa},
        cpu.data_stack.contents[0..cpu.data_stack.top],
    );

    // lit16
    try cpu.tick();
    try std.testing.expectEqual(@as(Address, 5), cpu.pc);
    try std.testing.expectEqual(@as(usize, 3), cpu.data_stack.top);
    try std.testing.expectEqualSlices(
        u8,
        &.{ 0xaa, 0xbb, 0xcc },
        cpu.data_stack.contents[0..cpu.data_stack.top],
    );

    // lit32
    try cpu.tick();
    try std.testing.expectEqual(@as(Address, 10), cpu.pc);
    try std.testing.expectEqual(@as(usize, 7), cpu.data_stack.top);
    try std.testing.expectEqualSlices(
        u8,
        &.{ 0xaa, 0xbb, 0xcc, 0x11, 0x22, 0x33, 0x44 },
        cpu.data_stack.contents[0..cpu.data_stack.top],
    );
}
