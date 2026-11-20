import { RouteName } from '../../common/constants/RouteName'

@Component
struct RouterBackFromPage {
  pathStack: NavPathStack = new NavPathStack()

  build() {
    NavDestination() {
      Column({ space: 50 }) {
        Text('RouterBackFromPage')
          .fontSize(40)
          .fontWeight(FontWeight.Bold)
        Blank()
        Row({ space: 50 }) {
          Button('push')
            .onClick(() => {
              this.pathStack.pushPathByName(RouteName.ROUTER_BACK_TO_PAGE, null)
            })
          Button('replace')
            .onClick(() => {
              this.pathStack.replacePathByName(RouteName.ROUTER_BACK_TO_PAGE, null)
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
    .title('路由返回（pop）')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack
    })
  }
}

@Builder
export function RouterBackFromPageBuilder(): void {
  RouterBackFromPage()
}
