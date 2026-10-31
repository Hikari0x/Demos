import router from '@ohos.router'
@Entry
@Component
struct RouterPushReplacePage {
  build() {
    Column({ space: 50 }) {
      Text('RouterPushReplacePage')
        .fontSize(40)
        .fontWeight(FontWeight.Bold)
      Blank()
      Row({ space: 50 }) {
        Button('push')
          .onClick(() => {
            //todo:pushUrl
            router.pushUrl({url:'pages/router/RouterPushReplaceTargetPage'})
          })
        Button('replace')
          .onClick(() => {
            //todo:replaceUrl
            router.replaceUrl({url:'pages/router/RouterPushReplaceTargetPage'})
          })
      }
    }.width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .padding({
      top: 200,
      bottom: 200
    })
  }
}