import { RouteName } from '../common/constants/RouteName'
import { AppTheme } from '../common/theme/AppTheme'
import { DemoMenuItem } from './DemoMenuItem'

export class DemoConfig {
  static readonly MENU_ITEMS: DemoMenuItem[] = [
    new DemoMenuItem('开关灯', RouteName.LIGHT_PAGE, AppTheme.COLOR_PRIMARY),
    new DemoMenuItem('弹球游戏', RouteName.BALL_GAME_PAGE, AppTheme.COLOR_INFO)
  ]
}
