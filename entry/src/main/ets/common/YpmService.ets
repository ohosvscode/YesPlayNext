import axios, { AxiosResponse } from "@ohos/axios"
import { AsyncLogger } from "./LoggerDecorator"

const request = axios.create({
  baseURL: "https://server.xhhzs.cn"
})

export class YpmService {
  @AsyncLogger
  async requestPersonalized(params?: YpmService.Limitable): Promise<AxiosResponse> {
    return await request('/personalized', {
      params
    })
  }

  @AsyncLogger
  async requestTopArtist(): Promise<AxiosResponse> {
    return await request({
      url: '/toplist/artist'
    })
  }

  @AsyncLogger
  async requestNewAlbum(params?: YpmService.RequestNewAlbum.Param) {
    return await request({
      url: '/album/new',
      params
    })
  }

  @AsyncLogger
  async requestTopList() {
    return await request({
      url: '/toplist',
    })
  }

  @AsyncLogger
  async requestSongDetail() {
    return await request({
      url: '/song/detail'
    })
  }

  @AsyncLogger
  async requestLoginQrKey() {
    return await request({
      url: '/login/qr/key'
    })
  }

  @AsyncLogger
  async requestLoginQrCreate(key: string) {
    return await request({
      url: '/login/qr/create',
      params: { key }
    })
  }

  @AsyncLogger
  async requestLoginQrCheck(key: string) {
    return await request({
      url: '/login/qr/check',
      params: { key }
    })
  }
}

export namespace YpmService {
  export interface Limitable {
    limit?: number
  }

  export interface Paginable extends Limitable {
    offset?: number
  }

  export namespace RequestPersonalized {
    export interface ResultItem {
      name: string
      picUrl: string
    }
  }

  export namespace RequestNewAlbum {
    export interface Param extends Paginable {
      area?: "ALL" | "ZH" | "EA" | "KR" | "JP"
    }

    export interface ResultItem {
      name: string
      picUrl: string
    }
  }

  export namespace RequestTopList {
    export interface ResultItem {
      name: string
      coverImgUrl: string
    }
  }
}