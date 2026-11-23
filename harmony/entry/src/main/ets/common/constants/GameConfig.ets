export class GameConfig {
  static readonly BALL_RADIUS: number = 12

  static readonly PEG_RADIUS: number = 9

  static readonly TICK_INTERVAL: number = 16

  static readonly BASE_BALL_SPEED: number = 7

  static readonly SPEED_STEP_PER_LEVEL: number = 0.3

  static readonly MAX_BALL_SPEED: number = 11

  static readonly LEVEL_BASE_BALLS: number = 6

  static readonly MIN_LEVEL_BALLS: number = 4

  static readonly DAILY_BALLS: number = 6

  static readonly EXIT_HALF_WIDTH: number = 40

  static readonly LAUNCHER_OFFSET: number = 14

  static readonly SHOT_MAX_TICKS: number = 900

  static readonly COMBO_WINDOW_MS: number = 2000

  static readonly COMBO_MAX: number = 8

  static readonly PEG_BASE_SCORE: number = 10

  static readonly BONUS_PEG_MULTIPLIER: number = 2

  static readonly REMAINING_BALL_BONUS: number = 200

  static readonly MIN_PEG_COUNT: number = 20

  static readonly GUIDE_LENGTH: number = 110

  static readonly BALL_DOT_COUNT: number = 6

  static readonly AIM_MIN_ANGLE: number = -0.12

  static readonly AIM_MAX_ANGLE: number = -(Math.PI - 0.12)
}
