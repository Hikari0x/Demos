import { GameConfig } from '../../common/constants/GameConfig'
import { Peg } from './Peg'
import { SeededRandom } from './SeededRandom'

export class LevelGenerator {
  static levelSeed(level: number): number {
    return 100000 + level * 7919
  }

  static generatePegs(seed: number, difficulty: number): Peg[] {
    const rnd: SeededRandom = new SeededRandom(seed)
    const pattern: number = rnd.nextInt(0, 2)
    let pegs: Peg[] = []
    if (pattern === 0) {
      pegs = LevelGenerator.buildGridPegs(rnd, difficulty)
    } else if (pattern === 1) {
      pegs = LevelGenerator.buildDiamondPegs(rnd)
    } else {
      pegs = LevelGenerator.buildRingPegs(rnd)
    }
    if (pegs.length < GameConfig.MIN_PEG_COUNT) {
      const fallbackRnd: SeededRandom = new SeededRandom(seed + 17)
      pegs = LevelGenerator.buildGridPegs(fallbackRnd, 1)
    }
    return pegs
  }

  private static buildGridPegs(rnd: SeededRandom, difficulty: number): Peg[] {
    const pegs: Peg[] = []
    const cols: number = 7
    const rows: number = 5
    const startX: number = 0.12
    const startY: number = 0.14
    const stepX: number = 0.76 / (cols - 1)
    const stepY: number = 0.11
    const fillRate: number = Math.min(0.95, 0.7 + difficulty * 0.03)
    for (let row = 0; row < rows; row++) {
      for (let col = 0; col < cols; col++) {
        if (rnd.next() > fillRate) {
          continue
        }
        const rowOffset: number = row % 2 === 1 ? stepX / 2 : 0
        const x: number = startX + col * stepX + rowOffset + (rnd.next() - 0.5) * 0.02
        if (x < 0.08 || x > 0.92) {
          continue
        }
        const y: number = startY + row * stepY + (rnd.next() - 0.5) * 0.02
        const isBonus: boolean = rnd.next() < 0.15
        pegs.push(new Peg(pegs.length, x, y, isBonus))
      }
    }
    return pegs
  }

  private static buildDiamondPegs(rnd: SeededRandom): Peg[] {
    const pegs: Peg[] = []
    const centerX: number = 0.5
    const centerY: number = 0.4
    const step: number = 0.09
    for (let radius = 0; radius <= 4; radius++) {
      for (let k = -radius; k <= radius; k++) {
        const x: number = centerX + k * step
        if (x < 0.08 || x > 0.92) {
          continue
        }
        const yUp: number = centerY - (radius - Math.abs(k)) * step
        const yDown: number = centerY + (radius - Math.abs(k)) * step
        if (yUp > 0.1 && rnd.next() <= 0.8) {
          pegs.push(new Peg(pegs.length, x, yUp, rnd.next() < 0.15))
        }
        if (radius > 0 && yDown < 0.72 && rnd.next() <= 0.8) {
          pegs.push(new Peg(pegs.length, x, yDown, rnd.next() < 0.15))
        }
      }
    }
    return pegs
  }

  private static buildRingPegs(rnd: SeededRandom): Peg[] {
    const pegs: Peg[] = []
    const centerX: number = 0.5
    const centerY: number = 0.42
    const innerCount: number = 8
    for (let i = 0; i < innerCount; i++) {
      if (rnd.next() > 0.9) {
        continue
      }
      const angle: number = (i / innerCount) * Math.PI * 2
      pegs.push(new Peg(pegs.length,
        centerX + 0.14 * Math.cos(angle),
        centerY + 0.14 * Math.sin(angle),
        rnd.next() < 0.15))
    }
    const outerCount: number = 14
    for (let i = 0; i < outerCount; i++) {
      if (rnd.next() > 0.85) {
        continue
      }
      const angle: number = (i / outerCount) * Math.PI * 2
      const x: number = centerX + 0.28 * Math.cos(angle)
      const y: number = centerY + 0.28 * Math.sin(angle)
      if (x < 0.08 || x > 0.92 || y < 0.1 || y > 0.72) {
        continue
      }
      pegs.push(new Peg(pegs.length, x, y, rnd.next() < 0.15))
    }
    pegs.push(new Peg(pegs.length, centerX, centerY, rnd.next() < 0.3))
    const scatterCount: number = 8
    for (let i = 0; i < scatterCount; i++) {
      const x: number = 0.15 + rnd.next() * 0.7
      const y: number = 0.15 + rnd.next() * 0.5
      if (LevelGenerator.tooClose(pegs, x, y)) {
        continue
      }
      pegs.push(new Peg(pegs.length, x, y, rnd.next() < 0.15))
    }
    return pegs
  }

  private static tooClose(pegs: Peg[], x: number, y: number): boolean {
    for (const peg of pegs) {
      const dx: number = peg.posX - x
      const dy: number = peg.posY - y
      if (dx * dx + dy * dy < 0.005) {
        return true
      }
    }
    return false
  }
}
