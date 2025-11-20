import { triggerHover } from "../../utils/TriggerHover"

@Entry
@ComponentV2
export struct FmCard {
  @Local private containerScale: number = 1

  build() {
    Column() {
      Row() {
        Row({ space: 2 }) {
          SymbolGlyph($r('sys.symbol.radio'))
            .offset({ top: -1 })
            .fontColor([Color.White])
            .fontSize(16)
          Text("私人FM")
            .fontColor(Color.White)
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
        }.justifyContent(FlexAlign.Center)
      }.justifyContent(FlexAlign.End)
      .alignItems(VerticalAlign.Bottom)
      .width("100%")
      .height("100%")
      .padding({ bottom: 10, right: 14 })
    }.width("100%")
    .height("100%")
    .borderRadius(14)
    .scale({ x: this.containerScale, y: this.containerScale })
    .animation({ duration: 200, curve: Curve.EaseInOut })
    .linearGradient({
      colors: [[Color.Orange, 0], [Color.Brown, 1]],
      direction: GradientDirection.LeftTop,
      repeating: false,
    })
    .onTouch((event) => {
      if (event.type === TouchType.Down) {
        this.containerScale = 0.95
      } else if (event.type === TouchType.Up) {
        this.containerScale = 1
      }
    })
    .onHover((isHover) => {
      triggerHover(this.getUIContext().getHostContext(), isHover)
      if (isHover) {
        this.containerScale = 0.99
      } else {
        this.containerScale = 1
      }
    })
  }
}