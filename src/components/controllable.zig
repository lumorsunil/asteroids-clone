const Game = @import("../game.zig").Game;

pub const Controllable = struct {
    speed: f32 = 200,

    pub fn init() @This() {
        return .{};
    }
};
