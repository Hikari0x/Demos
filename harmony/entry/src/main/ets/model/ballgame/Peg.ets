@ObservedV2
export class Peg {
  readonly pegId: number
  readonly posX: number
  readonly posY: number
  readonly isBonus: boolean
  @Trace alive: boolean = true

  constructor(pegId: number, posX: number, posY: number, isBonus: boolean) {
    this.pegId = pegId
    this.posX = posX
    this.posY = posY
    this.isBonus = isBonus
  }
}
