@Component
struct RouterPushReplaceTargetPage {
  build() {
    NavDestination() {
      Column({ space: 50 }) {
        Text('RouterPushReplaceTargetPage')
          .fontSize(40)
          .fontWeight(FontWeight.Bold)
        Blank()
      }.width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 20 })
    }
    .title('跳转目标页')
  }
}

@Builder
export function RouterPushReplaceTargetPageBuilder(): void {
  RouterPushReplaceTargetPage()
}
