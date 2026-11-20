@Component
struct RouterBackToPage {
  pathStack: NavPathStack = new NavPathStack()

  build() {
    NavDestination() {
      Column() {
        Row() {
          Image($r('app.media.icon_back'))
            .width(30)
            .height(30)
          Text('返回')
            .fontSize(30)
            .fontWeight(FontWeight.Bold)
        }.alignSelf(ItemAlign.Start)
        .padding(20)
        .onClick(() => {
          this.pathStack.pop()
        })

        Text('RouterBackToPage')
          .fontSize(40)
          .fontWeight(FontWeight.Bold)
          .margin({ top: 40 })
        Blank()
      }.width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .title('返回目标页')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack
    })
  }
}

@Builder
export function RouterBackToPageBuilder(): void {
  RouterBackToPage()
}
