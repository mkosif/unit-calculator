import { AnyUnit } from '../utils/UnitUtils';
import { LengthUnit } from '../utils/UnitEnums';
import { ConversionService } from '../services/ConversionService';
import { PreferencesService, PrefKeys, CatLastUsedResult } from '../services/PreferencesService';
import { FeedbackService } from '../services/FeedbackService';
import { ConversionRecord } from '../models/ConversionRecord';
import { CalcResultComponent } from './CalcResultComponent';
import { CalcButton } from './CalcButton';
import { UnitPickerDialog } from './UnitPickerDialog';

interface KeyDef {
  label: string;
  color?: ResourceColor;
}

interface PrefillData {
  category: string;
  fromUnit: string;
  toUnit: string;
  fromValue: string;
}

const KEYPAD_ROWS: KeyDef[][] = [
  [{ label: '7' }, { label: '8' }, { label: '9' }, { label: 'C', color: '#ffd6ca82' }],
  [{ label: '4' }, { label: '5' }, { label: '6' }, { label: '⌫', color: '#ffe5d4a1' }],
  [{ label: '1' }, { label: '2' }, { label: '3' }, { label: '.' }],
  [{ label: '0' }]
];

@Component
export struct CalculatorComponent {
  @Consume('NavPathStack') pathStack: NavPathStack;
  @State private fromNumber: string = '0';
  @State private toNumber: string = '0';
  @State private fromUnit: AnyUnit = LengthUnit.CENTIMETER;
  @State private toUnit: AnyUnit = LengthUnit.METER;
  @State private unitCategory: string = ConversionService.getCategories()[0];
  @State private favorite: boolean = false;
  @State private pickerTitle: string = '';
  @State private pickerRange: string[] = [];
  @State private pickerSelected: number = 0;
  @StorageLink(PrefKeys.FAVORITES_JSON) @Watch('refreshFavoriteFlag') private favoritesJson: string = '[]';
  @StorageLink(PrefKeys.PREFILL_RECORD) @Watch('onPrefillChanged') private prefillJson: string = '';
  @StorageLink(PrefKeys.DECIMAL_PRECISION) @Watch('onPrecisionChanged') private decimalPrecision: number = 4;
  private unitCategories: string[] = ConversionService.getCategories();
  private pickerOnConfirm: (index: number, value: string) => void = () => {
  };
  private pickerController: CustomDialogController = new CustomDialogController({
    builder: UnitPickerDialog({
      title: this.pickerTitle,
      range: this.pickerRange,
      selectedIndex: this.pickerSelected,
      onConfirm: (index: number, value: string) => this.pickerOnConfirm(index, value)
    }),
    alignment: DialogAlignment.Center,
    customStyle: true,
    autoCancel: true
  });

  aboutToAppear(): void {
    this.restoreLastUsed();
    this.refreshFavoriteFlag();
  }

  private restoreLastUsed(): void {
    const savedCategory = PreferencesService.getLastCategory();
    const savedFrom = PreferencesService.getLastFromUnit() as AnyUnit;
    const savedTo = PreferencesService.getLastToUnit() as AnyUnit;

    if (!savedCategory || !this.unitCategories.includes(savedCategory)) {
      return;
    }
    const units = ConversionService.getUnitsForCategory(savedCategory);
    if (!units.includes(savedFrom) || !units.includes(savedTo)) {
      return;
    }
    this.unitCategory = savedCategory;
    this.fromUnit = savedFrom;
    this.toUnit = savedTo;
    this.recompute();
  }

  refreshFavoriteFlag(_propName?: string): void {
    const key = `${this.unitCategory}|${this.fromUnit}|${this.toUnit}`;
    this.favorite = PreferencesService.isFavorite(key);
  }

