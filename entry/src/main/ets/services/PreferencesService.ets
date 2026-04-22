import { ConversionRecord } from '../models/ConversionRecord';
import { AnyUnit } from '../utils/UnitUtils';

interface SerializedRecord {
  id: string;
  category: string;
  fromUnit: string;
  toUnit: string;
  fromValue: string;
  toValue: string;
  timestamp: number;
}

export class PrefKeys {
  static readonly LAST_CATEGORY = 'lastCategory';
  static readonly LAST_FROM_UNIT = 'lastFromUnit';
  static readonly LAST_TO_UNIT = 'lastToUnit';
  static readonly HISTORY_JSON = 'historyJson';
  static readonly FAVORITES_JSON = 'favoritesJson';
  static readonly HAPTICS_ENABLED = 'hapticsEnabled';
}

const HISTORY_LIMIT = 20;
const FAVORITES_LIMIT = 20;

export class PreferencesService {
  static initPersistentStorage(): void {
    PersistentStorage.persistProp<string>(PrefKeys.LAST_CATEGORY, '');
    PersistentStorage.persistProp<string>(PrefKeys.LAST_FROM_UNIT, '');
    PersistentStorage.persistProp<string>(PrefKeys.LAST_TO_UNIT, '');
    PersistentStorage.persistProp<string>(PrefKeys.HISTORY_JSON, '[]');
    PersistentStorage.persistProp<string>(PrefKeys.FAVORITES_JSON, '[]');
    PersistentStorage.persistProp<boolean>(PrefKeys.HAPTICS_ENABLED, true);
  }

  static saveLastUsed(category: string, fromUnit: AnyUnit, toUnit: AnyUnit): void {
    AppStorage.setOrCreate<string>(PrefKeys.LAST_CATEGORY, category);
    AppStorage.setOrCreate<string>(PrefKeys.LAST_FROM_UNIT, fromUnit);
    AppStorage.setOrCreate<string>(PrefKeys.LAST_TO_UNIT, toUnit);
  }

  static getLastCategory(): string {
    return AppStorage.get<string>(PrefKeys.LAST_CATEGORY) ?? '';
  }

  static getLastFromUnit(): string {
    return AppStorage.get<string>(PrefKeys.LAST_FROM_UNIT) ?? '';
  }

  static getLastToUnit(): string {
    return AppStorage.get<string>(PrefKeys.LAST_TO_UNIT) ?? '';
  }

  static isHapticsEnabled(): boolean {
    return AppStorage.get<boolean>(PrefKeys.HAPTICS_ENABLED) ?? true;
  }

  static setHapticsEnabled(value: boolean): void {
    AppStorage.setOrCreate<boolean>(PrefKeys.HAPTICS_ENABLED, value);
  }

  static loadHistory(): ConversionRecord[] {
    return PreferencesService.parseList(AppStorage.get<string>(PrefKeys.HISTORY_JSON));
  }

  static addHistory(record: ConversionRecord): void {
    const list = PreferencesService.loadHistory();
    list.unshift(record);
    const trimmed = list.slice(0, HISTORY_LIMIT);
    PreferencesService.persistList(PrefKeys.HISTORY_JSON, trimmed);
  }

  static clearHistory(): void {
    PreferencesService.persistList(PrefKeys.HISTORY_JSON, []);
  }

  static loadFavorites(): ConversionRecord[] {
    return PreferencesService.parseList(AppStorage.get<string>(PrefKeys.FAVORITES_JSON));
  }

  static addFavorite(record: ConversionRecord): boolean {
    const list = PreferencesService.loadFavorites();
    if (list.some((r) => r.key() === record.key())) {
      return false;
    }
    if (list.length >= FAVORITES_LIMIT) {
      return false;
    }
    list.unshift(record);
    PreferencesService.persistList(PrefKeys.FAVORITES_JSON, list);
    return true;
  }

  static removeFavorite(key: string): void {
    const list = PreferencesService.loadFavorites();
    const filtered = list.filter((r) => r.key() !== key);
    PreferencesService.persistList(PrefKeys.FAVORITES_JSON, filtered);
  }

  static isFavorite(key: string): boolean {
    return PreferencesService.loadFavorites().some((r) => r.key() === key);
  }

  private static parseList(raw: string | undefined): ConversionRecord[] {
    if (!raw) {
      return [];
    }
    try {
      const parsed = JSON.parse(raw) as SerializedRecord[];
      if (!Array.isArray(parsed)) {
        return [];
      }
      return parsed.map((plain: SerializedRecord) => PreferencesService.hydrate(plain));
    } catch (_e) {
      return [];
    }
  }

  private static hydrate(plain: SerializedRecord): ConversionRecord {
    const rec = new ConversionRecord(
      plain.category,
      plain.fromUnit as AnyUnit,
      plain.toUnit as AnyUnit,
      plain.fromValue,
      plain.toValue
    );
    rec.id = plain.id;
    rec.timestamp = plain.timestamp;
    return rec;
  }

  private static persistList(key: string, list: ConversionRecord[]): void {
    AppStorage.setOrCreate<string>(key, JSON.stringify(list));
  }
}
