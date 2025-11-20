import { YpmHome } from './YpmHome/YpmHome'
import { AppStorageV2, LengthMetrics, SymbolGlyphModifier } from '@kit.ArkUI'
import { YpmService } from '../common/YpmService'
import { triggerHover } from '../utils/TriggerHover'
import { YpmDiscover } from './YpmDiscover/YpmDiscover'
import { ObservedWindow } from '../common/ObservedWindow'
import { deviceInfo } from '@kit.BasicServicesKit'
import { ObservedCookie } from '../common/ObservedCookie'
import { YpmMusic } from './YpmMusic/YpmMusic'
import { LoginStatusSync } from './YpmHome/LoginStatusSync'

@Entry
@ComponentV2
struct Index {
  @Local private navPathStack: NavPathStack = new NavPathStack()
  @Local private index: number = 0
  @Local private ypmService: YpmService = AppStorageV2.connect(YpmService, () => new YpmService())!
  @Local private loginStatusSync: LoginStatusSync = new LoginStatusSync(this.ypmService)

  @Computed
  private get title() {
    switch (this.index) {
      case 0:
        return $r('app.string.ypm_index_home')
      case 1:
        return $r('app.string.ypm_index_discover')
      case 2:
        return this.loginStatusSync.libraryNavigationTitle
      default:
        return ''
    }
  }
  
  build() {
    Navigation(this.navPathStack) {
      Stack() {
        Tabs({ index: $$this.index, barPosition: BarPosition.End }) {
          TabContent() {
            Scroll() {
              YpmHome().padding({
                left: $r('app.integer.ypm_index_tab_content_safe_padding_x'),
                right: $r('app.integer.ypm_index_tab_content_safe_padding_x'),
                top: ObservedWindow.windowWidth < 1200 ? 0 : $r('app.integer.ypm_index_tab_content_safe_padding_top'),
                bottom: 20
              })
            }.width("100%")
            .height("100%")
            .edgeEffect(EdgeEffect.Spring)
          }.height("100%")
          .width("100%")
          TabContent() {
            Scroll() {
              YpmDiscover().padding({
                left: 25,
                right: 25,
                top: ObservedWindow.windowWidth < 1200 ? 0 : 70,
                bottom: 20
              })
            }.edgeEffect(EdgeEffect.Spring)
          }
          TabContent() {
            Scroll() {
              YpmMusic({ loginStatusSync: this.loginStatusSync }).padding({
                left: 25,
                right: 25,
                top: ObservedWindow.windowWidth < 1200 ? 0 : 70,
                bottom: 20
              })
            }.edgeEffect(EdgeEffect.Spring)
          }
        }.barHeight(0)
        .scrollable(this.index === 1 ? false : true)

        if (ObservedWindow.windowWidth > 1200 && deviceInfo.deviceType !== 'phone') {
          Flex({
            space: { main: LengthMetrics.vp(5) },
            justifyContent: FlexAlign.SpaceBetween,
            alignItems: ItemAlign.Center
          }) {
            Flex() {
              Row() {
                this.tabBar($r('app.string.ypm_index_home'), $r('sys.symbol.house'), 0, $r('sys.symbol.house_fill'))
                this.tabBar($r('app.string.ypm_index_discover'), $r('sys.symbol.discover'), 1, $r('sys.symbol.discover_fill'))
                this.tabBar($r('app.string.ypm_index_music'), $r('sys.symbol.music'), 2, $r('sys.symbol.music_fill'))
              }
            }

            Flex({ justifyContent: FlexAlign.End, alignItems: ItemAlign.Center, space: { main: LengthMetrics.vp(10) } }) {
              this.search()
              Button() {
                SymbolGlyph($r('sys.symbol.gearshape')).fontSize(24)
              }.type(ButtonType.Circle)
              .backgroundColor("#F3F3F3")
              .padding(8)
              .stateEffect(true)
            }
          }.width("100%")
          .padding({ left: 20, right: 20 })
          .alignSelf(ItemAlign.Start)
          .align(Alignment.TopStart)
          .position({ top: 0, left: 0 })
          .backgroundColor('#ccffffff')
          .backdropBlur(60)
        }
      }
    }.mode(NavigationMode.Stack)
    .hideTitleBar(ObservedWindow.windowWidth < 1200 || deviceInfo.deviceType === 'phone' ? false : true)
    .hideBackButton(true)
    .hideToolBar(ObservedWindow.windowWidth < 1200 || deviceInfo.deviceType === 'phone' ? false : true)
    .title(this.title)
    .menus([
      {
        value: '搜索',
        symbolIcon: new SymbolGlyphModifier($r('sys.symbol.magnifyingglass')),
        action: () => this.navPathStack.pushPathByName("YpmSearch", undefined)
      },
      {
        value: "设置",
        symbolIcon: new SymbolGlyphModifier($r('sys.symbol.gearshape'))
      }
    ])
    .toolbarConfiguration([
      {
        value: $r('app.string.ypm_index_home'),
        symbolIcon: new SymbolGlyphModifier($r('sys.symbol.house')),
        activeSymbolIcon: new SymbolGlyphModifier($r('sys.symbol.house_fill')),
        status: this.index === 0 ? ToolbarItemStatus.ACTIVE : ToolbarItemStatus.NORMAL,
        action: () => this.index = 0
      },
      {
        value: $r('app.string.ypm_index_discover'),
        symbolIcon: new SymbolGlyphModifier($r('sys.symbol.discover')),
        activeSymbolIcon: new SymbolGlyphModifier($r('sys.symbol.discover_fill')),
        status: this.index === 1 ? ToolbarItemStatus.ACTIVE : ToolbarItemStatus.NORMAL,
        action: () => this.index = 1
      },
      {
        value: $r('app.string.ypm_index_music'),
        symbolIcon: new SymbolGlyphModifier($r('sys.symbol.music')),
        activeSymbolIcon: new SymbolGlyphModifier($r('sys.symbol.music_fill')),
        status: this.index === 2 ? ToolbarItemStatus.ACTIVE : ToolbarItemStatus.NORMAL,
        action: () => this.goToMusicLibraryOrLoginSwitchPage()
      }
    ])
  }

