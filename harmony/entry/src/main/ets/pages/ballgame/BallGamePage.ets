import { AppTheme } from '../../common/theme/AppTheme'
import { GameConfig } from '../../common/constants/GameConfig'
import { GameScoreStore } from '../../common/utils/GameScoreStore'
import { LevelGenerator } from '../../model/ballgame/LevelGenerator'
import { Peg } from '../../model/ballgame/Peg'
import { SeededRandom } from '../../model/ballgame/SeededRandom'

@ObservedV2
class GameBall {
  @Trace posX: number = 0
  @Trace posY: number = 0
  @Trace inPlay: boolean = false
  velocityX: number = 0
  velocityY: number = 0
  isFree: boolean = false
  shotTicks: number = 0
}

enum GamePhase {
  MENU,
  PLAYING,
  RESULT
}

enum GameMode {
  LEVELS,
  DAILY
}

@ComponentV2
struct BallGamePage {
  @Local phase: GamePhase = GamePhase.MENU
  @Local mode: GameMode = GameMode.LEVELS
  @Local pegs: Peg[] = []
  @Local pegsLeft: number = 0
  @Local ball: GameBall = new GameBall()
  @Local level: number = 1
  @Local ballsLeft: number = 0
  @Local levelScore: number = 0
  @Local runTotal: number = 0
  @Local comboCount: number = 0
  @Local bestCombo: number = 0
  @Local lightsOn: boolean = true
  @Local aimAngle: number = -Math.PI / 2
  @Local isAiming: boolean = false
  @Local resultCleared: boolean = false
  @Local resultBonus: number = 0
  @Local resultIsNewRecord: boolean = false
  @Local menuHighScore: number = 0
  @Local menuMaxLevel: number = 1
  @Local menuDailyBest: number = 0
  private readonly dailyLabel: string = SeededRandom.todayLabel()
  private readonly ballDotIndices: number[] = [0, 1, 2, 3, 4, 5]
  areaWidth: number = 0
  areaHeight: number = 0
  private timerId: number = -1
  private ballSpeed: number = GameConfig.BASE_BALL_SPEED
  private ticksSinceHit: number = 0
  private scoreStore: GameScoreStore = new GameScoreStore()

  aboutToAppear(): void {
    const context: Context | undefined = this.getUIContext().getHostContext()
    if (context !== undefined) {
      this.scoreStore.init(context)
        .then(() => {
          this.refreshMenuStats()
        })
        .catch(() => {
        })
    }
    this.timerId = setInterval(() => {
      this.tick()
    }, GameConfig.TICK_INTERVAL)
  }

  aboutToDisappear(): void {
    if (this.timerId !== -1) {
      clearInterval(this.timerId)
      this.timerId = -1
    }
  }

  refreshMenuStats(): void {
    this.menuHighScore = this.scoreStore.getHighScore()
    this.menuMaxLevel = this.scoreStore.getMaxLevel()
    this.menuDailyBest = this.scoreStore.getDailyBest(SeededRandom.todayString())
  }

  startLevelMode(): void {
    this.mode = GameMode.LEVELS
    this.runTotal = 0
    this.beginLevel(1)
  }

  startDailyMode(): void {
    this.mode = GameMode.DAILY
    this.runTotal = 0
    this.beginDaily()
  }

  beginLevel(level: number): void {
    this.level = level
    this.ballSpeed = Math.min(GameConfig.MAX_BALL_SPEED,
      GameConfig.BASE_BALL_SPEED + (level - 1) * GameConfig.SPEED_STEP_PER_LEVEL)
    const ballCount: number = Math.max(GameConfig.MIN_LEVEL_BALLS,
      GameConfig.LEVEL_BASE_BALLS - Math.floor((level - 1) / 4))
    if (level > this.menuMaxLevel) {
      this.menuMaxLevel = level
      this.scoreStore.saveMaxLevel(level)
    }
    this.setupPlay(LevelGenerator.levelSeed(level), level, ballCount)
  }

  beginDaily(): void {
    this.ballSpeed = GameConfig.BASE_BALL_SPEED
    this.setupPlay(SeededRandom.todaySeed(), 2, GameConfig.DAILY_BALLS)
  }

