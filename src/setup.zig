const Game = @import("game.zig").Game;
const rl = @import("raylib");

pub fn setup(self: *Game) void {
    const screen_size = self.screenSize();
    rl.initWindow(@intFromFloat(screen_size.x), @intFromFloat(screen_size.y), "Game Template");
    rl.setWindowPosition(24, 48);
    rl.setTargetFPS(self.fps());
    rl.initAudioDevice();

    self.sound_explosion = rl.loadSound("asteroids_explosion.wav") catch unreachable;
    self.sound_hit = rl.loadSound("asteroids_hit.wav") catch unreachable;
    self.sound_laser = rl.loadSound("asteroids_laser.wav") catch unreachable;
    self.sound_thrust = rl.loadSound("asteroids_thrust.wav") catch unreachable;
    const volume = 0.05;
    rl.setSoundVolume(self.sound_explosion, volume);
    rl.setSoundVolume(self.sound_hit, volume);
    rl.setSoundVolume(self.sound_laser, volume);
    rl.setSoundVolume(self.sound_thrust, 0.01);

    self.addSingleton(Game.Camera{
        .offset = screen_size.scale(0.5),
        .target = .zero(),
        .rotation = 0,
        .zoom = self.zoom(),
    });
    self.addSingleton(Game.S.Input.init());
    self.addSingleton(Game.S.Physics.init());
    self.addSingleton(Game.S.Player.init());
    self.addSingleton(Game.S.Controllable.init());
    self.addSingleton(Game.S.Asteroid.init());
    self.addSingleton(Game.S.DestroyEntities.init());
    // const spritesheet = rl.loadTexture("spritesheet.png") catch unreachable;
    // self.addSingleton(spritesheet);
    self.addSingleton(Game.S.Camera.init());
    self.addSingleton(Game.C.Polygons.init(self.allocator) catch unreachable);
    self.addSingleton(Game.S.Particle.init());

    self.restart();
}
