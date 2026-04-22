import { ConversionRecord } from '../models/ConversionRecord';
import { PreferencesService, PrefKeys } from '../services/PreferencesService';
import { FeedbackService } from '../services/FeedbackService';
import { RecordListItem } from '../components/RecordListItem';

@Component
export struct FavoritesPage {
  @Consume('NavPathStack') pathStack: NavPathStack;
  @StorageLink(PrefKeys.FAVORITES_JSON) private favoritesJson: string = '[]';
  @State private records: ConversionRecord[] = [];

  aboutToAppear(): void {
    this.reload();
  }

  private reload(): void {
    this.records = PreferencesService.loadFavorites();
  }

  private onItemTap(record: ConversionRecord): void {
    FeedbackService.tapHaptic();
    PreferencesService.setPrefillRecord(record);
    this.pathStack.pop();
  }

  private onRemove(record: ConversionRecord): void {
    FeedbackService.tapHaptic();
    PreferencesService.removeFavorite(record.key());
    this.reload();
  }

  private goBack(): void {
    this.pathStack.pop();
  }

  build() {
    NavDestination() {
      Column() {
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

          Text('Favorites')
            .fontSize('16fp')
            .fontWeight(FontWeight.Bold)
            .fontColor(Color.Black)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Button() {
            Text('⟲')
              .fontSize('14fp')
              .fontColor(Color.Black)
          }
          .width('26vp')
          .height('26vp')
          .borderRadius('13vp')
          .backgroundColor('#ffe5d4a1')
          .onClick(() => {
            FeedbackService.tapHaptic();
            this.pathStack.replacePathByName('HistoryPage', null);
          })
        }
        .width('100%')
        .padding({ left: '8vp', right: '8vp', top: '6vp', bottom: '6vp' })

        if (this.records.length === 0) {
          Column() {
            Text('No favorites yet')
              .fontSize('12fp')
              .fontColor('#ff6e6e6e')
          }
          .layoutWeight(1)
          .width('100%')
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          List({ space: '6vp' }) {
            ForEach(this.records, (record: ConversionRecord) => {
              ListItem() {
                RecordListItem({
                  record: record,
                  trailingIcon: '✕',
                  onItemTap: () => this.onItemTap(record),
                  onTrailingTap: () => this.onRemove(record)
                })
              }
            }, (record: ConversionRecord) => record.id)
          }
          .layoutWeight(1)
          .width('100%')
          .padding({ left: '8vp', right: '8vp', bottom: '8vp' })
          .scrollBar(BarState.Off)
        }
      }
      .width('100%')
      .height('100%')
    }
    .hideTitleBar(true)
  }
}