  setupPlay(seed: number, difficulty: number, ballCount: number): void {
    this.pegs = LevelGenerator.generatePegs(seed, difficulty)
    this.pegsLeft = this.pegs.length
    this.ballsLeft = ballCount
    this.levelScore = 0
    this.comboCount = 0
    this.bestCombo = 0
    this.ticksSinceHit = 0
    this.resultIsNewRecord = false
    this.resultBonus = 0
    this.isAiming = false
    this.ball.inPlay = false
    this.phase = GamePhase.PLAYING
  }

  toggleLights(): void {
    this.lightsOn = !this.lightsOn
  }

  onGameTouch(event: TouchEvent): void {
    if (this.phase !== GamePhase.PLAYING || this.ball.inPlay || this.ballsLeft <= 0) {
      return
    }
    if (event.touches.length === 0) {
      return
    }
    if (event.type === TouchType.Down || event.type === TouchType.Move) {
      this.isAiming = true
      this.aimAngle = this.clampAim(event.touches[0].x, event.touches[0].y)
    } else if (event.type === TouchType.Up) {
      if (this.isAiming) {
        this.isAiming = false
        this.launchBall()
      }
    } else if (event.type === TouchType.Cancel) {
      this.isAiming = false
    }
  }

  clampAim(touchX: number, touchY: number): number {
    const originX: number = this.areaWidth / 2
    const originY: number = this.areaHeight - GameConfig.LAUNCHER_OFFSET
    const angle: number = Math.atan2(touchY - originY, touchX - originX)
    if (angle >= 0) {
      return angle < Math.PI / 2 ? GameConfig.AIM_MIN_ANGLE : GameConfig.AIM_MAX_ANGLE
    }
    return Math.min(GameConfig.AIM_MIN_ANGLE, Math.max(GameConfig.AIM_MAX_ANGLE, angle))
  }

  launchBall(): void {
    if (this.phase !== GamePhase.PLAYING || this.ball.inPlay || this.ballsLeft <= 0) {
      return
    }
    if (this.areaWidth <= 0 || this.areaHeight <= 0) {
      return
    }
    this.ballsLeft--
    const ball: GameBall = this.ball
    ball.posX = this.areaWidth / 2
    ball.posY = this.areaHeight - GameConfig.LAUNCHER_OFFSET
    ball.velocityX = this.ballSpeed * Math.cos(this.aimAngle)
    ball.velocityY = this.ballSpeed * Math.sin(this.aimAngle)
    ball.isFree = false
    ball.shotTicks = 0
    ball.inPlay = true
  }

  tick(): void {
    if (this.phase !== GamePhase.PLAYING || !this.ball.inPlay) {
      return
    }
    if (this.areaWidth <= 0 || this.areaHeight <= 0) {
      return
    }
    this.ticksSinceHit++
    if (this.comboCount > 0 &&
      this.ticksSinceHit * GameConfig.TICK_INTERVAL >= GameConfig.COMBO_WINDOW_MS) {
      this.comboCount = 0
    }
    const ball: GameBall = this.ball
    ball.shotTicks++
    ball.posX += ball.velocityX
    ball.posY += ball.velocityY
    this.bounceWalls(ball)
    if (ball.inPlay) {
      this.hitPegs(ball)
    }
  }

  bounceWalls(ball: GameBall): void {
    const width: number = this.areaWidth
    const height: number = this.areaHeight
    const radius: number = GameConfig.BALL_RADIUS
    if (ball.posX - radius < 0) {
      ball.posX = radius
      ball.velocityX = Math.abs(ball.velocityX)
    } else if (ball.posX + radius > width) {
      ball.posX = width - radius
      ball.velocityX = -Math.abs(ball.velocityX)
    }
    if (ball.posY - radius < 0) {
      ball.posY = radius
      ball.velocityY = Math.abs(ball.velocityY)
    }
    if (ball.posY + radius >= height) {
      if (ball.isFree && Math.abs(ball.posX - width / 2) <= GameConfig.EXIT_HALF_WIDTH) {
        this.endShot()
        return
      }
      ball.posY = height - radius
      ball.velocityY = -Math.abs(ball.velocityY)
    }
    if (!ball.isFree &&
      (ball.posY < height - radius * 4 || Math.abs(ball.posX - width / 2) > GameConfig.EXIT_HALF_WIDTH)) {
      ball.isFree = true
    }
    if (ball.shotTicks >= GameConfig.SHOT_MAX_TICKS) {
      this.endShot()
    }
  }

