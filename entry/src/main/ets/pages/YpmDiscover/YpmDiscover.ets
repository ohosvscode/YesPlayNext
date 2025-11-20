import { ObservedWindow } from "../../common/ObservedWindow"
import { deviceInfo } from "@kit.BasicServicesKit"

@ComponentV2
export struct YpmDiscover {
  build() {
    Column() {
      Row() {
        if (ObservedWindow.windowWidth > 1200 && deviceInfo.deviceType !== 'phone') {
          Text("发现")
            .fontSize(60)
            .fontWeight(FontWeight.Bold)
            .animation({ duration: 200, curve: Curve.EaseInOut })
        }
      }.justifyContent(FlexAlign.Start)
      .width("100%")
      .padding({ top: ObservedWindow.windowWidth > 2200 ? 60 : 10 })
      .animation({ duration: 200, curve: Curve.EaseInOut })
    }.justifyContent(FlexAlign.Start)
    .width("100%")
    .height("100%")
    .constraintSize({ maxWidth: 1100 })
  }
}