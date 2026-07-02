pub const Laser = struct {
    has_hit: bool = false,

    pub fn init() @This() {
        return .{};
    }
};
