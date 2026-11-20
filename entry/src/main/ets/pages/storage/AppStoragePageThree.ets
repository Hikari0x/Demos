import { AppConstants } from '../../common/constants/AppConstants'

@Component
struct AppStoragePageThree {
  @StorageProp(AppConstants.STORAGE_DEMO_COUNT_KEY) count: number = 0;

  build() {
    NavDestination() {
      Column() {
        Column({ space: 20 }) {
          Text('AppStoragePageThree(Prop)')
            .pageThreeTextStyle()
          Row({ space: 20 }) {
            Text(AppConstants.STORAGE_DEMO_COUNT_KEY)
              .pageThreeTextStyle()
            Counter() {
              Text(this.count.toString())
                .pageThreeTextStyle()
            }
            .onInc(() => this.count++)
            .onDec(() => this.count--)
          }
        }.width('90%')
        .padding(20)
        .backgroundColor('#d5e8d4')
        .borderRadius(10)
      }.width('100%')
      .height('100%')
      .justifyContent(FlexAlign.Center)
    }
    .title('AppStorage 状态共享 Three')
  }
}


@Extend(Text) function pageThreeTextStyle() {
  .fontSize(25)
  .fontWeight(FontWeight.Bold)
}

@Builder
export function AppStoragePageThreeBuilder(): void {
  AppStoragePageThree()
}
