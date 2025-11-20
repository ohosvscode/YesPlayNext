import { Context } from "@kit.AbilityKit";
import { window } from "@kit.ArkUI";
import { pointer } from "@kit.InputKit";
import { typeAssert } from "./TypeAssert";

export async function triggerHover(context: Context | undefined, isHover: boolean): Promise<boolean> {
  try {
    const win = await window.getLastWindow(context)
    typeAssert<window.Window>(win)
    let windowId = win.getWindowProperties().id;
    if (windowId < 0) {
      console.log(`[OnHover] Invalid windowId`);
      return false;
    }
    try {
      pointer.setPointerStyleSync(windowId, isHover ? pointer.PointerStyle.HAND_POINTING : pointer.PointerStyle.DEFAULT);
      return true
    } catch (error) {
      console.error(`[OnHover] getPointerSize failed, error: ${JSON.stringify(error, [`code`, `message`])}`);
      return false;
    }
  } catch (error) {
    if (error.code) {
      console.error('[OnHover] Failed to obtain the top window. Cause: ' + JSON.stringify(error));
      return false;
    }
    return false
  }
}