@Entry
@Component
struct LifecyclePageB {
  build() {
    Column() {
      Text('Page B')
        .fontSize(50)
        .fontWeight(FontWeight.Bold)
    }.width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
  }

  onPageShow() {
    console.log('LifecyclePageB onPageShow')
  }

  onPageHide() {
    console.log('LifecyclePageB onPageHide')
  }

  onBackPress() {
    console.log('LifecyclePageB onBackPress')
  }

  aboutToDisappear() {
    console.log('LifecyclePageBaboutToDisappear')
  }

  aboutToAppear() {
    console.log('LifecyclePageBaboutToAppear')
  }
}