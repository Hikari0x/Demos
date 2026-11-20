import { RouteName } from '../common/constants/RouteName'
import { AppTheme } from '../common/theme/AppTheme'
import { DemoMenuItem } from './DemoMenuItem'

export class DemoConfig {
  static readonly MENU_ITEMS: DemoMenuItem[] = [
    new DemoMenuItem('开关灯', RouteName.LIGHT_PAGE, AppTheme.COLOR_PRIMARY),
    new DemoMenuItem('弹球游戏', RouteName.BALL_GAME_PAGE, AppTheme.COLOR_INFO),
    new DemoMenuItem('网络请求（Axios）', RouteName.AXIOS_PAGE, AppTheme.COLOR_SUCCESS),
    new DemoMenuItem('页面生命周期', RouteName.LIFECYCLE_PAGE_A, AppTheme.COLOR_DANGER),
    new DemoMenuItem('路由跳转（push / replace）', RouteName.ROUTER_PUSH_REPLACE_PAGE, AppTheme.COLOR_INFO_GRAY),
    new DemoMenuItem('路由返回（pop）', RouteName.ROUTER_BACK_FROM_PAGE, AppTheme.COLOR_WARNING),
    new DemoMenuItem('路由参数传递', RouteName.ROUTER_PARAMS_START_PAGE, AppTheme.COLOR_PURPLE),
    new DemoMenuItem('AppStorage 状态共享', RouteName.APP_STORAGE_PAGE_ONE, AppTheme.COLOR_TEAL)
  ]
}
