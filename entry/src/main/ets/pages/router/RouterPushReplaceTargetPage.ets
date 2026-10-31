@Entry
@Component
struct RouterPushReplaceTargetPage {
  build() {
    Column({ space: 50 }) {
      Text('RouterPushReplaceTargetPage')
        .fontSize(40)
        .fontWeight(FontWeight.Bold)
      Blank()
    }.width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .padding({ top: 200 })
  }
}