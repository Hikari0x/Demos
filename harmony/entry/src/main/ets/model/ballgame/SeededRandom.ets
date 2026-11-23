export class SeededRandom {
  private state: number

  constructor(seed: number) {
    let normalized: number = seed % 4294967296
    if (normalized < 0) {
      normalized += 4294967296
    }
    this.state = normalized === 0 ? 1 : normalized
  }

  next(): number {
    let value: number = Math.imul(1664525, this.state) + 1013904223
    value = value % 4294967296
    if (value < 0) {
      value += 4294967296
    }
    this.state = value
    return value / 4294967296
  }

  nextInt(min: number, max: number): number {
    return min + Math.floor(this.next() * (max - min + 1))
  }

  static todayString(): string {
    const now: Date = new Date()
    const month: number = now.getMonth() + 1
    const day: number = now.getDate()
    const monthStr: string = month < 10 ? `0${month}` : `${month}`
    const dayStr: string = day < 10 ? `0${day}` : `${day}`
    return `${now.getFullYear()}-${monthStr}-${dayStr}`
  }

  static todayLabel(): string {
    const parts: string[] = SeededRandom.todayString().split('-')
    return `${parts[1]}-${parts[2]}`
  }

  static todaySeed(): number {
    const now: Date = new Date()
    return now.getFullYear() * 10000 + (now.getMonth() + 1) * 100 + now.getDate()
  }
}
