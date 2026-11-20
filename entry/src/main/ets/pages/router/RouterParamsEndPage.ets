import { AppTheme } from '../../common/theme/AppTheme'

interface RouterParams {
  id: number
  name: string
  age: string
}

@Component
struct RouterParamsEndPage {
  @State receivedName: string = ''

  build() {
    NavDestination() {
      Column({ space: 50 }) {
        Text('RouterParamsEndPage')
          .fontSize(40)
          .fontWeight(FontWeight.Bold)

        Text(this.receivedName === '' ? '未收到参数' : `收到参数 name: ${this.receivedName}`)
          .fontSize(20)
          .fontColor(AppTheme.COLOR_INFO)

        Blank()
        Button('打印参数')
          .onClick(() => {
            console.log(`name:${this.receivedName}`)
          })
      }.width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 20, bottom: 20 })
    }
    .title('参数接收页')
    .onReady((context: NavDestinationContext) => {
      const rawParams = context.pathInfo.param as RouterParams
      if (rawParams !== null && rawParams !== undefined) {
        this.receivedName = rawParams.name
      }
    })
  }
}

@Builder
export function RouterParamsEndPageBuilder(): void {
  RouterParamsEndPage()
}
