const std = @import("std");
const Game = @import("../game.zig").Game;
const rl = @import("raylib");

pub const Controllable = struct {
    enabled: bool = true,

    pub fn init() @This() {
        return .{};
    }

    pub fn update(self: *Controllable, game: *Game) void {
        switch (game.state) {
            .playing => {},
            .game_over => return self.handleGameOver(game),
        }

        var it = game.entityIterator(.{ Game.C.Controllable, Game.C.Body, Game.C.Renderable }, .{});
        const input = game.input();

        while (it.next()) |ctx| {
            const body = ctx.get(Game.C.Body);
            const controllable = ctx.get(Game.C.Controllable);

            if (input.left_y_axis != 0 or input.left_x_axis != 0) {
                body.rotation = std.math.atan2(input.left_y_axis, input.left_x_axis);
            }

            if (input.isDown(.thrust)) {
                const force = Game.Vector.init(1, 0).rotate(body.rotation).scale(controllable.speed);
                body.acceleration = force;
                emitThrustParticle(game, body);
                if (!rl.isSoundPlaying(game.sound_thrust)) {
                    rl.playSound(game.sound_thrust);
                }
            }

            if (input.isPressed(.shoot)) {
                shootLaser(game, body.position, body.velocity, body.rotation);
                rl.playSound(game.sound_laser);
            }
        }
    }

    pub fn handleGameOver(_: *Controllable, game: *Game) void {
        if (game.input().isPressed(.shoot)) {
            game.restart();
        }
    }

    const bullet_lifetime = 1;

    fn shootLaser(game: *Game, position: Game.Vector, velocity: Game.Vector, rotation: f32) void {
        const ctx = game.createEntity();
        const direction_v = Game.Vector.init(1, 0).rotate(rotation);
        const offset = direction_v.scale(16);
        const spawn_pos = position.add(offset);
        ctx.add(Game.C.Body.init(spawn_pos));
        const body = ctx.get(Game.C.Body);
        body.rotation = rotation;
        body.velocity = direction_v.scale(500).add(velocity);
        const polygons = game.getSingleton(Game.C.Polygons);
        ctx.add(Game.C.Renderable.initPolygon(polygons.laser, 16, 2));
        ctx.add(Game.C.DestroyAt.init(game.elapsedTime() + bullet_lifetime));
        ctx.add(Game.C.Laser.init());
    }

    fn emitThrustParticle(game: *Game, body: *Game.C.Body) void {
        const thruster_offset = Game.Vector.init(-0.5, 0).scale(16);
        const thruster_pos = body.position.add(thruster_offset.rotate(body.rotation));
        const random_angle_variance = game.random().float(f32) * std.math.pi / 4.0 - std.math.pi / 8.0;
        const random_angle = std.math.pi + body.rotation + random_angle_variance;
        const random_speed = game.random().float(f32) * 50 + 50;
        const particle_velocity = Game.Vector.init(1, 0).rotate(random_angle).scale(random_speed).add(body.velocity);
        const particle_remove_at = game.elapsedTime() + game.random().float(f64) * 0.2 + 0.2;
        const particles = game.getSingleton(Game.S.Particle);
        particles.emitParticle(.init(thruster_pos, particle_velocity, particle_remove_at));
    }
};
