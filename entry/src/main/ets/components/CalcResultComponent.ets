import { AnyUnit } from '../utils/UnitUtils';
import { UnitButton } from './UnitButton';

@Component
export struct CalcResultComponent {
  @Prop fromNumber: string;
  @Prop toNumber: string;
  @Prop isFavorite: boolean;
  @Link fromUnit: AnyUnit;
  @Link toUnit: AnyUnit;
  @Link unitCategory: string;
  onUnitCatClicked: () => void = () => {
  };
  onFromUnitClicked: () => void = () => {
  };
  onToUnitClicked: () => void = () => {
  };
  onSwapUnits: () => void = () => {
  };
  onResultTap: () => void = () => {
  };
  onHistoryTap: () => void = () => {
  };
  onFavoriteTap: () => void = () => {
  };

  build() {
    Column({ space: '4vp' }) {
      Row({ space: '4vp' }) {
        Button() {
          Text('⟲')
            .fontSize('16fp')
            .fontColor(Color.Black)
            .textAlign(TextAlign.Center)
        }
        .width('26vp')
        .height('26vp')
        .borderRadius('13vp')
        .backgroundColor('#ffe5d4a1')
        .onClick(this.onHistoryTap)
        .clickEffect({ level: ClickEffectLevel.HEAVY, scale: 0.9 })

        Button() {
          Text(this.unitCategory)
            .fontColor(Color.Black)
            .textAlign(TextAlign.Center)
            .maxFontSize('18fp')
            .minFontSize('8fp')
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .maxLines(1)
        }
        .layoutWeight(1)
        .height('26vp')
        .backgroundColor('#ffa4cba1')
        .onClick(this.onUnitCatClicked)
        .clickEffect({ level: ClickEffectLevel.HEAVY, scale: 0.95 })

        Button() {
          Text(this.isFavorite ? '★' : '☆')
            .fontSize('16fp')
            .fontColor(Color.Black)
            .textAlign(TextAlign.Center)
        }
        .width('26vp')
        .height('26vp')
        .borderRadius('13vp')
        .backgroundColor('#ffe5d4a1')
        .onClick(this.onFavoriteTap)
        .clickEffect({ level: ClickEffectLevel.HEAVY, scale: 0.9 })
      }
      .width('100%')
      .padding({ left: '8vp', right: '8vp' })
      .justifyContent(FlexAlign.SpaceBetween)

      Row({ space: '2vp' }) {
        UnitButton({
          unit: this.fromUnit,
          onUnitClicked: this.onFromUnitClicked
        })
        Text(this.fromNumber)
          .textAlign(TextAlign.Start)
          .maxFontSize('20fp')
          .minFontSize('10fp')
          .layoutWeight(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .maxLines(1)
      }
      .padding({ left: '24vp', right: '24vp' })
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Start)

      Row() {
        Button() {
          Text('⇅')
            .fontSize('14fp')
            .fontColor(Color.Black)
            .textAlign(TextAlign.Center)
        }
        .width('26vp')
        .height('20vp')
        .borderRadius('10vp')
        .backgroundColor('#ff8ab8ca')
        .onClick(this.onSwapUnits)
        .clickEffect({ level: ClickEffectLevel.HEAVY, scale: 0.9 })
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)

      Row({ space: '2vp' }) {
        UnitButton({
          unit: this.toUnit,
          onUnitClicked: this.onToUnitClicked
        })
        Text(this.toNumber)
          .textAlign(TextAlign.Start)
          .maxFontSize('20fp')
          .minFontSize('10fp')
          .layoutWeight(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .maxLines(1)
          .onClick(this.onResultTap)
      }
      .padding({ left: '24vp', right: '24vp' })
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Start)
    }
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Start)
    .width('100%')
  }
}
