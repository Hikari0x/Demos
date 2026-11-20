PersistentStorage.PersistProp('count', 0);

class DemoMenuItem {
  readonly itemName: string
  readonly routeName: string
  readonly itemColor: string

  constructor(itemName: string, routeName: string, itemColor: string) {
    this.itemName = itemName
    this.routeName = routeName
    this.itemColor = itemColor
  }
}

const MENU_ITEMS: DemoMenuItem[] = [
  new DemoMenuItem('开关灯', 'LightPage', '#FF9500'),
  new DemoMenuItem('弹球游戏', 'BallGamePage', '#409EFF'),
  new DemoMenuItem('网络请求（Axios）', 'AxiosPage', '#67C23A'),
  new DemoMenuItem('页面生命周期', 'LifecyclePageA', '#F56C6C'),
  new DemoMenuItem('路由跳转（push / replace）', 'RouterPushReplacePage', '#909399'),
  new DemoMenuItem('路由返回（pop）', 'RouterBackFromPage', '#E6A23C'),
  new DemoMenuItem('路由参数传递', 'RouterParamsStartPage', '#9B59B6'),
  new DemoMenuItem('AppStorage 状态共享', 'AppStoragePageOne', '#00B894')
]

@Entry
@Component
struct Index {
  @StorageLink('count') count: number = 0
  pathStack: NavPathStack = new NavPathStack()

  build() {
    Navigation(this.pathStack) {
      Column() {
        // 应用退出时会保存当前结果。重新启动后，会显示上一次的保存结果
        Row({ space: 8 }) {
          Text('持久化计数')
            .fontSize(14)
            .fontColor('#6B7280')
          Text(`${this.count}`)
            .fontSize(18)
            .fontWeight(FontWeight.Bold)
            .fontColor('#FF9500')
            .onClick(() => {
              this.count++
            })
          Text('点击数字 +1，重启应用后保留')
            .fontSize(12)
            .fontColor('#9CA3AF')
        }
        .width('90%')
        .margin({ top: 12, bottom: 4 })

        List({ space: 10 }) {
          ForEach(MENU_ITEMS, (item: DemoMenuItem) => {
            ListItem() {
              Row({ space: 12 }) {
                Circle()
                  .width(10)
                  .height(10)
                  .fill(item.itemColor)

                Column({ space: 2 }) {
                  Text(item.itemName)
                    .fontSize(16)
                    .fontWeight(FontWeight.Medium)
                    .fontColor('#1F2937')
                  Text(item.routeName)
                    .fontSize(12)
                    .fontColor('#9CA3AF')
                }
                .alignItems(HorizontalAlign.Start)
                .layoutWeight(1)

                Text('›')
                  .fontSize(20)
                  .fontColor('#C0C4CC')
              }
              .width('100%')
              .padding(16)
              .backgroundColor(Color.White)
              .borderRadius(12)
              .onClick(() => {
                this.pathStack.pushPathByName(item.routeName, null)
              })
            }
          }, (item: DemoMenuItem) => item.routeName)
        }
        .layoutWeight(1)
        .width('100%')
        .padding({ left: 16, right: 16, bottom: 12 })
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .backgroundColor('#F5F6F8')
    }
    .title('HarmonyOS Demos')
    .mode(NavigationMode.Stack)
  }
}