  onPrefillChanged(_propName?: string): void {
    if (!this.prefillJson) {
      return;
    }
    try {
      const data = JSON.parse(this.prefillJson) as PrefillData;
      if (!data || !data.category) {
        return;
      }
      if (!this.unitCategories.includes(data.category)) {
        return;
      }
      const units = ConversionService.getUnitsForCategory(data.category) as string[];
      if (!units.includes(data.fromUnit) || !units.includes(data.toUnit)) {
        return;
      }
      this.unitCategory = data.category;
      this.fromUnit = data.fromUnit as AnyUnit;
      this.toUnit = data.toUnit as AnyUnit;
      this.fromNumber = data.fromValue;
      this.recompute();
      this.refreshFavoriteFlag();
    } catch (_e) {
      // ignore malformed payload
    }
    PreferencesService.clearPrefillRecord();
  }

  onPrecisionChanged(_propName?: string): void {
    this.recompute();
  }

  private recompute(): void {
    const value = Number(this.fromNumber);
    if (!isFinite(value)) {
      this.toNumber = '—';
      return;
    }
    const result = ConversionService.convert(value, this.fromUnit, this.toUnit);
    this.toNumber = ConversionService.formatResult(result);
  }

  private commitHistory(): void {
    if (this.fromNumber === '0' || this.fromNumber === '0.' || this.toNumber === '—') {
      return;
    }
    const record = new ConversionRecord(
      this.unitCategory,
      this.fromUnit,
      this.toUnit,
      this.fromNumber,
      this.toNumber
    );
    PreferencesService.addHistory(record);
  }

  private persistLastUsed(): void {
    PreferencesService.saveLastUsed(this.unitCategory, this.fromUnit, this.toUnit);
    PreferencesService.saveLastUsedForCategory(this.unitCategory, this.fromUnit, this.toUnit);
  }

  updateFromNumber(newNum: string): void {
    FeedbackService.tapHaptic();
    if (newNum === 'C') {
      this.commitHistory();
      this.fromNumber = '0';
      this.toNumber = '0';
      return;
    }
    if (newNum === '⌫') {
      if (this.fromNumber.length <= 1) {
        this.fromNumber = '0';
      } else {
        this.fromNumber = this.fromNumber.slice(0, -1);
      }
      this.recompute();
      return;
    }
    if (newNum === '.') {
      if (this.fromNumber.includes('.')) {
        return;
      }
      this.fromNumber = this.fromNumber === '' ? '0.' : `${this.fromNumber}.`;
      this.recompute();
      return;
    }
    if (this.fromNumber === '0') {
      this.fromNumber = newNum;
    } else if (this.fromNumber.length >= 12) {
      return;
    } else {
      this.fromNumber = `${this.fromNumber}${newNum}`;
    }
    this.recompute();
  }

  private onCategoryChange(newCategory: string): void {
    if (newCategory === this.unitCategory) {
      return;
    }
    this.commitHistory();
    this.unitCategory = newCategory;
    // Restore per-category last-used or fall back to defaults
    const saved: CatLastUsedResult | undefined = PreferencesService.getLastUsedForCategory(newCategory);
    const units = ConversionService.getUnitsForCategory(newCategory) as string[];
    if (saved && units.includes(saved.from) && units.includes(saved.to)) {
      this.fromUnit = saved.from as AnyUnit;
      this.toUnit = saved.to as AnyUnit;
    } else {
      const defaults = ConversionService.getDefaultsForCategory(newCategory);
      this.fromUnit = defaults[0];
      this.toUnit = defaults[1];
    }
    this.persistLastUsed();
    this.refreshFavoriteFlag();
    this.recompute();
  }

  private onFromUnitChange(newUnit: AnyUnit): void {
    this.commitHistory();
    if (newUnit === this.toUnit) {
      this.toUnit = this.fromUnit;
    }
    this.fromUnit = newUnit;
    this.persistLastUsed();
    this.refreshFavoriteFlag();
    this.recompute();
  }

  private onToUnitChange(newUnit: AnyUnit): void {
    this.commitHistory();
    if (newUnit === this.fromUnit) {
      this.fromUnit = this.toUnit;
    }
    this.toUnit = newUnit;
    this.persistLastUsed();
    this.refreshFavoriteFlag();
    this.recompute();
  }

