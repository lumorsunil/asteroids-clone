pub const Asteroid = struct {
    scale: Scale,

    pub const Scale = enum {
        big,
        medium,
        small,

        pub fn renderScale(self: Scale) f32 {
            return switch (self) {
                .big => 16,
                .medium => 8,
                .small => 4,
            };
        }

        pub fn score(self: Scale) usize {
            return switch (self) {
                .big => 100,
                .medium => 50,
                .small => 25,
            };
        }

        pub fn hitParticles(self: Scale) usize {
            return switch (self) {
                .big => 50,
                .medium => 25,
                .small => 10,
            };
        }
    };

    pub fn init(scale: Scale) @This() {
        return .{ .scale = scale };
    }
};
