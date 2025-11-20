import { window } from "@kit.ArkUI";
import { hilog } from "@kit.PerformanceAnalysisKit";

@ObservedV2
export abstract class ObservedWindow {
  @Trace static windowWidth: number = 0
  @Trace static windowHeight: number = 0
  @Trace static screenWidth: number = 0
  @Trace static screenHeight: number = 0

  static fromWindowStage(windowStage: window.WindowStage) {
    windowStage.getMainWindow((err, win) => {
      if (err.code) {
        hilog.error(0x0000, 'YesPlayNext', '❌ Failed to get main window. Cause: %{public}s', JSON.stringify(err) ?? '');
        return
      }
      win.on('windowSizeChange', () => {
        const rect = win.getWindowProperties().windowRect
        ObservedWindow.windowWidth = rect.width
        ObservedWindow.windowHeight = rect.height
      })
      hilog.info(0x0000, 'YesPlayNext', '🏅 Succeeded to start listening windowSizeChange event.')
    })
  }
}