  private swapUnits(): void {
    FeedbackService.tapHaptic();
    this.commitHistory();
    const prevFrom = this.fromUnit;
    this.fromUnit = this.toUnit;
    this.toUnit = prevFrom;
    this.persistLastUsed();
    this.refreshFavoriteFlag();
    this.recompute();
  }

  private copyResult(): void {
    FeedbackService.copyToClipboard(this.toNumber);
  }

  private toggleFavorite(): void {
    FeedbackService.tapHaptic();
    const record = new ConversionRecord(
      this.unitCategory,
      this.fromUnit,
      this.toUnit,
      this.fromNumber,
      this.toNumber
    );
    if (this.favorite) {
      PreferencesService.removeFavorite(record.key());
    } else {
      PreferencesService.addFavorite(record);
    }
    this.refreshFavoriteFlag();
  }

  private openHistory(): void {
    FeedbackService.tapHaptic();
    this.pathStack.pushPathByName('HistoryPage', null);
  }

  private selectedUnitIndex(unit: AnyUnit): number {
    const units = ConversionService.getUnitsForCategory(this.unitCategory);
    const idx = units.indexOf(unit);
    return idx < 0 ? 0 : idx;
  }

  private openPicker(title: string, range: string[], selected: number,
    onConfirm: (index: number, value: string) => void): void {
    FeedbackService.tapHaptic();
    this.pickerTitle = title;
    this.pickerRange = range;
    this.pickerSelected = selected;
    this.pickerOnConfirm = onConfirm;
    this.pickerController.open();
  }

  private openCategoryPicker(): void {
    this.openPicker(
      'Category',
      this.unitCategories,
      this.unitCategories.indexOf(this.unitCategory),
      (index: number, value: string) => this.onCategoryChange(value)
    );
  }

  private openFromUnitPicker(): void {
    const units = ConversionService.getUnitsForCategory(this.unitCategory) as string[];
    this.openPicker(
      'From',
      units,
      this.selectedUnitIndex(this.fromUnit),
      (index: number, value: string) => this.onFromUnitChange(value as AnyUnit)
    );
  }

  private openToUnitPicker(): void {
    const units = ConversionService.getUnitsForCategory(this.unitCategory) as string[];
    this.openPicker(
      'To',
      units,
      this.selectedUnitIndex(this.toUnit),
      (index: number, value: string) => this.onToUnitChange(value as AnyUnit)
    );
  }

  build() {
    Column() {
      CalcResultComponent({
        fromNumber: this.fromNumber,
        toNumber: this.toNumber,
        fromUnit: this.fromUnit,
        toUnit: this.toUnit,
        unitCategory: this.unitCategory,
        isFavorite: this.favorite,
        onUnitCatClicked: () => this.openCategoryPicker(),
        onFromUnitClicked: () => this.openFromUnitPicker(),
        onToUnitClicked: () => this.openToUnitPicker(),
        onSwapUnits: () => this.swapUnits(),
        onResultTap: () => this.copyResult(),
        onHistoryTap: () => this.openHistory(),
        onFavoriteTap: () => this.toggleFavorite()
      })

      Column({ space: '3vp' }) {
        ForEach(KEYPAD_ROWS, (row: KeyDef[]) => {
          Row({ space: '3vp' }) {
            ForEach(row, (key: KeyDef) => {
              CalcButton({
                text: key.label,
                color: key.color,
                onBtnClick: () => this.updateFromNumber(key.label)
              })
                .layoutWeight(1)
            }, (key: KeyDef) => key.label)
          }
          .justifyContent(FlexAlign.Center)
          .width('100%')
        }, (row: KeyDef[]) => row.map((k: KeyDef) => k.label).join('-'))
      }
      .margin({ top: '2vp' })
      .width('78%')
    }
    .width('100%')
    .padding({ bottom: '4vp' })
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }
}
