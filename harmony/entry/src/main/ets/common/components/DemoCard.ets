import { AppTheme } from '../theme/AppTheme'

@Component
export struct DemoCard {
  itemName: string = ''
  routeName: string = ''
  itemColor: string = ''
  onItemClick: () => void = () => {
  }

  build() {
    Row({ space: 12 }) {
      Circle()
        .width(10)
        .height(10)
        .fill(this.itemColor)

      Column({ space: 2 }) {
        Text(this.itemName)
          .fontSize(AppTheme.FONT_MD)
          .fontWeight(FontWeight.Medium)
          .fontColor(AppTheme.TEXT_PRIMARY)
        Text(this.routeName)
          .fontSize(AppTheme.FONT_XS)
          .fontColor(AppTheme.TEXT_TERTIARY)
      }
      .alignItems(HorizontalAlign.Start)
      .layoutWeight(1)

      Text('›')
        .fontSize(AppTheme.FONT_XL)
        .fontColor(AppTheme.TEXT_PLACEHOLDER)
    }
    .width('100%')
    .padding(AppTheme.PADDING_CARD)
    .backgroundColor(AppTheme.BG_CARD)
    .borderRadius(AppTheme.RADIUS_CARD)
    .onClick(() => {
      this.onItemClick()
    })
  }
}
