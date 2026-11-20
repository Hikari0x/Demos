import { AppTheme } from '../../common/theme/AppTheme'

const BALL_RADIUS: number = 12
const BALL_SPEED: number = 8
const MAX_BALLS: number = 8
const EXIT_HALF_WIDTH: number = 36
const TICK_INTERVAL: number = 16

@ObservedV2
class Ball {
  readonly ballId: number
  readonly ballRadius: number
  @Trace posX: number
  @Trace posY: number
  velocityX: number
  velocityY: number
  isFree: boolean = false
  cooldown: number = 0

  constructor(ballId: number, posX: number, posY: number,
    velocityX: number, velocityY: number, ballRadius: number) {
    this.ballId = ballId
    this.posX = posX
    this.posY = posY
    this.velocityX = velocityX
    this.velocityY = velocityY
    this.ballRadius = ballRadius
  }
}

@ComponentV2
struct BallGamePage {
  @Local balls: Ball[] = []
  @Local totalCount: number = 0
  @Local roundCount: number = 0
  @Local lightsOn: boolean = true
  @Local roundOver: boolean = false
  @Local isPlaying: boolean = false
  areaWidth: number = 0
  areaHeight: number = 0
  private timerId: number = -1
  private nextBallId: number = 1

  aboutToAppear(): void {
    this.timerId = setInterval(() => {
      this.tick()
    }, TICK_INTERVAL)
  }

  aboutToDisappear(): void {
    if (this.timerId !== -1) {
      clearInterval(this.timerId)
      this.timerId = -1
    }
  }

  serve(): void {
    if (this.isPlaying || this.areaWidth <= 0 || this.areaHeight <= 0) {
      return
    }
    this.roundOver = false
    this.roundCount = 0
    this.isPlaying = true
    this.addBall()
  }

  addBall(): void {
    if (this.balls.length >= MAX_BALLS || this.areaWidth <= 0 || this.areaHeight <= 0) {
      return
    }
    const angle: number = (Math.random() * 100 - 50) * Math.PI / 180
    const ball: Ball = new Ball(
      this.nextBallId++,
      this.areaWidth / 2,
      this.areaHeight - BALL_RADIUS - 2,
      BALL_SPEED * Math.sin(angle),
      -BALL_SPEED * Math.cos(angle),
      BALL_RADIUS
    )
    this.balls = [...this.balls, ball]
  }

  toggleLights(): void {
    this.lightsOn = !this.lightsOn
  }

  tick(): void {
    if (this.areaWidth <= 0 || this.areaHeight <= 0 || this.balls.length === 0) {
      return
    }
    const width: number = this.areaWidth
    const height: number = this.areaHeight
    const capturedIds: number[] = []
    for (const ball of this.balls) {
      this.moveBall(ball, width, height, capturedIds)
    }
    for (let i = 0; i < this.balls.length; i++) {
      for (let j = i + 1; j < this.balls.length; j++) {
        this.handleBallCollision(this.balls[i], this.balls[j])
      }
    }
    if (capturedIds.length > 0) {
      const remaining: Ball[] =
        this.balls.filter((ball: Ball): boolean => !capturedIds.includes(ball.ballId))
      this.balls = remaining
      if (remaining.length === 0 && this.isPlaying) {
        this.isPlaying = false
        this.roundOver = true
      }
    }
  }

  moveBall(ball: Ball, width: number, height: number, capturedIds: number[]): void {
    if (ball.cooldown > 0) {
      ball.cooldown--
    }
    ball.posX += ball.velocityX
    ball.posY += ball.velocityY
    if (ball.posX - ball.ballRadius < 0) {
      ball.posX = ball.ballRadius
      ball.velocityX = Math.abs(ball.velocityX)
      this.recordCollision()
    } else if (ball.posX + ball.ballRadius > width) {
      ball.posX = width - ball.ballRadius
      ball.velocityX = -Math.abs(ball.velocityX)
      this.recordCollision()
    }
    if (ball.posY - ball.ballRadius < 0) {
      ball.posY = ball.ballRadius
      ball.velocityY = Math.abs(ball.velocityY)
      this.recordCollision()
    } else if (ball.posY + ball.ballRadius >= height) {
      if (ball.isFree && Math.abs(ball.posX - width / 2) <= EXIT_HALF_WIDTH) {
        capturedIds.push(ball.ballId)
      } else {
        ball.posY = height - ball.ballRadius
        ball.velocityY = -Math.abs(ball.velocityY)
        this.recordCollision()
      }
    }
    if (!ball.isFree &&
      (ball.posY < height - ball.ballRadius * 4 || Math.abs(ball.posX - width / 2) > EXIT_HALF_WIDTH)) {
      ball.isFree = true
    }
  }

