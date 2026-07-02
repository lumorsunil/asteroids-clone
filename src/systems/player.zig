const Game = @import("../game.zig").Game;

pub const Player = struct {
    enabled: bool = true,

    pub fn init() @This() {
        return .{};
    }

    pub fn update(_: *Player, game: *Game) void {
        if (game.state != .playing) return;

        const player = game.player();
        const player_component = player.get(Game.C.Player);

        switch (player_component.state) {
            .alive => {
                var it = game.entityIterator(.{Game.C.Asteroid}, .{});
                if (it.count() == 0) {
                    game.nextLevel();
                }
            },
            .exploding => {
                if (player_component.respawn_at <= game.elapsedTime()) {
                    if (player_component.lives == 0) {
                        game.gameOver();
                    } else {
                        game.respawnPlayer();
                    }
                }
            },
        }
    }
};
