import { RouteName } from '../../common/constants/RouteName'

@Component
struct LifecyclePageA {
  @State flag: boolean = true;
  pathStack: NavPathStack = new NavPathStack()

  build() {
    NavDestination() {
      Column({ space: 50 }) {
        Text('Page A')
          .fontSize(50)
          .fontWeight(FontWeight.Bold)

        if (this.flag) {
          LifecycleChild()
        }
        Blank()
        Row({ space: 50 }) {
          Button('Child消失')
            .backgroundColor(Color.Orange)
            .onClick(() => {
              this.flag = false;
            })

          Button('Child出现')
            .backgroundColor(Color.Green)
            .onClick(() => {
              this.flag = true;
            })
        }.margin({ bottom: 100 })

        Row({ space: 50 }) {
          Button('下一页(push)')
            .onClick(() => {
              this.pathStack.pushPathByName(RouteName.LIFECYCLE_PAGE_B, null)
            })

          Button('下一页(replace)')
            .onClick(() => {
              this.pathStack.replacePathByName(RouteName.LIFECYCLE_PAGE_B, null)
            })
        }

      }.width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 20, bottom: 20 })
    }
    .title('生命周期 Page A')
    .onReady((context: NavDestinationContext) => {
      this.pathStack = context.pathStack
    })
    .onShown(() => {
      console.log('LifecyclePageA onShown')
    })
    .onHidden(() => {
      console.log('LifecyclePageA onHidden')
    })
    .onBackPressed(() => {
      console.log('LifecyclePageA onBackPressed')
      return false
    })
  }

  aboutToAppear() {
    console.log('LifecyclePageA Parent aboutToAppear')
  }

  aboutToDisappear() {
    console.log('LifecyclePageA Parent aboutToDisappear');
  }
}

@Builder
export function LifecyclePageABuilder(): void {
  LifecyclePageA()
}


@Component
struct LifecycleChild {
  build() {
    Text('Child')
      .fontSize(50)
      .fontWeight(FontWeight.Bold)
  }

  aboutToAppear() {
    console.log('LifecyclePageA Child aboutToAppear')
  }

  aboutToDisappear() {
    console.log('LifecyclePageA Child aboutToDisappear')
  }
}
