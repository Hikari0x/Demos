import { AppConstants } from '../common/constants/AppConstants'
import { AppTheme } from '../common/theme/AppTheme'
import { DemoCard } from '../common/components/DemoCard'
import { DemoConfig } from '../model/DemoConfig'
import { DemoMenuItem } from '../model/DemoMenuItem'

PersistentStorage.PersistProp(AppConstants.PERSIST_COUNT_KEY, 0)

@Entry
@Component
struct Index {
  @StorageLink(AppConstants.PERSIST_COUNT_KEY) count: number = 0
  pathStack: NavPathStack = new NavPathStack()

  build() {
    Navigation(this.pathStack) {
      Column() {
        Row({ space: 8 }) {
          Text('持久化计数')
            .fontSize(AppTheme.FONT_SM)
            .fontColor(AppTheme.TEXT_SECONDARY)
          Text(`${this.count}`)
            .fontSize(AppTheme.FONT_LG)
            .fontWeight(FontWeight.Bold)
            .fontColor(AppTheme.COLOR_PRIMARY)
            .onClick(() => {
              this.count++
            })
          Text('点击数字 +1，重启应用后保留')
            .fontSize(AppTheme.FONT_XS)
            .fontColor(AppTheme.TEXT_TERTIARY)
        }
        .width('90%')
        .margin({ top: 12, bottom: 4 })

        List({ space: AppTheme.SPACE_LIST }) {
          ForEach(DemoConfig.MENU_ITEMS, (item: DemoMenuItem) => {
            ListItem() {
              DemoCard({
                itemName: item.itemName,
                routeName: item.routeName,
                itemColor: item.itemColor,
                onItemClick: () => {
                  this.pathStack.pushPathByName(item.routeName, null)
                }
              })
            }
          }, (item: DemoMenuItem) => item.routeName)
        }
        .layoutWeight(1)
        .width('100%')
        .padding({ left: AppTheme.PADDING_PAGE, right: AppTheme.PADDING_PAGE, bottom: 12 })
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
      .backgroundColor(AppTheme.BG_PAGE)
    }
    .title('HarmonyOS Demos')
    .mode(NavigationMode.Stack)
  }
}
