const Game = @import("game.zig").Game;

pub const Level = struct {
    pub fn createEntitiesForNewGame(game: *Game) void {
        createPlayer(game);
        createEntitiesForNewLevel(game, 0);
    }

    pub fn createEntitiesForNewLevel(game: *Game, difficulty: usize) void {
        createAsteroids(game, difficulty);
    }

    fn createAsteroids(game: *Game, difficulty: usize) void {
        const n_asteroids = 6 + difficulty * 2;

        for (0..n_asteroids) |_| {
            const position = findAsteroidSpawnPosition(game);
            const velocity = randomVelocity(game);
            const pattern = Game.C.Polygons.Pattern.random(game);

            _ = game.createAsteroid(position, velocity, pattern, .big);
        }
    }

    fn findAsteroidSpawnPosition(game: *Game) Game.Vector {
        const min_radius = 200;
        const screen_size = game.screenSize();

        while (true) {
            const position = Game.Vector.init(
                game.random().float(f32) * screen_size.x - screen_size.x / 2,
                game.random().float(f32) * screen_size.y - screen_size.y / 2,
            );

            const d = position.length();

            if (d < min_radius) {
                continue;
            }

            return position;
        }
    }

    fn randomVelocity(game: *Game) Game.Vector {
        const max_speed = 100;

        return .init(
            game.random().float(f32) * max_speed - max_speed / 2,
            game.random().float(f32) * max_speed - max_speed / 2,
        );
    }

    fn createDebugAsteroids(game: *Game) void {
        const test_pos_step = 200;
        _ = game.createAsteroid(.init(test_pos_step, test_pos_step), .init(0, 0), .one, .big);
        _ = game.createAsteroid(.init(test_pos_step, -test_pos_step), .init(0, 0), .two, .big);
        _ = game.createAsteroid(.init(-test_pos_step, test_pos_step), .init(0, 0), .one, .medium);
        _ = game.createAsteroid(.init(-test_pos_step, -test_pos_step), .init(0, 0), .two, .small);
    }

    fn createPlayer(game: *Game) void {
        const polygons = game.getSingleton(Game.C.Polygons);

        const player = game.createEntity();
        player.add(Game.C.Renderable.initPolygon(polygons.ship, 16, 2));
        player.add(Game.C.Body.init(.init(0, 0)));
        player.add(Game.C.Controllable.init());
        player.add(Game.C.Controllable.init());
        player.add(Game.C.Player.init());
    }
};
