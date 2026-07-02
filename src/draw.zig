const std = @import("std");
const Game = @import("game.zig").Game;
const rl = @import("raylib");

const enable_debug_draw = false;

pub fn draw(self: *Game) void {
    rl.clearBackground(.black);
    self.camera().begin();
    drawRenderables(self);
    drawPlayerExplosion(self);
    drawParticles(self);
    debugDraw(self);
    self.camera().end();
    // rl.drawFPS(8, 8);

    var ui_camera = self.camera().*;
    ui_camera.offset = .zero();
    ui_camera.target = .zero();
    ui_camera.begin();
    drawHUD(self);
    debugDrawUI(self);
    drawGameOver(self);
    ui_camera.end();
}

fn debugDraw(self: *Game) void {
    if (!enable_debug_draw) return;

    var it = self.entityIterator(.{ Game.C.Body, Game.C.Renderable }, .{});

    while (it.next()) |ctx| {
        const hitbox = self.hitbox(ctx);
        rl.drawRectangleLinesEx(hitbox, 1.5, .red);
    }
}

fn debugDrawUI(self: *Game) void {
    if (!enable_debug_draw) return;

    var it = self.entityIterator(.{ Game.C.Body, Game.C.Controllable }, .{});

    while (it.next()) |ctx| {
        const body = ctx.getConst(Game.C.Body);

        drawText("{}", .{body.position.x}, .init(8, 8 * 4 + 10 * 4), .green);
        drawText("{}", .{body.position.y}, .init(8, 8 * 4 + 20 * 4), .green);
    }
}

const font_size: f32 = 8 * 4;

fn drawText(comptime fmt: []const u8, args: anytype, position: Game.Vector, color: Game.Color) void {
    var buffer: [256]u8 = undefined;
    const text = std.fmt.bufPrintZ(&buffer, fmt, args) catch unreachable;
    rl.drawText(text, @intFromFloat(position.x), @intFromFloat(position.y), font_size, color);
}

fn drawTextCentered(comptime fmt: []const u8, args: anytype, position: Game.Vector, color: Game.Color) void {
    var buffer: [256]u8 = undefined;
    const text = std.fmt.bufPrintZ(&buffer, fmt, args) catch unreachable;
    const width: f32 = @floatFromInt(rl.measureText(text, font_size));
    const x: i32 = @intFromFloat(position.x - width / 2.0);
    const y: i32 = @intFromFloat(position.y - font_size / 2.0);
    rl.drawText(text, x, y, font_size, color);
}

fn drawRenderables(self: *Game) void {
    var it = self.entityIterator(.{ Game.C.Renderable, Game.C.Body }, .{Game.C.Invisible});

    while (it.next()) |ctx| {
        const body = ctx.get(Game.C.Body);
        const renderable = ctx.get(Game.C.Renderable);

        renderable.draw(body.position, body.rotation);
    }
}

fn drawHUD(self: *Game) void {
    const player = self.player();
    const player_component = player.getConst(Game.C.Player);

    const polygons = self.getSingleton(Game.C.Polygons);
    const renderable = Game.C.Renderable.initPolygon(polygons.ship, 8, 1);

    drawText("SCORE: {}", .{player_component.score}, .init(8, 8), .white);

    var cursor = Game.Vector.init(256, 24);
    for (0..player_component.lives) |_| {
        renderable.draw(cursor, 3 * std.math.pi / 2.0);
        cursor.x += 16;
    }

    cursor.x += 16 * 3 + 32;
    drawText("LEVEL: {}", .{player_component.level}, cursor, .white);
}

fn drawGameOver(self: *Game) void {
    if (self.state != .game_over) return;

    const screen_size = self.screenSize();

    var cursor = screen_size.scale(0.5);
    drawTextCentered("GAME OVER", .{}, cursor, .white);

    if (self.show_restart_game_at <= self.elapsedTime()) {
        cursor.y += 48;
        drawTextCentered("press button to restart", .{}, cursor, .white);
    }
}

const n_explosion_particles = 50;

const rnd_table: [n_explosion_particles]f32 = .{
    0.473675, 0.260769, 0.508466, 0.030523, 0.897174,
    0.631878, 0.265183, 0.204334, 0.319386, 0.26381,
    0.17442,  0.93604,  0.282175, 0.155646, 0.785833,
    0.756198, 0.84324,  0.567055, 0.404453, 0.024319,
    0.920499, 0.432382, 0.245691, 0.609188, 0.702823,
    0.912013, 0.575516, 0.351101, 0.167965, 0.406979,
    0.913221, 0.828518, 0.736764, 0.581209, 0.246043,
    0.587196, 0.294038, 0.057485, 0.448581, 0.201565,
    0.117395, 0.533987, 0.666067, 0.242361, 0.890757,
    0.628036, 0.312643, 0.935031, 0.435004, 0.856695,
};

fn drawPlayerExplosion(self: *Game) void {
    const player = self.player();
    const player_component = player.getConst(Game.C.Player);

    if (player_component.state != .exploding) return;

    const player_body = player.getConst(Game.C.Body);
    const t: f32 = @floatCast(Game.C.Player.respawn_duration - (player_component.respawn_at - self.elapsedTime()));
    const start_pos = player_body.position;

    for (0..50) |i| {
        const speed: f32 = @floatFromInt(i + 1);
        const offset = Game.Vector.init(t * speed, 0).rotate(std.math.pi * 2 * rnd_table[i]);
        const pos = start_pos.add(offset);
        rl.drawPixelV(pos, .white);
    }
}

fn drawParticles(self: *Game) void {
    const particle_system = self.getSingleton(Game.S.Particle);

    for (particle_system.particles) |p| {
        if (p.remove_at <= self.elapsedTime()) continue;
        rl.drawPixelV(p.position, .white);
    }
}
