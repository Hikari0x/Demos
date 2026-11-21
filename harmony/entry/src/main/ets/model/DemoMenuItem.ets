export class DemoMenuItem {
  readonly itemName: string
  readonly routeName: string
  readonly itemColor: string

  constructor(itemName: string, routeName: string, itemColor: string) {
    this.itemName = itemName
    this.routeName = routeName
    this.itemColor = itemColor
  }
}
