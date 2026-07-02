const std = @import("std");
const Game = @import("../game.zig").Game;
const rl = @import("raylib");

pub const Asteroid = struct {
    enabled: bool = true,

    pub fn init() @This() {
        return .{};
    }

    pub fn update(_: *Asteroid, game: *Game) void {
        var it = game.entityIterator(.{ Game.C.Asteroid, Game.C.Body, Game.C.Renderable }, .{});
        const player = game.player();

        while (it.next()) |ctx| {
            const hitbox = game.hitbox(ctx);

            if (checkLaserCollisions(game, ctx, hitbox)) continue;
            if (checkPlayerCollision(game, ctx, player, hitbox)) continue;
        }
    }

    fn checkLaserCollisions(game: *Game, ctx: Game.EntityContext, hitbox: rl.Rectangle) bool {
        var laser_it = game.entityIterator(.{ Game.C.Laser, Game.C.Body, Game.C.Renderable }, .{});
        while (laser_it.next()) |laser| {
            const laser_component = laser.get(Game.C.Laser);
            if (laser_component.has_hit) continue;

            const laser_hitbox = game.hitbox(laser);

            if (rl.checkCollisionRecs(hitbox, laser_hitbox)) {
                laser_component.has_hit = true;
                laser.destroy();
                ctx.destroy();

                splitAsteroidGeneric(game, ctx, hitbox, laser);

                return true;
            }
        }

        return false;
    }

    fn checkPlayerCollision(
        game: *Game,
        ctx: Game.EntityContext,
        player: Game.EntityContext,
        hitbox: rl.Rectangle,
    ) bool {
        const player_component = player.getConst(Game.C.Player);
        if (player_component.state != .alive) return false;

        const player_hitbox = game.hitbox(player);

        if (rl.checkCollisionRecs(hitbox, player_hitbox)) {
            game.explodePlayer();
            ctx.destroy();

            splitAsteroidGeneric(game, ctx, hitbox, player);

            return true;
        }

        return false;
    }

    fn splitAsteroidGeneric(
        game: *Game,
        ctx: Game.EntityContext,
        hitbox: rl.Rectangle,
        collidee: Game.EntityContext,
    ) void {
        const player_component = game.player().get(Game.C.Player);
        const asteroid = ctx.getConst(Game.C.Asteroid);
        const collidee_body = collidee.getConst(Game.C.Body);
        const body = ctx.getConst(Game.C.Body);

        rl.playSound(game.sound_hit);
        player_component.score += asteroid.scale.score();
        emitAsteroidHitParticles(game, body.position, body.velocity, asteroid.scale);

        switch (asteroid.scale) {
            .big => splitAsteroid(game, hitbox, body.position, body.velocity, collidee_body.velocity, .medium),
            .medium => splitAsteroid(game, hitbox, body.position, body.velocity, collidee_body.velocity, .small),
            .small => {},
        }
    }

    fn splitAsteroid(
        game: *Game,
        hitbox: rl.Rectangle,
        position: Game.Vector,
        velocity: Game.Vector,
        collidee_velocity: Game.Vector,
        new_scale: Game.C.Asteroid.Scale,
    ) void {
        const collidee_vel_scale = 0.2;
        const spawn_direction = collidee_velocity.normalize().rotate(std.math.pi / 2.0);
        const spawn_offset_s = hitbox.width / 3;
        const left_pos = position.add(spawn_direction.scale(spawn_offset_s));
        const right_pos = position.subtract(spawn_direction.scale(spawn_offset_s));
        const left_vel = velocity.add(collidee_velocity.scale(collidee_vel_scale).rotate(std.math.pi / 4.0));
        const right_vel = velocity.add(collidee_velocity.scale(collidee_vel_scale).rotate(std.math.pi * 2.0 - std.math.pi / 4.0));
        _ = game.createAsteroid(left_pos, left_vel, .random(game), new_scale);
        _ = game.createAsteroid(right_pos, right_vel, .random(game), new_scale);
    }

    fn emitAsteroidHitParticles(
        game: *Game,
        position: Game.Vector,
        velocity: Game.Vector,
        scale: Game.C.Asteroid.Scale,
    ) void {
        for (0..scale.hitParticles()) |_| {
            const random_angle = game.random().float(f32) * std.math.pi * 2;
            const random_speed = game.random().float(f32) * 100 + 100;
            const particle_velocity = Game.Vector.init(1, 0).rotate(random_angle).scale(random_speed).add(velocity);
            const particle_remove_at = game.elapsedTime() + game.random().float(f64) * 0.4 + 0.4;
            const particles = game.getSingleton(Game.S.Particle);
            particles.emitParticle(.init(position, particle_velocity, particle_remove_at));
        }
    }
};
