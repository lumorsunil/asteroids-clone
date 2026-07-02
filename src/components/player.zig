pub const Player = struct {
    score: usize = 0,
    level: usize = 1,
    lives: usize = 3,
    state: State = .alive,
    respawn_at: f64 = 0,

    pub const respawn_duration = 3;

    pub const State = enum {
        alive,
        exploding,
    };

    pub fn init() @This() {
        return .{};
    }
};
