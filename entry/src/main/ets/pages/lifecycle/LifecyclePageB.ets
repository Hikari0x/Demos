@Component
struct LifecyclePageB {
  build() {
    NavDestination() {
      Column() {
        Text('Page B')
          .fontSize(50)
          .fontWeight(FontWeight.Bold)
      }.width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .title('生命周期 Page B')
    .onShown(() => {
      console.log('LifecyclePageB onShown')
    })
    .onHidden(() => {
      console.log('LifecyclePageB onHidden')
    })
    .onBackPressed(() => {
      console.log('LifecyclePageB onBackPressed')
      return false
    })
  }

  aboutToDisappear() {
    console.log('LifecyclePageBaboutToDisappear')
  }

  aboutToAppear() {
    console.log('LifecyclePageBaboutToAppear')
  }
}

@Builder
export function LifecyclePageBBuilder(): void {
  LifecyclePageB()
}
