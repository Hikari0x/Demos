import { AppConstants } from '../../common/constants/AppConstants'

@Component
struct AppStoragePageTwo {
  @StorageLink(AppConstants.STORAGE_DEMO_COUNT_KEY) count: number = 0;

  build() {
    NavDestination() {
      Column() {
        Column({ space: 20 }) {
          Text('AppStoragePageTwo(Link)')
            .pageTwoTextStyle()
          Row({ space: 20 }) {
            Text(AppConstants.STORAGE_DEMO_COUNT_KEY)
              .pageTwoTextStyle()
            Counter() {
              Text(this.count.toString())
                .pageTwoTextStyle()
            }
            .onInc(() => this.count++)
            .onDec(() => this.count--)
          }
        }.width('90%')
        .padding(20)
        .backgroundColor('#dae8fc')
        .borderRadius(10)
      }.width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .title('AppStorage 状态共享 Two')
  }
}


@Extend(Text) function pageTwoTextStyle() {
  .fontSize(25)
  .fontWeight(FontWeight.Bold)
}

@Builder
export function AppStoragePageTwoBuilder(): void {
  AppStoragePageTwo()
}