  hitPegs(ball: GameBall): void {
    const minDist: number = GameConfig.BALL_RADIUS + GameConfig.PEG_RADIUS
    for (const peg of this.pegs) {
      if (!peg.alive) {
        continue
      }
      const pegX: number = peg.posX * this.areaWidth
      const pegY: number = peg.posY * this.areaHeight
      const dx: number = ball.posX - pegX
      const dy: number = ball.posY - pegY
      const distSq: number = dx * dx + dy * dy
      if (distSq >= minDist * minDist) {
        continue
      }
      let dist: number = Math.sqrt(distSq)
      if (dist < 0.01) {
        dist = 0.01
      }
      const nx: number = dx / dist
      const ny: number = dy / dist
      const dot: number = ball.velocityX * nx + ball.velocityY * ny
      if (dot < 0) {
        ball.velocityX -= 2 * dot * nx
        ball.velocityY -= 2 * dot * ny
      }
      ball.posX = pegX + nx * (minDist + 1)
      ball.posY = pegY + ny * (minDist + 1)
      peg.alive = false
      this.pegsLeft--
      this.ticksSinceHit = 0
      this.comboCount++
      if (this.comboCount > this.bestCombo) {
        this.bestCombo = this.comboCount
      }
      const multiplier: number = Math.min(this.comboCount, GameConfig.COMBO_MAX)
      const baseScore: number = peg.isBonus
        ? GameConfig.PEG_BASE_SCORE * GameConfig.BONUS_PEG_MULTIPLIER
        : GameConfig.PEG_BASE_SCORE
      this.levelScore += baseScore * multiplier
      if (this.pegsLeft === 0) {
        this.finishClear()
        return
      }
    }
  }

  endShot(): void {
    this.ball.inPlay = false
    if (this.ballsLeft === 0 && this.pegsLeft > 0) {
      this.finishRun(false)
    }
  }

  finishClear(): void {
    this.resultBonus = this.ballsLeft * GameConfig.REMAINING_BALL_BONUS
    this.levelScore += this.resultBonus
    this.finishRun(true)
  }

  finishRun(cleared: boolean): void {
    this.resultCleared = cleared
    this.resultIsNewRecord = false
    if (this.mode === GameMode.LEVELS) {
      this.runTotal += this.levelScore
      if (this.runTotal > this.menuHighScore) {
        this.menuHighScore = this.runTotal
        this.resultIsNewRecord = true
        this.scoreStore.saveHighScore(this.runTotal)
      }
    } else {
      if (this.levelScore > this.menuDailyBest) {
        this.menuDailyBest = this.levelScore
        this.resultIsNewRecord = true
        this.scoreStore.saveDailyBest(SeededRandom.todayString(), this.levelScore)
      }
    }
    this.phase = GamePhase.RESULT
  }

  goNextLevel(): void {
    this.beginLevel(this.level + 1)
  }

  retryLevel(): void {
    this.beginLevel(this.level)
  }

  retryDaily(): void {
    this.beginDaily()
  }

  backToMenu(): void {
    this.refreshMenuStats()
    this.phase = GamePhase.MENU
  }

