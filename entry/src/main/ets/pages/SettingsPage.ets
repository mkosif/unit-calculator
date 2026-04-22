import { PrefKeys } from '../services/PreferencesService';
import { FeedbackService } from '../services/FeedbackService';

const PRECISION_OPTIONS: number[] = [2, 4, 6];

@Component
export struct SettingsPage {
  @Consume('NavPathStack') pathStack: NavPathStack;
  @StorageLink(PrefKeys.HAPTICS_ENABLED) private hapticsEnabled: boolean = true;
  @StorageLink(PrefKeys.DECIMAL_PRECISION) private decimalPrecision: number = 4;

  private goBack(): void {
    FeedbackService.tapHaptic();
    this.pathStack.pop();
  }

  build() {
    NavDestination() {
      Column() {
        // Header
        Row({ space: '4vp' }) {
          Button() {
            Text('‹')
              .fontSize('18fp')
              .fontColor(Color.Black)
          }
          .width('26vp')
          .height('26vp')
          .borderRadius('13vp')
          .backgroundColor('#ff8ab8ca')
          .onClick(() => this.goBack())

          Text('Settings')
            .fontSize('16fp')
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.Black)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          // Spacer to balance header
          Column()
            .width('26vp')
            .height('26vp')
        }
        .width('100%')
        .padding({ left: '8vp', right: '8vp', top: '6vp', bottom: '6vp' })

        // Haptic feedback toggle
        Row() {
          Text('Haptic Feedback')
            .fontSize('13fp')
            .fontColor(Color.Black)
            .layoutWeight(1)

          Toggle({ type: ToggleType.Switch, isOn: this.hapticsEnabled })
            .width('40vp')
            .height('22vp')
            .selectedColor('#ffa4cba1')
            .onChange((isOn: boolean) => {
              this.hapticsEnabled = isOn;
            })
        }
        .width('100%')
        .padding({ left: '16vp', right: '16vp', top: '10vp', bottom: '10vp' })
        .backgroundColor('#22ffffff')
        .borderRadius('12vp')
        .margin({ left: '8vp', right: '8vp', top: '6vp' })

        // Decimal places selector
        Column({ space: '8vp' }) {
          Text('Decimal Places')
            .fontSize('13fp')
            .fontColor(Color.Black)
            .width('100%')
            .textAlign(TextAlign.Start)

          Row({ space: '10vp' }) {
            ForEach(PRECISION_OPTIONS, (n: number) => {
              Button(`${n}`)
                .fontSize('13fp')
                .width('44vp')
                .height('30vp')
                .borderRadius('15vp')
                .backgroundColor(this.decimalPrecision === n ? '#ffa4cba1' : '#ff8ab8ca')
                .fontColor(Color.Black)
                .onClick(() => {
                  FeedbackService.tapHaptic();
                  this.decimalPrecision = n;
                })
            }, (n: number) => `prec-${n}`)
          }
          .justifyContent(FlexAlign.Center)
        }
        .width('100%')
        .padding({ left: '16vp', right: '16vp', top: '10vp', bottom: '10vp' })
        .backgroundColor('#22ffffff')
        .borderRadius('12vp')
        .margin({ left: '8vp', right: '8vp', top: '6vp' })

        // Preview
        Column({ space: '4vp' }) {
          Text('Preview')
            .fontSize('11fp')
            .fontColor('#ff6e6e6e')
            .width('100%')
            .textAlign(TextAlign.Start)

          Text('1,234.5678 → 1,234.57')
            .fontSize('12fp')
            .fontColor(Color.Black)
            .width('100%')
            .textAlign(TextAlign.Center)
        }
        .width('100%')
        .padding({ left: '16vp', right: '16vp', top: '8vp', bottom: '8vp' })
        .margin({ left: '8vp', right: '8vp', top: '6vp' })
      }
      .width('100%')
      .height('100%')
      .alignItems(HorizontalAlign.Start)
    }
    .hideTitleBar(true)
  }
}
