import { YpmService } from "../../common/YpmService";
import { AppStorageV2, LengthMetrics } from "@kit.ArkUI";
import { AxiosResponse } from "@ohos/axios";
import { ShadowCard } from "../../common/ShadowCard";
import { ObservedWindow } from "../../common/ObservedWindow";
import { DailyTracksCard } from "./DailyTracksCard";
import { FmCard } from "./FmCard";
import { deviceInfo } from "@kit.BasicServicesKit";

@ComponentV2
export struct YpmHome {
  @Local ypmService: YpmService = AppStorageV2.connect(YpmService)!
  @Local personalized: YpmService.RequestPersonalized.ResultItem[] = []
  @Local newAlbums: object[] = []
  @Local artists: object[] = []
  @Local topList: object[] = []

  @Builder
  private childTitle(text: string | Resource, paddingTop: Length = $r('app.integer.ypm_home_child_title_padding_top')) {
    Row() {
      Text(text)
        .fontSize(ObservedWindow.windowWidth < 1200 ? 20 : $r('app.integer.ypm_home_child_title_font_size'))
        .fontWeight(FontWeight.Bold)
        .textAlign(TextAlign.Start)
        .padding({ top: paddingTop })
        .margin({ bottom: 14 })
    }.width("100%")
  }
  
  build() {
    Column() {
      this.childTitle($r('app.string.ypm_home_personalized_playList'), ObservedWindow.windowWidth < 1200 || deviceInfo.deviceType !== 'phone' ? 0 : 20)

      Row() {
        Grid() {
          ForEach(this.personalized, (item: Partial<YpmService.RequestPersonalized.ResultItem>) => {
            GridItem() {
              ShadowCard({
                picUrl: item.picUrl,
                name: item.name,
              })
            }
          })
        }.columnsTemplate(this.gridTemplateColumns)
        .columnsGap(15)
        .rowsGap(15)
        .animation({ duration: 200, curve: Curve.EaseInOut })
      }.justifyContent(FlexAlign.Center)
      .width("100%")

      this.childTitle($r('app.string.ypm_home_for_you'))

      Flex({ space: { main: LengthMetrics.vp(15) } }) {
        DailyTracksCard()
        FmCard()
      }.height(180)

      this.childTitle($r('app.string.ypm_home_top_artists'))
      
      Row() {
        Scroll() {
          Row({ space: 15 }) {
            ForEach(this.artists, (item: ESObject) => {
              ShadowCard({
                picUrl: item.picUrl,
                name: item.name,
                radius: 999,
              }).width(ObservedWindow.windowWidth < 1200 ? 100 : $r('app.integer.ypm_home_top_artist_avatar_width'))
                .animation({ duration: 200, curve: Curve.EaseInOut })
            })
          }
          .justifyContent(FlexAlign.Start)
        }.scrollable(ScrollDirection.Horizontal)
        .edgeEffect(EdgeEffect.Spring)
        .padding({ bottom: 20 })
      }.width("100%")
      .justifyContent(FlexAlign.Center)

      this.childTitle($r('app.string.ypm_home_new_albums'))

      Row() {
        Grid() {
          ForEach(this.newAlbums, (item: Partial<YpmService.RequestNewAlbum.ResultItem>) => {
            GridItem() {
              ShadowCard({
                picUrl: item.picUrl,
                name: item.name,
              })
            }
          })
        }.columnsTemplate(this.gridTemplateColumns)
        .columnsGap(15)
        .rowsGap(15)
        .animation({ duration: 200, curve: Curve.EaseInOut })
      }.justifyContent(FlexAlign.Center)
      .width("100%")

      Row() {
        Text($r('app.string.ypm_home_ranking_list'))
          .fontSize(30)
          .fontWeight(FontWeight.Bold)
          .textAlign(TextAlign.Start)
          .padding({ top: 60 })
          .margin({ bottom: 24 })
      }.width("100%")

      Row() {
        Grid() {
          ForEach(this.topList.slice(0, 5), (item: Partial<YpmService.RequestTopList.ResultItem>) => {
            GridItem() {
              ShadowCard({
                picUrl: item.coverImgUrl,
                name: item.name,
              })
            }
          })
        }.columnsTemplate(this.gridTemplateColumns)
        .columnsGap(15)
        .rowsGap(15)
        .animation({ duration: 200, curve: Curve.EaseInOut })
      }.justifyContent(FlexAlign.Center)
      .width("100%")
    }
    .alignItems(HorizontalAlign.Start)
    .width('100%')
    .constraintSize({ maxWidth: 1100 })
  }

  @Computed
  private get gridTemplateColumns() {
    if (deviceInfo.deviceType === 'phone') return '1fr 1fr'
    if (ObservedWindow.windowWidth > 1500) {
      return '1fr 1fr 1fr 1fr 1fr'
    }
    else if (ObservedWindow.windowWidth > 1200) {
      return '1fr 1fr 1fr 1fr'
    }
    else if (ObservedWindow.windowWidth > 900) {
      return '1fr 1fr 1fr'
    }
    else {
      return '1fr 1fr'
    }
  }

  aboutToAppear() {
    Promise.allSettled([
      this.requestPersonalized(),
      this.requestTopArtists(),
      this.requestNewAlbum(),
      this.requestTopList()
    ])
  }

  private async requestTopArtists() {
    const artists: AxiosResponse = await this.ypmService.requestTopArtist()
    if (Array.isArray(artists.data?.list?.artists)) this.artists = artists.data.list.artists.slice(0, 6)
  }

  private async requestPersonalized() {
    const personalized: AxiosResponse = await this.ypmService.requestPersonalized({ limit: 10 })
    if (Array.isArray(personalized.data?.result)) this.personalized = personalized.data?.result ?? []
  }

  private async requestNewAlbum() {
    const album: AxiosResponse = await this.ypmService.requestNewAlbum({ limit: 10 })
    if (Array.isArray(album.data?.albums)) this.newAlbums = album.data?.albums ?? []
  }

  private async requestTopList() {
    const topList: AxiosResponse = await this.ypmService.requestTopList()
    if (Array.isArray(topList.data?.list)) this.topList = topList.data?.list ?? []
  }
}
