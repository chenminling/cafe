// OrderPage.ets（仅修改商品对齐和排序逻辑，其余不动）
import { router, promptAction } from '@kit.ArkUI';
import { getStorage } from '../utils/storage';
import { findOrder, receive, removeOrder } from '../api/api';
import { http } from '@kit.NetworkKit';

/* ======== 接口 ======== */
interface OrderFlatItem {
  id: number;
  oid: string;
  pid: string;
  name: string;
  enname: string;
  price: string;
  count: number;
  rule: string;
  smallImg: string;
  status: number;
  createdAt: string;
  receiver: string;
  phone: string;
  address: string;
}

interface OrderCard {
  oid: string;
  status: number;
  createdAt: string;
  items: OrderFlatItem[];
  totalCount: number;
  totalPrice: number;
}

interface OrderFlatResponse {
  code: number;
  msg: string;
  result: OrderFlatItem[];
}

/* ======== 页面 ======== */
@Entry
@Component
export struct OrderPage {
  private user_token: string = getStorage('user_token') as string;
  @State activeTab: 0 | 1 | 2 = 0;
  @State orderCards: OrderCard[] = [];
  @State isFromMyPage: boolean = false;

  aboutToAppear() {
    const params = router.getParams() as Record<string, string>;
    this.isFromMyPage = params?.fromMyPage === 'true';
    this.loadOrder();
    if (params?.refresh === 'true') {
      promptAction.showToast({ message: '下单成功，订单已更新' });
    }
  }

  /* 合并同 oid 商品，并按最新时间排序 */
  private buildCards(list: OrderFlatItem[]): OrderCard[] {
    const map = new Map<string, OrderFlatItem[]>();
    for (const it of list) {
      if (!map.has(it.oid)) {
        map.set(it.oid, []);
      }
      map.get(it.oid)!.push(it);
    }

    // 转换为数组并排序（按创建时间倒序：最新在最前）
    const cards = Array.from(map.entries()).map(entry => {
      const oid = entry[0];
      const items = entry[1];
      let totalCount = 0;
      let totalPrice = 0;
      for (const g of items) {
        totalCount += g.count;
        totalPrice += parseFloat(g.price) * g.count;
      }
      const card: OrderCard = {
        oid,
        status: items[0].status,
        createdAt: items[0].createdAt,
        items,
        totalCount,
        totalPrice
      };
      return card;
    });

    // 按 createdAt 倒序排序（最新的在前）
    return cards.sort((a, b) => {
      return new Date(b.createdAt).getTime() - new Date(a.createdAt).getTime();
    });
  }

  private loadOrder(): void {
    findOrder(this.user_token, String(this.activeTab))
      .then((res: http.HttpResponse) => {
        const rst = res.result as OrderFlatResponse;
        if (rst.code === 70000) {
          this.orderCards = this.buildCards(rst.result ?? []);
        } else {
          promptAction.showToast({ message: rst.msg || '加载订单失败' });
        }
      })
      .catch((err: Error) => {
        console.error('🔥网络请求失败:', err);
        promptAction.showToast({ message: '网络错误' });
      });
  }

  /* 确认收货（原逻辑不动） */
  private onReceive(oid: string): void {
    receive(this.user_token, oid)
      .then(() => {
        promptAction.showToast({ message: '已确认收货' });
        this.loadOrder();
      })
      .catch(() => promptAction.showToast({ message: '操作失败' }));
  }

  /* 删除订单：仅「已完成」可点 🗑️ */
  private onDelete(card: OrderCard): void {
    promptAction.showDialog({
      title: '删除订单',
      message: '确认删除该订单？',
      buttons: [
        { text: '取消', color: '#666' },
        { text: '确定', color: '#FF4E4E' }
      ]
    }).then(res => {
      if (res.index === 1) {
        // 本地删除（这里调后端 removeOrder 也可）
        this.orderCards = this.orderCards.filter(c => c.oid !== card.oid);
        promptAction.showToast({ message: '已删除' });
      }
    });
  }

  @Builder
  tabItem(title: string, idx: 0 | 1 | 2) {
    Column() {
      Text(title)
        .fontSize(15)
        .fontWeight(this.activeTab === idx ? FontWeight.Medium : FontWeight.Regular)
        .fontColor(this.activeTab === idx ? $r('app.color.theme_color') : '#666')
        .padding({ bottom: 6 });
      if (this.activeTab === idx) {
        Divider().strokeWidth(3).color($r('app.color.theme_color')).width(20);
      }
    }.onClick(() => {
      this.activeTab = idx;
      this.loadOrder();
    });
  }

