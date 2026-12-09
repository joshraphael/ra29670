// Edge
// #ID = 29670

GAME_POINTER_ADDRESS = 0x00875208

function GamePointer() => dword(GAME_POINTER_ADDRESS) & 0x1FFFFFF

function IntermediaryPointer() => dword(GamePointer() + 0x54) & 0x1FFFFFF

function PlayerPointer() => dword(IntermediaryPointer() + 0x00) & 0x1FFFFFF

function PlayerX() => dword(PlayerPointer() + 0x10)
function PlayerY() => dword(PlayerPointer() + 0x14)
function PlayerZ() => dword(PlayerPointer() + 0x18)

function CurrentLevelFinalTime() => dword(GamePointer() + 0xac)
function CurrentLevelRank() => dword(GamePointer() + 0xb0)
function LevelTimer() => dword(GamePointer() + 0xa8)
function Deaths() => dword(GamePointer() + 0xa0)

function CurrentLevel() => dword(0x008e6248)

function CompleteLevel(level) {
    return (
        CurrentLevel() == level &&
        prev(CurrentLevelFinalTime()) == 0x00000000 &&
        CurrentLevelFinalTime() > 0x00000000
    )
}

ach_id = 615434
leaderboard_id = 164727

for index in range(1, 46) {
    achievement(
        title=format("Complete Level {0}", index),
        description=format("Complete level {0}", index),
        points=1,
        trigger=(
            CompleteLevel(index)
        ),
        id=ach_id,
        badge="0",
        type="progression"
    )
    ach_id = ach_id + 1
    achievement(
        title=format("Perfect Level {0}", index),
        description=format("Get an S+ rating on level {0}", index),
        points=5,
        trigger=(
            CompleteLevel(index) &&
            prev(CurrentLevelRank()) == 0x00000000 &&
            CurrentLevelRank() == 0x00000005
        ),
        id=ach_id,
        badge="0",
        type=""
    )
    ach_id = ach_id + 1
    leaderboard(
        title=format("Speedrun Level {0}", index),
        description=format("Complete level {0} as fast as possible", index),
        start=CompleteLevel(index),
        cancel=always_false(),
        submit=always_true(),
        value=( (CurrentLevelFinalTime() * 1000) / 22 ),
        format="FIXED3",
        lower_is_better=true,
        id=leaderboard_id
    )
    leaderboard_id = leaderboard_id + 1
}

start_square = { 1: [2, 21, 1], 2: [7, 22, 1], 3: [2, 30, 4], 4: [1, 31, 2], 5: [20, 8, 1], 6: [2, 24, 2], 7: [37, 9, 1], 8: [10, 35, 2], 9: [6, 33, 1], 10: [19, 2, 4], 11: [11, 51, 1], 12: [24, 74, 1], 13: [3, 7, 3], 14: [1, 34, 3], 15: [1, 2, 3], 16: [12, 23, 1], 17: [67, 18, 1], 18: [2, 47, 1], 19: [4, 16, 1], 20: [26, 26, 1] }

function OnStartSquare(level) => PlayerX() == start_square[level][0] && PlayerY() == start_square[level][1] &&
                                 PlayerZ() == start_square[level][2]

function Arriving(level) => PlayerX() == start_square[level][0] && PlayerY() == start_square[level][1] &&
                            PlayerZ() > start_square[level][2] && prev(PlayerZ()) > PlayerZ() &&
                            Deaths() == 0

function Arrived(level) => OnStartSquare(level) && Deaths() == 0 &&
                           (prev(PlayerZ()) > start_square[level][2] || LevelTimer() <= 1)

function MoveBranches(level) {
    counting = !Arrived(level)
    return [counting && prev(PlayerX()) != PlayerX(),
            counting && prev(PlayerX()) == PlayerX() && prev(PlayerY()) != PlayerY(),
            counting && prev(PlayerX()) == PlayerX() && prev(PlayerY()) == PlayerY() &&
                prev(PlayerZ()) != PlayerZ()]
}

function AttemptStarted() => LevelTimer() < prev(LevelTimer())

move_limits = { 1: 34, 2: 73, 3: 50, 4: 117, 5: 43, 6: 114, 7: 155, 8: 161, 9: 100, 10: 121, 11: 135, 12: 250, 13: 93, 14: 168, 15: 232, 16: 80, 17: 249, 18: 223, 19: 194, 20: 209 }

for level in move_limits {
    limit = move_limits[level]
    achievement(
        title=format("Level {0} in {1} Moves", level, limit),
        description=format("Complete level {0} in {1} moves or fewer (every square entered and every layer climbed or dropped counts, pushes and rides included)", level, limit),
        points=10,
        trigger=(
            once(Arrived(level)) &&
            CompleteLevel(level) &&
            never(AttemptStarted()) &&
            never(Arriving(level)) &&
            never(CurrentLevel() != level) &&
            never(tally(limit + 1, MoveBranches(level)))
        ),
        badge="0"
    )
}
