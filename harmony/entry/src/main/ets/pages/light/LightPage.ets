import { AppTheme } from '../../common/theme/AppTheme'

@Component
struct LightPage {
  @State isOn: boolean = false

  build() {
    NavDestination() {
      Column({ space: 40 }) {
        Text(this.isOn ? '灯已开启' : '灯已关闭')
          .fontSize(26)
          .fontWeight(FontWeight.Bold)
          .fontColor(this.isOn ? AppTheme.COLOR_PRIMARY : AppTheme.TEXT_DISABLED)

        if (this.isOn) {
          Image($r('app.media.img_light'))
            .width('80%')
            .borderRadius(20)
        } else {
          Image($r('app.media.img_dark'))
            .width('80%')
            .borderRadius(20)
        }

        Button({ type: ButtonType.Circle }) {
          Image($r('app.media.icon_switch'))
            .width(40)
            .height(40)
        }
        .width(80)
        .height(80)
        .backgroundColor('#333333')
        .shadow({
          radius: 10,
          color: this.isOn ? '#66FF9500' : '#66000000',
          offsetX: 0,
          offsetY: 4
        })
        .onClick(() => {
          this.isOn = !this.isOn
        })
      }
      .width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .title('开关灯')
  }
}

@Builder
export function LightPageBuilder(): void {
  LightPage()
}