  /* 一张卡片 = 一个订单（多商品） */
  @Builder
  orderCard(card: OrderCard) {
    Column() {
      ForEach(card.items, (g: OrderFlatItem) => {
        Row({ space: 12 }) {
          Image(g.smallImg)
            .width(70).height(70).borderRadius(6).objectFit(ImageFit.Cover);
          Column({ space: 3 }) {
            /* 商品信息全部靠左对齐 */
            Text(g.name)
              .fontSize(15)
              .fontWeight(FontWeight.Medium)
              .maxLines(1)
              .textAlign(TextAlign.Start)
              .alignSelf(ItemAlign.Start);
            if (g.enname) {
              Text(g.enname)
                .fontSize(12)
                .fontColor('#666')
                .maxLines(1)
                .textAlign(TextAlign.Start)
                .alignSelf(ItemAlign.Start);
            }
            if (g.rule) {
              Text(g.rule)
                .fontSize(11)
                .fontColor('#999')
                .maxLines(1)
                .textAlign(TextAlign.Start)
                .alignSelf(ItemAlign.Start);
            }
            Row() {
              Text(`¥${parseFloat(g.price).toFixed(2)}`)
                .fontSize(15)
                .fontColor(Color.Red)
                .layoutWeight(1)
                .textAlign(TextAlign.Start);
              Text(`x${g.count}`)
                .fontSize(12)
                .fontColor('#666')
                .textAlign(TextAlign.End);
            }.width('100%').margin({ top: 2 })
          }.layoutWeight(1).alignItems(HorizontalAlign.Start)
        }.width('100%').padding({ top: 6, bottom: 6 })

        if (g !== card.items[card.items.length - 1]) {
          Divider().strokeWidth(0.5).color('#F0F0F0').margin({ top: 6, bottom: 6 })
        }
      });

      /* 尾部：时间 + 总额 + 按钮（靠右） */
      Row() {
        Text(card.createdAt).fontSize(11).fontColor('#999');
        Blank();
        Column({ space: 4 }) {
          Text(`共计 ${card.totalCount} 件商品`).fontSize(13).fontColor('#666');
          Text(`总额：￥${card.totalPrice.toFixed(2)}`).fontSize(15).fontColor('#333').fontWeight(FontWeight.Medium);
          /* 按钮区 - 靠右 */
          if (card.status === 1) {
            /* 进行中 - 确认收货 */
            Button('确认收货')
              .height(24)
              .padding({ left: 12, right: 12 })
              .fontSize(12)
              .fontColor(Color.White)
              .borderRadius(12)
              .backgroundColor($r('app.color.theme_color'))
              .onClick(() => this.onReceive(card.oid!));
          } else if (card.status === 2) {
            /* 已完成 - 🗑️ 删除 */
            Text('🗑')
              .fontSize(18)
              .fontColor('#FF4E4E')
              .onClick(() => this.onDelete(card));
          }
        }.alignItems(HorizontalAlign.End)
      }
      .width('100%')
      .padding({ top: 10 })
      .border({ width: { top: 0.5 }, color: '#F0F0F0' })
    }
    .width('100%')
    .padding(16)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .margin({ left: 16, right: 16, bottom: 12 })
    .shadow({ radius: 8, color: '#10000000', offsetY: 2 })
  }

  @Builder
  empty() {
    Column({ space: 12 }) {
      Image($r('app.media.shopbag_bg')).width(120).height(120).opacity(0.6).borderRadius(60);
      Text('暂无订单').fontSize(16).fontColor('#999');
    }.width('100%').margin({ top: 120 })
  }

  build() {
    Column() {
      Row() {
        Text('< 返回')
          .fontSize(16).fontColor($r('app.color.theme_color'))
          .onClick(() => this.isFromMyPage ? router.back() : router.pushUrl({ url: 'pages/Index' }));
        Text('我的订单')
          .fontSize(18).fontWeight(FontWeight.Medium).layoutWeight(1).textAlign(TextAlign.Center)
        Blank()
      }.width('100%').height(56).padding({ left: 16, right: 16 }).backgroundColor(Color.White)

      Row({ space: 40 }) {
        this.tabItem('全部', 0)
        this.tabItem('进行中', 1)
        this.tabItem('已完成', 2)
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 8, bottom: 12 })
      .backgroundColor('#fff')
      .border({ width: { bottom: 1 }, color: 0xeeeeee })

      Scroll() {
        Column() {
          if (this.orderCards.length === 0) {
            this.empty()
          } else {
            ForEach(this.orderCards,
              (card: OrderCard) => this.orderCard(card))
          }
        }.width('100%').padding({ top: 12 })
      }.layoutWeight(1)
    }.width('100%').height('100%').backgroundColor('#F6F6F6')
  }
}