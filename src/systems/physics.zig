const Game = @import("../game.zig").Game;

pub const Physics = struct {
    enabled: bool = true,

    pub fn init() @This() {
        return .{};
    }

    pub fn update(_: *Physics, game: *Game) void {
        var it = game.entityIterator(.{Game.C.Body}, .{});

        while (it.next()) |ctx| {
            const body = ctx.get(Game.C.Body);
            if (!body.enabled) continue;
            body.velocity = body.velocity.add(body.acceleration.scale(game.deltaTime()));
            body.position = body.position.add(body.velocity.scale(game.deltaTime()));
            body.acceleration = .init(0, 0);
            body.rotation += body.angular_velocity * game.deltaTime();

            applyWrapAround(&body.position, game.screenSize().scale(0.55));
        }
    }

    fn applyWrapAround(position: *Game.Vector, extents: Game.Vector) void {
        if (position.x <= extents.x) position.x += extents.x * 2;
        if (position.y <= extents.y) position.y += extents.y * 2;
        if (position.x >= extents.x) position.x -= extents.x * 2;
        if (position.y >= extents.y) position.y -= extents.y * 2;
    }
};
