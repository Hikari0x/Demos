import router from '@ohos.router'

@Entry
@Component
struct RouterBackFromPage {
  build() {
    Column({ space: 50 }) {
      Text('RouterBackFromPage')
        .fontSize(40)
        .fontWeight(FontWeight.Bold)
      Blank()
      Row({ space: 50 }) {
        Button('push')
          .onClick(() => {
            router.pushUrl({ url: 'pages/router/RouterBackToPage' })
          })
        Button('replace')
          .onClick(() => {
            router.replaceUrl({ url: 'pages/router/RouterBackToPage' })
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