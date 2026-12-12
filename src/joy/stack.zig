const std = @import("std");

pub const Stack = struct {
    const Self = @This();

    contents: [65536]u8 = @splat(0), // 64k capacity
    top: u32 = 0,

    pub fn push(self: *Self, comptime T: type, item: T) !void {
        const size = @sizeOf(T);

        // check remaining space
        if (self.contents.len - self.top < size) {
            return error.Overflow;
        }

        std.mem.writeInt(T, self.contents[self.top..][0..size], item, .big);
        self.top += size;
    }

    pub fn pop(self: *Self, comptime T: type) !T {
        const size = @sizeOf(T);

        // check if stack has enough items
        if (self.top < size) {
            return error.Underflow;
        }

        self.top -= size;

        return std.mem.readInt(T, self.contents[self.top..][0..size], .big);
    }

    pub fn peek(self: *const Self, comptime T: type) !T {
        return self.peekAt(T, 0);
    }

    pub fn peekAt(self: *const Self, comptime T: type, depth: usize) !T {
        const size = @sizeOf(T);
        if (depth > self.top or self.top - depth < size) return error.Underflow;
        return std.mem.readInt(T, self.contents[self.top - depth - size ..][0..size], .big);
    }

    pub fn checkEffect(self: *const Self, consumed: u32, produced: usize) !void {
        if (consumed > self.top) return error.Underflow;
        if (produced > self.contents.len - (self.top - consumed)) return error.Overflow;
    }

    pub fn replace(self: *Self, consumed: u32, bytes: []const u8) !void {
        try self.checkEffect(consumed, bytes.len);
        const start = self.top - consumed;
        @memcpy(self.contents[start..][0..bytes.len], bytes);
        self.top = start + @as(u32, @intCast(bytes.len));
    }

    pub fn replaceInt(self: *Self, consumed: u32, comptime T: type, value: T) !void {
        var bytes: [@sizeOf(T)]u8 = undefined;
        std.mem.writeInt(T, &bytes, value, .big);
        try self.replace(consumed, &bytes);
    }
};
