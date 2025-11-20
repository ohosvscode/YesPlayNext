import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { ObservedWindow } from '../common/ObservedWindow';
import { Logger } from '../common/Logger';
import { ObservedCookie } from '../common/ObservedCookie';
import { preferences } from '@kit.ArkData';

export default class EntryAbility extends UIAbility {
  private static readonly logger = new Logger()

  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    EntryAbility.logger.info('%{public}s', '🌞 Ability onCreate');
  }

  onDestroy(): void {
    EntryAbility.logger.info('%{public}s', '⏏️ Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    // Main window is created, set main page for this ability
    EntryAbility.logger.info('%{public}s', '🌞 Ability onWindowStageCreate');
    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) return EntryAbility.logger.error('❌ Failed to load the content. Cause: %{public}s', JSON.stringify(err) ?? '');
      EntryAbility.logger.info('🏅 Succeeded in loading the content.');
    });
    const preference = preferences.getPreferencesSync(this.context, { name: ObservedCookie.getCookieStorageName() })
    ObservedCookie.getInstance(preference)
    ObservedWindow.fromWindowStage(windowStage)
  }

  onWindowStageDestroy(): void {
    // Main window is destroyed, release UI related resources
    EntryAbility.logger.info('%{public}s', '⏏️ Ability onWindowStageDestroy');
  }

  onForeground(): void {
    // Ability has brought to foreground
    EntryAbility.logger.info('%{public}s', '🌞 Ability onForeground');
  }

  onBackground(): void {
    // Ability has back to background
    EntryAbility.logger.info('%{public}s', '⏏️ Ability onBackground');
  }
}