  private goToMusicLibraryOrLoginSwitchPage() {
    const index = ObservedCookie.getInstanceOrPromptAction(this)?.getCurrentCookieIndex()
    if (!index) return this.navPathStack.pushPathByName("YpmLogin", undefined)
    this.index = 2
  }

  @Local private showSearchBackground: boolean = false

  @Builder
  private search() {
    Search({ placeholder: $r('app.string.ypm_search_placeholder') })
      .width(200)
      .onFocus(() => this.showSearchBackground = true)
      .onBlur(() => this.showSearchBackground = false)
      .backgroundColor(this.showSearchBackground ? '#47bdcfff' : '#47d1d1d6')
      .onSubmit((value) => {
        if (!value) {
          return this.getUIContext()
            .getPromptAction()
            .showToast({ message: "请输入搜索内容" })
        }
        this.navPathStack.pushPathByName("YpmSearch", new Map([["keyword", value]]))
      })
  }
  
  @Builder
  private tabBar(text: string | Resource, resource: Resource, goToIndex: number, activeResource?: Resource) {
    Button() {
      Row({ space: 4 }) {
        SymbolGlyph(activeResource && this.index === goToIndex ? activeResource : resource)
          .fontSize(20)
          .fontColor(this.index === goToIndex ? [$r('app.color.ypm_primary_color')] : [])
        Text(text)
          .fontColor(this.index === goToIndex ? $r('app.color.ypm_primary_color') : undefined)
      }
      .justifyContent(FlexAlign.Center)
      .margin({ left: 10, right: 10, top: 11, bottom: 11 })
    }.backgroundColor(Color.Transparent)
    .stateEffect(true)
    .onClick(() => {
      if (goToIndex === 2) return this.goToMusicLibraryOrLoginSwitchPage()
      this.index = goToIndex
    })
    .onHover(isHover => triggerHover(this.getUIContext().getHostContext(), isHover))
  }
}
