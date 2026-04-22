import { vibrator } from '@kit.SensorServiceKit';
import { pasteboard } from '@kit.BasicServicesKit';
import { PreferencesService } from './PreferencesService';

export class FeedbackService {
  static tapHaptic(): void {
    if (!PreferencesService.isHapticsEnabled()) {
      return;
    }
    try {
      vibrator.startVibration(
        { type: 'preset', effectId: 'haptic.clock.timer', count: 1, intensity: 60 },
        { usage: 'touch' }
      ).catch((_e: Error) => {});
    } catch (_e) {
    }
  }

  static successHaptic(): void {
    if (!PreferencesService.isHapticsEnabled()) {
      return;
    }
    try {
      vibrator.startVibration(
        { type: 'preset', effectId: 'haptic.notice.success', count: 1, intensity: 100 },
        { usage: 'notification' }
      ).catch((_e: Error) => {});
    } catch (_e) {
    }
  }

  static async copyToClipboard(text: string): Promise<boolean> {
    try {
      const data = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, text);
      const sys = pasteboard.getSystemPasteboard();
      await sys.setData(data);
      FeedbackService.successHaptic();
      return true;
    } catch (_e) {
      return false;
    }
  }
}
