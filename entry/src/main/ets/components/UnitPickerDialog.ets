@CustomDialog
export struct UnitPickerDialog {
  controller: CustomDialogController;
  @Prop title: string;
  @Prop @Watch('resetSelection') range: string[];
  @Prop @Watch('resetSelection') selectedIndex: number;
  onConfirm: (index: number, value: string) => void = () => {
  };
  @State private currentIdx: number = 0;
  @State private currentValue: string = '';

  aboutToAppear(): void {
    this.resetSelection();
  }

  resetSelection(_prop?: string): void {
    this.currentIdx = this.selectedIndex;
    this.currentValue = this.range[this.selectedIndex] ?? this.range[0] ?? '';
  }

  build() {
    Column({ space: '6vp' }) {
      Text(this.title)
        .fontSize('14fp')
        .fontWeight(FontWeight.Bold)
        .fontColor(Color.Black)
        .textAlign(TextAlign.Center)
        .width('100%')

      TextPicker({
        range: this.range,
        selected: this.currentIdx
      })
        .onChange((value: string | string[], index: number | number[]) => {
          this.currentIdx = Array.isArray(index) ? index[0] : index;
          this.currentValue = Array.isArray(value) ? value[0] : value;
        })
        .width('100%')
        .height('120vp')

      Row({ space: '8vp' }) {
        Button() {
          Text('✕')
            .fontSize('14fp')
            .fontColor(Color.Black)
        }
        .layoutWeight(1)
        .height('30vp')
        .backgroundColor('#ffd6ca82')
        .borderRadius('15vp')
        .onClick(() => this.controller.close())

        Button() {
          Text('✓')
            .fontSize('14fp')
            .fontColor(Color.Black)
        }
        .layoutWeight(1)
        .height('30vp')
        .backgroundColor('#ffa4cba1')
        .borderRadius('15vp')
        .onClick(() => {
          this.onConfirm(this.currentIdx, this.currentValue);
          this.controller.close();
        })
      }
      .width('100%')
      .padding({ left: '8vp', right: '8vp' })
    }
    .padding('8vp')
    .width('90%')
    .backgroundColor(Color.White)
    .borderRadius('16vp')
  }
}
