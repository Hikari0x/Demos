import { RouteName } from '../../common/constants/RouteName'

interface RouterPushParams {
  id: number
  name: string
  age: string
}

@Component
struct RouterParamsStartPage {
  pathStack: NavPathStack = new NavPathStack()

  build() {
    NavDestination() {
      Column({ space: 50 }) {
        Text('RouterParamsStartPage')
          .fontSize(40)
          .fontWeight(FontWeight.Bold)
        Blank()
        Row({ space: 50 }) {
          Button('push 携带参数')
            .onClick(() => {
              const params: RouterPushParams = {
                id: 10,
                name: 'zhangsan',
                age: '20'
              }
              this.pathStack.pushPathByName(RouteName.ROUTER_PARAMS_END_PAGE, params)
            })
        }
      }.width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .padding({
        top: 20,
        bottom: 20
      })
    }
    .title('路由参数传递')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack
    })
  }
}

@Builder
export function RouterParamsStartPageBuilder(): void {
  RouterParamsStartPage()
}
