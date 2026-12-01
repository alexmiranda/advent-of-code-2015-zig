const std = @import("std");
const Reader = std.Io.Reader;

pub fn main(init: std.process.Init) !void {
    const io = init.io;
    var stdout_buffer: [1024]u8 = undefined;
    var stdout_writer = std.Io.File.stdout().writer(io, &stdout_buffer);
    var stdout = &stdout_writer.interface;

    const input = "day01/input.txt";
    var input_file = std.Io.Dir.cwd().openFile(io, input, .{ .mode = .read_only }) catch |err| switch (err) {
        error.FileNotFound => @panic("Input file " ++ input ++ " is missing"),
        else => std.debug.panic("{any}", .{err}),
    };
    defer input_file.close(io);

    var buf: [4096]u8 = undefined;
    var reader = input_file.reader(io, &buf);
    const answer_p1 = destinationFloor(&reader.interface);
    try stdout.print("Part 1: {d}\n", .{answer_p1});

    try reader.seekTo(0);
    const answer_p2 = positionBasement(&reader.interface);
    try stdout.print("Part 2: {d}\n", .{answer_p2});
    try stdout.flush();
}

fn destinationFloor(reader: *Reader) i16 {
    var floor: i16 = 0;
    while (reader.takeByte() catch null) |c| {
        switch (c) {
            '(' => floor += 1,
            ')' => floor -= 1,
            else => break,
        }
    }
    return floor;
}

fn positionBasement(reader: *Reader) u16 {
    var floor: i16 = 0;
    var pos: u16 = 1;
    return while (reader.takeByte() catch null) |c| {
        switch (c) {
            '(' => floor += 1,
            ')' => {
                floor -= 1;
                if (floor == -1) break pos;
            },
            else => unreachable,
        }
        pos += 1;
    } else unreachable;
}

test "part 1" {
    try std.testing.expectEqual(0, destinationFloor(@constCast(&Reader.fixed("(())"))));
    try std.testing.expectEqual(0, destinationFloor(@constCast(&Reader.fixed("()()"))));
    try std.testing.expectEqual(3, destinationFloor(@constCast(&Reader.fixed("((("))));
    try std.testing.expectEqual(3, destinationFloor(@constCast(&Reader.fixed("(()(()("))));
    try std.testing.expectEqual(3, destinationFloor(@constCast(&Reader.fixed("))((((("))));
    try std.testing.expectEqual(-1, destinationFloor(@constCast(&Reader.fixed("())"))));
    try std.testing.expectEqual(-1, destinationFloor(@constCast(&Reader.fixed("))("))));
    try std.testing.expectEqual(-3, destinationFloor(@constCast(&Reader.fixed(")))"))));
    try std.testing.expectEqual(-3, destinationFloor(@constCast(&Reader.fixed(")())())"))));
}

test "part 2" {
    try std.testing.expectEqual(1, positionBasement(@constCast(&Reader.fixed(")"))));
    try std.testing.expectEqual(5, positionBasement(@constCast(&Reader.fixed("()())"))));
}