  build() {
    NavDestination() {
      Column() {
        Stack({ alignContent: Alignment.Center }) {
          // 底部中央出口标记
          Row()
            .width(GameConfig.EXIT_HALF_WIDTH * 2)
            .height(4)
            .borderRadius(2)
            .backgroundColor(this.lightsOn ? '#26000000' : '#33FFFFFF')
            .position({ x: '50%', y: '100%' })
            .markAnchor({ x: '50%', y: '100%' })

          // 发射器
          Circle()
            .width(20)
            .height(20)
            .fill(this.lightsOn ? '#33000000' : '#33FFFFFF')
            .stroke(this.lightsOn ? AppTheme.COLOR_PRIMARY : '#FFB84D')
            .strokeWidth(2)
            .position({ x: '50%', y: '100%' })
            .markAnchor({ x: '50%', y: '50%' })

          // 圆点
          ForEach(this.pegs, (peg: Peg) => {
            if (peg.alive) {
              Circle()
                .width(GameConfig.PEG_RADIUS * 2)
                .height(GameConfig.PEG_RADIUS * 2)
                .fill(peg.isBonus
                  ? (this.lightsOn ? AppTheme.COLOR_PURPLE : '#3D2A52')
                  : (this.lightsOn ? AppTheme.COLOR_PRIMARY : '#4D3300'))
                .stroke(peg.isBonus ? '#80FFFFFF' : (this.lightsOn ? '#33FFFFFF' : '#59FFB84D'))
                .strokeWidth(1)
                .shadow({
                  radius: this.lightsOn ? 3 : 10,
                  color: this.lightsOn ? '#1A000000' : (peg.isBonus ? '#80C39BFF' : '#80FFB84D'),
                  offsetX: 0,
                  offsetY: 0
                })
                .position({
                  x: `${peg.posX * 100}%`,
                  y: `${peg.posY * 100}%`
                })
                .markAnchor({ x: '50%', y: '50%' })
            }
          }, (peg: Peg) => peg.pegId.toString())

          // 小球
          if (this.ball.inPlay) {
            Circle()
              .width(GameConfig.BALL_RADIUS * 2)
              .height(GameConfig.BALL_RADIUS * 2)
              .fill(this.lightsOn ? '#FFFFFF' : '#000000')
              .stroke(this.lightsOn ? '#FFD0D7DE' : '#59FFFFFF')
              .strokeWidth(1)
              .shadow({
                radius: this.lightsOn ? 4 : 16,
                color: this.lightsOn ? '#26000000' : '#80B4C7FF',
                offsetX: 0,
                offsetY: 0
              })
              .position({
                x: this.ball.posX - GameConfig.BALL_RADIUS,
                y: this.ball.posY - GameConfig.BALL_RADIUS
              })
          }

          // 瞄准辅助线
          if (this.isAiming && !this.ball.inPlay && this.phase === GamePhase.PLAYING) {
            Line()
              .width(GameConfig.GUIDE_LENGTH)
              .height(2)
              .startPoint([0, 1])
              .endPoint([GameConfig.GUIDE_LENGTH, 1])
              .stroke(this.lightsOn ? '#80FF9500' : '#80FFB84D')
              .strokeWidth(2)
              .position({ x: '50%', y: '100%' })
              .markAnchor({ x: 0, y: GameConfig.LAUNCHER_OFFSET })
              .rotate({
                angle: this.aimAngle * 180 / Math.PI,
                centerX: '0%',
                centerY: '50%'
              })
          }

          // 顶部信息栏
          Row() {
            Column({ space: 2 }) {
              Text(this.mode === GameMode.LEVELS ? `第 ${this.level} 关` : `每日挑战 ${this.dailyLabel}`)
                .fontSize(AppTheme.FONT_SM)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.lightsOn ? AppTheme.TEXT_PRIMARY : '#FFFFFF')
              Text(this.mode === GameMode.LEVELS
                ? `得分 ${this.levelScore} · 总分 ${this.runTotal}`
                : `得分 ${this.levelScore} · 今日最佳 ${this.menuDailyBest}`)
                .fontSize(AppTheme.FONT_XS)
                .fontColor(this.lightsOn ? '#80000000' : '#80FFFFFF')
            }
            .alignItems(HorizontalAlign.Start)

            Column({ space: 2 }) {
              Text(`剩余圆点 ${this.pegsLeft}`)
                .fontSize(AppTheme.FONT_SM)
                .fontColor(this.lightsOn ? AppTheme.TEXT_PRIMARY : '#FFFFFF')
              Text(`连击峰值 ×${this.bestCombo}`)
                .fontSize(AppTheme.FONT_XS)
                .fontColor(this.lightsOn ? '#80000000' : '#80FFFFFF')
            }
            .alignItems(HorizontalAlign.End)
          }
          .width('100%')
          .justifyContent(FlexAlign.SpaceBetween)
          .padding(12)
          .position({ x: 0, y: 0 })

          // 连击徽标
          if (this.comboCount >= 2 && this.phase === GamePhase.PLAYING) {
            Text(`×${this.comboCount} 连击`)
              .fontSize(AppTheme.FONT_XL)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.comboCount >= 7 ? AppTheme.COLOR_DANGER
                : (this.comboCount >= 4 ? AppTheme.COLOR_WARNING : AppTheme.COLOR_INFO))
              .position({ x: '50%', y: '18%' })
              .markAnchor({ x: '50%', y: '50%' })
          }

          // 主菜单
          if (this.phase === GamePhase.MENU) {
            Column() {
              Column({ space: 18 }) {
                Text('弹球闯关')
                  .fontSize(34)
                  .fontWeight(FontWeight.Bold)
                  .fontColor(this.lightsOn ? AppTheme.TEXT_PRIMARY : '#FFFFFF')
                Column({ space: 4 }) {
                  Text(`最高分 ${this.menuHighScore} · 最高关卡 ${this.menuMaxLevel}`)
                    .fontSize(AppTheme.FONT_SM)
                    .fontColor(this.lightsOn ? AppTheme.TEXT_SECONDARY : '#99FFFFFF')
                  Text(`今日最佳 ${this.menuDailyBest} 分`)
                    .fontSize(AppTheme.FONT_SM)
                    .fontColor(this.lightsOn ? AppTheme.TEXT_SECONDARY : '#99FFFFFF')
                }
                Button('开始闯关')
                  .width('100%')
                  .height(46)
                  .fontSize(AppTheme.FONT_LG)
                  .backgroundColor(AppTheme.COLOR_PRIMARY)
                  .onClick(() => {
                    this.startLevelMode()
                  })
                Button(`每日挑战 · ${this.dailyLabel}`)
                  .width('100%')
                  .height(46)
                  .fontSize(AppTheme.FONT_LG)
                  .backgroundColor(AppTheme.COLOR_INFO)
                  .onClick(() => {
                    this.startDailyMode()
                  })
                Text('拖动瞄准，松手发球；击碎全部圆点过关，连击越高得分越多')
                  .fontSize(AppTheme.FONT_XS)
                  .fontColor(this.lightsOn ? AppTheme.TEXT_TERTIARY : '#66FFFFFF')
              }
              .width('84%')
              .padding(28)
              .borderRadius(18)
              .backgroundColor(this.lightsOn ? AppTheme.BG_CARD : '#1E1E33')
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
            .backgroundColor('#66000000')
          }

          // 结算面板
          if (this.phase === GamePhase.RESULT) {
            Column() {
              Column({ space: 12 }) {
                if (this.resultCleared) {
                  Text(this.mode === GameMode.LEVELS ? `第 ${this.level} 关通过！` : '今日挑战完成！')
                    .fontSize(24)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.lightsOn ? AppTheme.TEXT_PRIMARY : '#FFFFFF')
                } else {
                  Text(this.mode === GameMode.LEVELS ? `第 ${this.level} 关失败` : '今日挑战结束')
                    .fontSize(24)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(this.lightsOn ? AppTheme.TEXT_PRIMARY : '#FFFFFF')
                }
                if (this.resultCleared && this.mode === GameMode.LEVELS) {
                  Text(`本关得分 ${this.levelScore - this.resultBonus} · 剩球奖励 +${this.resultBonus}`)
                    .fontSize(AppTheme.FONT_SM)
                    .fontColor(this.lightsOn ? AppTheme.TEXT_SECONDARY : '#99FFFFFF')
                } else {
                  Text(`本局得分 ${this.levelScore}`)
                    .fontSize(AppTheme.FONT_SM)
                    .fontColor(this.lightsOn ? AppTheme.TEXT_SECONDARY : '#99FFFFFF')
                }
                if (this.mode === GameMode.LEVELS) {
                  Text(`累计总分 ${this.runTotal}`)
                    .fontSize(AppTheme.FONT_MD)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.lightsOn ? AppTheme.TEXT_PRIMARY : '#FFFFFF')
                } else {
                  Text(`今日最佳 ${this.menuDailyBest} 分`)
                    .fontSize(AppTheme.FONT_MD)
                    .fontWeight(FontWeight.Medium)
                    .fontColor(this.lightsOn ? AppTheme.TEXT_PRIMARY : '#FFFFFF')
                }
                Text(`最高连击 ×${this.bestCombo}`)
                  .fontSize(AppTheme.FONT_SM)
                  .fontColor(this.lightsOn ? AppTheme.TEXT_SECONDARY : '#99FFFFFF')
                if (this.resultIsNewRecord) {
                  Text('新纪录！')
                    .fontSize(AppTheme.FONT_LG)
                    .fontWeight(FontWeight.Bold)
                    .fontColor(AppTheme.COLOR_DANGER)
                }
                if (this.resultCleared && this.mode === GameMode.LEVELS) {
                  Button('下一关')
                    .width('100%')
                    .height(44)
                    .fontSize(AppTheme.FONT_MD)
                    .backgroundColor(AppTheme.COLOR_PRIMARY)
                    .onClick(() => {
                      this.goNextLevel()
                    })
                } else if (this.mode === GameMode.LEVELS) {
                  Button('重试本关')
                    .width('100%')
                    .height(44)
                    .fontSize(AppTheme.FONT_MD)
                    .backgroundColor(AppTheme.COLOR_PRIMARY)
                    .onClick(() => {
                      this.retryLevel()
                    })
                } else {
                  Button('再试一次')
                    .width('100%')
                    .height(44)
                    .fontSize(AppTheme.FONT_MD)
                    .backgroundColor(AppTheme.COLOR_PRIMARY)
                    .onClick(() => {
                      this.retryDaily()
                    })
                }
                Button('返回主页')
                  .width('100%')
                  .height(44)
                  .fontSize(AppTheme.FONT_MD)
                  .backgroundColor(this.lightsOn ? '#F0F0F0' : '#33FFFFFF')
                  .fontColor(this.lightsOn ? '#333333' : '#FFFFFF')
                  .onClick(() => {
                    this.backToMenu()
                  })
              }
              .width('84%')
              .padding(28)
              .borderRadius(18)
              .backgroundColor(this.lightsOn ? AppTheme.BG_CARD : '#1E1E33')
            }
            .width('100%')
            .height('100%')
            .justifyContent(FlexAlign.Center)
            .backgroundColor('#66000000')
          }
        }
        .layoutWeight(1)
        .width('100%')
        .backgroundColor(this.lightsOn ? '#F0F4F8' : '#0D0D1A')
        .onTouch((event: TouchEvent) => {
          this.onGameTouch(event)
        })
        .onAreaChange((oldValue: Area, newValue: Area) => {
          const newWidth = newValue.width
          const newHeight = newValue.height
          if (typeof newWidth === 'number') {
            this.areaWidth = newWidth
          }
          if (typeof newHeight === 'number') {
            this.areaHeight = newHeight
          }
        })

