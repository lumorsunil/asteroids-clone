const Game = @import("../game.zig").Game;

pub const Body = struct {
    enabled: bool = true,
    position: Game.Vector,
    velocity: Game.Vector = .init(0, 0),
    angular_velocity: f32 = 0,
    acceleration: Game.Vector = .init(0, 0),
    rotation: f32 = 0,
    direction: Direction = .right,

    pub const Direction = enum {
        left,
        right,

        pub fn sign(self: Direction) f32 {
            return switch (self) {
                .left => -1,
                .right => 1,
            };
        }
    };

    pub fn init(position: Game.Vector) @This() {
        return .{
            .position = position,
        };
    }
};
