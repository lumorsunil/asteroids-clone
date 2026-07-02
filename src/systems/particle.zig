const Game = @import("../game.zig").Game;

const max_particles = 1000;

pub const Particle = struct {
    particles: [max_particles]ParticleData = undefined,
    index: usize = 0,

    pub const ParticleData = struct {
        position: Game.Vector,
        velocity: Game.Vector,
        remove_at: f64,

        pub fn init(position: Game.Vector, velocity: Game.Vector, remove_at: f64) @This() {
            return .{
                .position = position,
                .velocity = velocity,
                .remove_at = remove_at,
            };
        }
    };

    pub fn init() @This() {
        return .{};
    }

    pub fn update(self: *Particle, game: *Game) void {
        for (&self.particles) |*p| {
            if (p.remove_at <= game.elapsedTime()) continue;
            p.position = p.position.add(p.velocity.scale(game.deltaTime()));
        }
    }

    pub fn initParticles(self: *Particle) void {
        for (&self.particles) |*p| p.remove_at = 0;
    }

    pub fn emitParticle(self: *Particle, particle: ParticleData) void {
        self.particles[self.index] = particle;
        self.index += 1;
        self.index %= max_particles;
    }
};
