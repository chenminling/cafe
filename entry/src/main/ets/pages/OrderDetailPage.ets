// OrderPage.ets
import { router, promptAction } from '@kit.ArkUI';
import { getStorage } from '../utils/storage';
import { findOrder, receive, removeOrder } from '../api/api';
import { OrderResponse, OrderType, OrderItemType } from '../model/model';
import { http } from '@kit.NetworkKit';

@Entry
@Component
export struct OrderDetailPage {
  private user_token: string = getStorage('user_token') as string;
  @State activeTab: 0 | 1 | 2 = 0;
  @State orderList: OrderType[] = [];

  aboutToAppear() {
    this.loadOrder();
  }

  private loadOrder() {
    findOrder(this.user_token, String(this.activeTab))
      .then((res: http.HttpResponse) => {
        const rst = res.result as OrderResponse;
        if (rst.code === 20000) {
          this.orderList = rst.result ?? [];
        }
      })
      .catch((err: Error) => promptAction.showToast({ message: '网络错误' }));
  }
  private onReceive(oid: string): void {
    receive(this.user_token, oid)
      .then(() => {
        promptAction.showToast({ message: '已确认收货' });
        this.loadOrder();
      })
      .catch(() => promptAction.showToast({ message: '操作失败' }));
  }

  private onRemove(oid: string): void {
    promptAction.showDialog({
      title: '提示',
      message: '是否确定删除该订单？',
      buttons: [
        { text: '取消', color: '#666' },
        {
          text: '确认',
          color: $r('app.color.theme_color')
        }
      ]
    }).then((response) => {
      if (response.index === 1) {
        removeOrder(this.user_token, oid)
          .then(() => {
            promptAction.showToast({ message: '删除成功' });
            this.loadOrder();
          })
          .catch((err: Error) => promptAction.showToast({ message: '删除失败' }));
      }
    }).catch((err: Error) => {
      console.error('对话框显示失败:', err);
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
      // 指示条
      if (this.activeTab === idx) {
        Divider()
          .strokeWidth(3)
          .color($r('app.color.theme_color'))
          .width(20);
      }
    }
    .onClick(() => {
      this.activeTab = idx;
      this.loadOrder();
    });
  }

  @Builder
  orderCard(item: OrderType) {
    Column() {
      // 头部
      Row() {
        Text(`订单编号：${item.oid}`).fontSize(13).fontColor('#999');
        Blank();
        if (item.status === 1) {
          Button('确认收货')
            .height(22).padding({ left: 12, right: 12 })
            .fontSize(12)
            .borderRadius(12)
            .backgroundColor($r('app.color.theme_color'))
            .onClick(() => this.onReceive(item.oid!));
        } else if (item.status === 2) {
          Button('删除订单')
            .height(22).padding({ left: 12, right: 12 })
            .fontSize(12)
            .borderRadius(12)
            .backgroundColor('#FF4E4E')
            .onClick(() => this.onRemove(item.oid!));
        }
      }.width('100%').padding({ bottom: 10 });

      // 商品列表
      ForEach(item.items ?? [], (goods: OrderItemType) => {
        Row({ space: 10 }) {
          Image(goods.small_img).width(70).height(70).borderRadius(6);
          Column({ space: 4 }) {
            Text(goods.name).fontSize(15).maxLines(1).fontWeight(FontWeight.Medium);
            Text(goods.enname).fontSize(12).fontColor('#666').maxLines(1);
            Text(goods.rule).fontSize(11).fontColor('#999');
          }.layoutWeight(1).alignItems(HorizontalAlign.Start);
          Column({ space: 2 }) {
            Text(`￥${goods.price}`).fontSize(15).fontColor(Color.Red);
            Text(`x${goods.count}`).fontSize(12).fontColor('#666');
          }.alignItems(HorizontalAlign.End);
        }.width('100%').padding({ bottom: 8 });
      });

      // 底部
      Row() {
        Text(item.created_at ?? '').fontSize(11).fontColor('#999');
        Blank();
        Text(`共计${item.items?.reduce((a, b) => a + (b.count ?? 0), 0)}件商品  订单金额：￥${parseFloat(item.total_price ?? '0').toFixed(2)}`)
          .fontSize(12).fontColor('#666');
      }.width('100%').padding({ top: 6 });
    }
    .width('100%')
    .padding(14)
    .backgroundColor(Color.White)
    .borderRadius(12)
    .shadow({ radius: 6, color: '#20000000', offsetY: 2 })
    .margin({ left: 12, right: 12, bottom: 12 });
  }
  @Builder
  empty() {
    Column({ space: 12 }) {
      Image($r('app.media.shopbag_bg'))
        .width(120)
        .height(120)
        .opacity(0.6)
        .borderRadius(60);
      Text('暂无订单')
        .fontSize(16)
        .fontColor('#999');
    }
    .width('100%')
    .margin({ top: 120 });
  }

  build() {
    Column() {
      // 顶部导航
      Row() {
        Text('< 返回').fontSize(16).fontColor($r('app.color.theme_color'))
          .onClick(() => router.back());
        Text('我的订单').fontSize(18).fontWeight(FontWeight.Medium).layoutWeight(1).textAlign(TextAlign.Center);
        Blank();
      }.width('100%').height(56).padding({ left: 16, right: 16 }).backgroundColor(Color.White);

      Row()
        .width('100%')
        .height(60) // 可根据需要调整高度
        .backgroundColor($r('app.color.theme_color'))

      // Tab 栏
      Row({ space: 40 }) {
        this.tabItem('全部', 0);
        this.tabItem('进行中', 1);
        this.tabItem('已完成', 2);
      }
      .width('100%')
      .justifyContent(FlexAlign.Center)
      .padding({ top: 8, bottom: 12 })
      .backgroundColor('#fff')
      .border({ width: { bottom: 1 }, color: 0xeeeeee });

      // 列表
      Scroll() {
        Column() {
          if (this.orderList.length === 0) {
            this.empty();
          } else {
            ForEach(this.orderList, (item: OrderType) => {
              this.orderCard(item);
            });
          }
        }
        .width('100%')
        .padding({ top: 12 });
      }
      .layoutWeight(1);
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F6F6F6');
  }
}