@Component
struct RouterPushReplacePage {
  pathStack: NavPathStack = new NavPathStack()

  build() {
    NavDestination() {
      Column({ space: 50 }) {
        Text('RouterPushReplacePage')
          .fontSize(40)
          .fontWeight(FontWeight.Bold)
        Blank()
        Row({ space: 50 }) {
          Button('push')
            .onClick(() => {
              this.pathStack.pushPathByName('RouterPushReplaceTargetPage', null)
            })
          Button('replace')
            .onClick(() => {
              this.pathStack.replacePathByName('RouterPushReplaceTargetPage', null)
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
    .title('路由跳转（push / replace）')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack
    })
  }
}

@Builder
export function RouterPushReplacePageBuilder(): void {
  RouterPushReplacePage()
}
