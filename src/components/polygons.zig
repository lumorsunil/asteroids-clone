const std = @import("std");
const Game = @import("../game.zig").Game;

pub const Polygons = struct {
    asteroid_pattern_one: []Game.Vector = &.{},
    asteroid_pattern_two: []Game.Vector = &.{},
    asteroid_pattern_three: []Game.Vector = &.{},
    asteroid_pattern_four: []Game.Vector = &.{},
    laser: []Game.Vector = &.{},
    ship: []Game.Vector = &.{},

    pub const Pattern = enum(u8) {
        one,
        two,
        three,
        four,

        pub fn random(game: *Game) Pattern {
            // return @enumFromInt(game.random().uintLessThan(u8, std.meta.tags(Pattern).len));
            return @enumFromInt(game.random().uintLessThan(u8, 2));
        }
    };

    pub fn init(allocator: std.mem.Allocator) !@This() {
        const pattern_one = try allocator.alloc(Game.Vector, 11);
        pattern_one[0] = .init(0, 2);
        pattern_one[1] = .init(2, 4);
        pattern_one[2] = .init(4, 2);
        pattern_one[3] = .init(3, 0);
        pattern_one[4] = .init(4, -2);
        pattern_one[5] = .init(1, -4);
        pattern_one[6] = .init(-2, -4);
        pattern_one[7] = .init(-4, -2);
        pattern_one[8] = .init(-3, 1);
        pattern_one[9] = .init(-4, 3);
        pattern_one[10] = .init(-2, 5);

        const pattern_two = try allocator.alloc(Game.Vector, 12);
        pattern_two[0] = .init(2, 1);
        pattern_two[1] = .init(4, 2);
        pattern_two[2] = .init(2, 4);
        pattern_two[3] = .init(0, 3);
        pattern_two[4] = .init(-2, 4);
        pattern_two[5] = .init(-4, 2);
        pattern_two[6] = .init(-3, 0);
        pattern_two[7] = .init(-4, -2);
        pattern_two[8] = .init(-2, -4);
        pattern_two[9] = .init(2, -4);
        pattern_two[10] = .init(4, -1);

        const pattern_three = try allocator.alloc(Game.Vector, 12);
        pattern_three[0] = .init(-2, 0);
        pattern_three[1] = .init(-4, -1);
        pattern_three[2] = .init(-2, -4);
        pattern_three[3] = .init(0, -1);
        pattern_three[4] = .init(0, -4);
        pattern_three[5] = .init(2, -2);
        pattern_three[6] = .init(4, 0);
        pattern_three[7] = .init(3, 3);
        pattern_three[1] = .init(0, 4);
        pattern_three[9] = .init(-2, 2);
        pattern_three[10] = .init(-4, 4);
        pattern_three[11] = .init(-4, 2);

        const pattern_four = try allocator.alloc(Game.Vector, 12);
        pattern_four[0] = .init(1, 0);
        pattern_four[1] = .init(4, 1);
        pattern_four[2] = .init(4, 2);
        pattern_four[3] = .init(1, 4);
        pattern_four[4] = .init(-2, 4);
        pattern_four[5] = .init(-1, 2);
        pattern_four[6] = .init(-4, 2);
        pattern_four[7] = .init(-4, -1);
        pattern_four[1] = .init(-2, -4);
        pattern_four[9] = .init(1, -3);
        pattern_four[10] = .init(2, -4);
        pattern_four[11] = .init(4, -1);

        const laser = allocator.alloc(Game.Vector, 2) catch unreachable;
        laser[0] = .init(0, 0);
        laser[1] = .init(1, 0);

        const ship = allocator.alloc(Game.Vector, 4) catch unreachable;
        ship[0] = .init(1, 0);
        ship[1] = .init(-1, 0.5);
        ship[2] = .init(-0.5, 0);
        ship[3] = .init(-1, -0.5);

        return .{
            .asteroid_pattern_one = pattern_one,
            .asteroid_pattern_two = pattern_two,
            .asteroid_pattern_three = pattern_three,
            .asteroid_pattern_four = pattern_four,
            .laser = laser,
            .ship = ship,
        };
    }

    pub fn deinit(self: *Polygons, allocator: std.mem.Allocator) void {
        allocator.free(self.asteroid_pattern_one);
        allocator.free(self.asteroid_pattern_two);
        allocator.free(self.asteroid_pattern_three);
        allocator.free(self.asteroid_pattern_four);
        self.* = .{};
    }

    pub fn getPolygon(self: Polygons, pattern: Pattern) []Game.Vector {
        return switch (pattern) {
            .one => self.asteroid_pattern_one,
            .two => self.asteroid_pattern_two,
            .three => self.asteroid_pattern_three,
            .four => self.asteroid_pattern_four,
        };
    }
};