        // 底部控制栏
        Row({ space: 12 }) {
          Button(this.lightsOn ? '关灯' : '开灯')
            .fontSize(AppTheme.FONT_SM)
            .height(36)
            .padding({ left: 14, right: 14 })
            .backgroundColor(this.lightsOn ? '#F0F0F0' : '#33FFFFFF')
            .fontColor(this.lightsOn ? '#333333' : '#FFFFFF')
            .onClick(() => {
              this.toggleLights()
            })

          Text(this.phase === GamePhase.PLAYING ? '拖动瞄准 · 松手发球' : '弹球闯关')
            .layoutWeight(1)
            .fontSize(AppTheme.FONT_SM)
            .textAlign(TextAlign.Center)
            .fontColor(this.lightsOn ? '#80000000' : '#80FFFFFF')

          Row({ space: 4 }) {
            ForEach(this.ballDotIndices, (dotIndex: number) => {
              Circle()
                .width(10)
                .height(10)
                .fill(dotIndex < this.ballsLeft
                  ? (this.lightsOn ? AppTheme.COLOR_PRIMARY : '#FFB84D')
                  : (this.lightsOn ? '#E5E7EB' : '#33FFFFFF'))
            }, (dotIndex: number) => dotIndex.toString())
          }
        }
        .width('100%')
        .height(64)
        .padding({ left: 16, right: 16 })
        .alignItems(VerticalAlign.Center)
        .backgroundColor(this.lightsOn ? '#FFFFFF' : '#151527')
      }
      .width('100%')
      .height('100%')
      .backgroundColor(this.lightsOn ? '#FFFFFF' : '#151527')
    }
    .title('弹球游戏')
  }
}

@Builder
export function BallGamePageBuilder(): void {
  BallGamePage()
}
