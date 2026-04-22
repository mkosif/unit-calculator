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
    Column({ space: '2vp' }) {
      // Header: [⟲][Category][★] — constrained width for circular safe area
      Row({ space: '4vp' }) {
        Button() {
          Text('⟲')
            .fontSize('12fp')
            .fontColor(Color.Black)
            .textAlign(TextAlign.Center)
        }
        .width('22vp')
        .height('22vp')
        .borderRadius('11vp')
        .backgroundColor('#ffe5d4a1')
        .onClick(this.onHistoryTap)

        Button() {
          Text(this.unitCategory)
            .fontColor(Color.Black)
            .textAlign(TextAlign.Center)
            .maxFontSize('12fp')
            .minFontSize('8fp')
            .textOverflow({ overflow: TextOverflow.Ellipsis })
            .maxLines(1)
        }
        .layoutWeight(1)
        .height('22vp')
        .backgroundColor('#ffa4cba1')
        .onClick(this.onUnitCatClicked)

        Button() {
          Text(this.isFavorite ? '★' : '☆')
            .fontSize('12fp')
            .fontColor(Color.Black)
            .textAlign(TextAlign.Center)
        }
        .width('22vp')
        .height('22vp')
        .borderRadius('11vp')
        .backgroundColor('#ffe5d4a1')
        .onClick(this.onFavoriteTap)
      }
      .width('72%')
      .justifyContent(FlexAlign.SpaceBetween)

      // From row
      Row({ space: '2vp' }) {
        UnitButton({
          unit: this.fromUnit,
          onUnitClicked: this.onFromUnitClicked
        })
        Text(this.fromNumber)
          .textAlign(TextAlign.Start)
          .maxFontSize('16fp')
          .minFontSize('9fp')
          .layoutWeight(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .maxLines(1)
      }
      .width('80%')
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Start)

      // Swap
      Button() {
        Text('⇅')
          .fontSize('12fp')
          .fontColor(Color.Black)
          .textAlign(TextAlign.Center)
      }
      .width('28vp')
      .height('18vp')
      .borderRadius('9vp')
      .backgroundColor('#ff8ab8ca')
      .onClick(this.onSwapUnits)

      // To row
      Row({ space: '2vp' }) {
        UnitButton({
          unit: this.toUnit,
          onUnitClicked: this.onToUnitClicked
        })
        Text(this.toNumber)
          .textAlign(TextAlign.Start)
          .maxFontSize('16fp')
          .minFontSize('9fp')
          .layoutWeight(1)
          .textOverflow({ overflow: TextOverflow.Ellipsis })
          .maxLines(1)
          .onClick(this.onResultTap)
      }
      .width('80%')
      .alignItems(VerticalAlign.Center)
      .justifyContent(FlexAlign.Start)
    }
    .alignItems(HorizontalAlign.Center)
    .justifyContent(FlexAlign.Start)
    .width('100%')
  }
}
