import { AppTheme } from '../common/theme/AppTheme'
import { DemoCard } from '../common/components/DemoCard'
import { DemoConfig } from '../model/DemoConfig'
import { DemoMenuItem } from '../model/DemoMenuItem'

@Entry
@Component
struct Index {
  pathStack: NavPathStack = new NavPathStack()

  build() {
    Navigation(this.pathStack) {
      Column() {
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
