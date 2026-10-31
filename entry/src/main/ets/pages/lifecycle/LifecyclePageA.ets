import router from '@ohos.router';

@Entry
@Component
struct LifecyclePageA {
  @State flag: boolean = true;

  build() {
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
            router.pushUrl({ url: 'pages/lifecycle/LifecyclePageB' })
          })

        Button('下一页(replace)')
          .onClick(() => {
            router.replaceUrl({ url: 'pages/lifecycle/LifecyclePageB' })
          })
      }

    }.width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .padding({ top: 200, bottom: 20 })
  }

  aboutToAppear() {
    console.log('LifecyclePageA Parent aboutToAppear')
  }

  aboutToDisappear() {
    console.log('LifecyclePageA Parent aboutToDisappear');
  }

  onPageShow() {
    console.log('LifecyclePageA onPageShow')
  }

  onPageHide() {
    console.log('LifecyclePageA onPageHide')
  }

  onBackPress() {
    console.log('LifecyclePageA onBackPress')
  }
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