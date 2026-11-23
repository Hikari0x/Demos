import preferences from '@ohos.data.preferences'
import { GameStorageKeys } from '../constants/GameStorageKeys'

export class GameScoreStore {
  private prefs: preferences.Preferences | null = null
  private highScore: number = 0
  private maxLevel: number = 1
  private dailyBest: number = 0
  private dailyDate: string = ''

  init(context: Context): Promise<void> {
    return preferences.getPreferences(context, GameStorageKeys.STORE_NAME)
      .then((prefs: preferences.Preferences) => {
        this.prefs = prefs
        const rawHigh: preferences.ValueType = prefs.getSync(GameStorageKeys.HIGH_SCORE, 0)
        if (typeof rawHigh === 'number') {
          this.highScore = rawHigh
        }
        const rawLevel: preferences.ValueType = prefs.getSync(GameStorageKeys.MAX_LEVEL, 1)
        if (typeof rawLevel === 'number') {
          this.maxLevel = rawLevel
        }
        const rawBest: preferences.ValueType = prefs.getSync(GameStorageKeys.DAILY_BEST, 0)
        if (typeof rawBest === 'number') {
          this.dailyBest = rawBest
        }
        const rawDate: preferences.ValueType = prefs.getSync(GameStorageKeys.DAILY_DATE, '')
        if (typeof rawDate === 'string') {
          this.dailyDate = rawDate
        }
      })
  }

  getHighScore(): number {
    return this.highScore
  }

  getMaxLevel(): number {
    return this.maxLevel
  }

  getDailyBest(today: string): number {
    return this.dailyDate === today ? this.dailyBest : 0
  }

  saveHighScore(score: number): void {
    this.highScore = score
    this.putAndFlush(GameStorageKeys.HIGH_SCORE, score)
  }

  saveMaxLevel(level: number): void {
    this.maxLevel = level
    this.putAndFlush(GameStorageKeys.MAX_LEVEL, level)
  }

  saveDailyBest(today: string, score: number): void {
    this.dailyBest = score
    this.dailyDate = today
    this.putAndFlush(GameStorageKeys.DAILY_BEST, score)
    this.putAndFlush(GameStorageKeys.DAILY_DATE, today)
  }

  private putAndFlush(key: string, value: preferences.ValueType): void {
    if (this.prefs === null) {
      return
    }
    this.prefs.putSync(key, value)
    this.prefs.flush().catch(() => {
    })
  }
}