  handleBallCollision(first: Ball, second: Ball): void {
    if (first.cooldown > 0 || second.cooldown > 0) {
      return
    }
    const dx: number = second.posX - first.posX
    const dy: number = second.posY - first.posY
    const minDist: number = first.ballRadius + second.ballRadius
    const distSq: number = dx * dx + dy * dy
    if (distSq >= minDist * minDist) {
      return
    }
    this.recordCollision()
    let dist: number = Math.sqrt(distSq)
    if (dist < 0.01) {
      dist = 0.01
    }
    const nx: number = dx / dist
    const ny: number = dy / dist
    const overlap: number = (minDist - dist) / 2 + 1
    first.posX -= nx * overlap
    first.posY -= ny * overlap
    second.posX += nx * overlap
    second.posY += ny * overlap
    const angle: number = Math.random() * Math.PI * 2
    const speedFirst: number =
      Math.sqrt(first.velocityX * first.velocityX + first.velocityY * first.velocityY)
    const speedSecond: number =
      Math.sqrt(second.velocityX * second.velocityX + second.velocityY * second.velocityY)
    first.velocityX = speedFirst * Math.cos(angle)
    first.velocityY = speedFirst * Math.sin(angle)
    second.velocityX = -speedSecond * Math.cos(angle)
    second.velocityY = -speedSecond * Math.sin(angle)
    first.cooldown = 8
    second.cooldown = 8
  }

  recordCollision(): void {
    this.totalCount++
    this.roundCount++
  }

  build() {
    NavDestination() {
      Column() {
        Stack({ alignContent: Alignment.Center }) {
          // 底部中央出口标记
          Row()
            .width(EXIT_HALF_WIDTH * 2)
            .height(4)
            .borderRadius(2)
            .backgroundColor(this.lightsOn ? '#26000000' : '#33FFFFFF')
            .position({ x: '50%', y: '100%' })
            .markAnchor({ x: '50%', y: '100%' })

          // 中央计分：总累计 + 本轮
          Column({ space: 4 }) {
            Text('累计碰撞')
              .fontSize(14)
              .fontColor(this.lightsOn ? '#99000000' : '#99FFFFFF')
            Text(`${this.totalCount}`)
              .fontSize(64)
              .fontWeight(FontWeight.Bold)
              .fontColor(this.lightsOn ? AppTheme.TEXT_PRIMARY : '#FFFFFF')
            Text(`本轮 ${this.roundCount}`)
              .fontSize(16)
              .fontColor(this.lightsOn ? '#80000000' : '#80FFFFFF')
            if (this.roundOver) {
              Text('本轮结束')
                .fontSize(20)
                .fontWeight(FontWeight.Medium)
                .fontColor(this.lightsOn ? AppTheme.COLOR_PRIMARY : '#FFB84D')
                .margin({ top: 8 })
            }
          }

          // 小球
          ForEach(this.balls, (ball: Ball) => {
            Circle()
              .width(ball.ballRadius * 2)
              .height(ball.ballRadius * 2)
              .fill(this.lightsOn ? '#FFFFFF' : '#000000')
              .stroke(this.lightsOn ? '#FFD0D7DE' : '#59FFFFFF')
              .strokeWidth(1)
              .shadow({
                radius: this.lightsOn ? 4 : 16,
                color: this.lightsOn ? '#26000000' : '#80B4C7FF',
                offsetX: 0,
                offsetY: 0
              })
              .position({ x: ball.posX - ball.ballRadius, y: ball.posY - ball.ballRadius })
          }, (ball: Ball) => ball.ballId.toString())

          // 右上角开关灯
          Column() {
            Button(this.lightsOn ? '关灯' : '开灯')
              .fontSize(14)
              .height(32)
              .padding({ left: 12, right: 12 })
              .backgroundColor(this.lightsOn ? '#F0F0F0' : '#33FFFFFF')
              .fontColor(this.lightsOn ? '#333333' : '#FFFFFF')
              .onClick(() => {
                this.toggleLights()
              })
          }
          .padding(12)
          .position({ x: '100%', y: '0%' })
          .markAnchor({ x: '100%', y: '0%' })
        }
        .layoutWeight(1)
        .width('100%')
        .backgroundColor(this.lightsOn ? '#F0F4F8' : '#0D0D1A')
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
        Row({ space: 16 }) {
          Button('发球')
            .width(110)
            .height(44)
            .fontSize(16)
            .backgroundColor(AppTheme.COLOR_PRIMARY)
            .enabled(!this.isPlaying)
            .opacity(!this.isPlaying ? 1 : 0.5)
            .onClick(() => {
              this.serve()
            })

          Button('+1 球')
            .width(110)
            .height(44)
            .fontSize(16)
            .backgroundColor(AppTheme.COLOR_INFO)
            .enabled(this.isPlaying && this.balls.length < MAX_BALLS)
            .opacity(this.isPlaying && this.balls.length < MAX_BALLS ? 1 : 0.5)
            .onClick(() => {
              this.addBall()
            })

          Text(`${this.balls.length}/${MAX_BALLS}`)
            .fontSize(16)
            .fontColor(this.lightsOn ? '#80000000' : '#80FFFFFF')
        }
        .width('100%')
        .height(76)
        .justifyContent(FlexAlign.Center)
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
