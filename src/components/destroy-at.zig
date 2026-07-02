pub const DestroyAt = struct {
    at: f64,

    pub fn init(at: f64) @This() {
        return .{ .at = at };
    }
};
