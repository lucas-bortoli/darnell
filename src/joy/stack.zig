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
        const size = @sizeOf(T);

        if (self.top < size) {
            return error.Underflow;
        }

        return std.mem.readInt(T, self.contents[self.top - size ..][0..size], .big);
    }
};
