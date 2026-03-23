import { router, promptAction } from '@kit.ArkUI';
import { getStorage } from '../utils/storage';
import { commitShopcart, findAddress, pay } from '../api/api';
import {
  CommitShopcartItem,
  CommitShopcartResponse,
  AddressType,
  AddressResponse,
  PayResponse
} from '../model/model';
import { http } from '@kit.NetworkKit';

@Entry
@Component
export struct CommitOrderPage {
  // 商品列表
  @State selectedItems: CommitShopcartItem[] = [];
  // 总金额
  @State totalAmount: number = 0;
  // 用户token
  private user_token: string = '';
  @State addressList: AddressType[] = [];
  @State selectedAddress: AddressType | null = null;
  @State showAddressSheet: boolean = false;   // 控制半框显示

  @Builder
  addressSheetBuilder() {
    Column() {
      // 标题栏
      Row() {
        Text('选择地址').fontSize(18).fontWeight(FontWeight.Medium)
        Blank()
        // Text('✕').fontSize(20).onClick(() => this.showAreaSheet = false)
        Text('✕').fontSize(20).onClick(() => this.showAddressSheet = false)
      }
      .width('100%').padding(16)

      // 地址列表
      List() {
        ForEach(this.addressList, (item: AddressType) => {
          ListItem() {

            Row() {
              // ① 单选圆圈
              Stack() {
                Circle()
                  .width(20).height(20)
                  .stroke(this.selectedAddress?.aid === item.aid ? $r('app.color.theme_color') : '#ccc')
                  .strokeWidth(2)
                  .fill(this.selectedAddress?.aid === item.aid ? $r('app.color.theme_color') : Color.Transparent)
                if (this.selectedAddress?.aid === item.aid) {
                  Circle().width(10).height(10).fill(Color.White)
                }
              }

              // ② 地址信息
              Column({ space: 4 }) {
                Text(`${item.name}　${item.tel}`).fontSize(15)
                Text(`${item.province}${item.city}${item.county}${item.addressDetail}`)
                  .fontSize(12).fontColor('#666').maxLines(2)
              }.layoutWeight(1).margin({ left: 12 })

              if (String(item.isDefault) === '1') {
                Text("默认")
                  .fontSize(10)
                  .padding({ left: 4, right: 4, top: 2, bottom: 2 })
                  .backgroundColor($r('app.color.theme_color'))
                  .fontColor(Color.White)
                  .borderRadius(4)
              }
            }
            .width('100%')
            .padding(12)
            .onClick(() => {
              this.selectedAddress = item;   // 选中
              this.showAddressSheet = false; // 关闭半框
            })
          }
        })
      }
      .layoutWeight(1) // 占剩余空间
      .width('100%')

      // 新增地址按钮
      Button('新增地址')
        .width('90%').height(44).margin({ bottom: 20 })
        .onClick(() => {
          this.showAddressSheet = false;          // 先关半框
          router.pushUrl({ url: 'pages/AddressPage' });
        })
    }
    .width('100%').height('100%').backgroundColor(Color.White)
  }


  aboutToAppear() {
    const params = router.getParams() as Record<string, string[]>;
    const sids = params?.sids || [];
    console.info('🔥aboutToAppear 被调用，sids =', JSON.stringify(sids));

    if (sids.length === 0) {
      promptAction.showToast({ message: "未选中商品" });
      router.back();
      return;
    }

    this.user_token = getStorage("user_token") as string;
    if (!this.user_token) {
      promptAction.showToast({ message: "请先登录" });
      router.pushUrl({ url: "pages/LoginPage" });
      return;
    }

    this.loadCommitShopcart(sids);
    this.loadAddressList();
  }

  onPageShow() { // ← 放这里
    console.info('🔥onPageShow 被调用');
    this.loadAddressList();
  }

  private loadCommitShopcart(sids: string[]) {
    commitShopcart(this.user_token, JSON.stringify(sids))
      .then((res: http.HttpResponse) => {
        console.info('🔥接口原始返回', JSON.stringify(res.result));
        const result = res.result as CommitShopcartResponse; // 用接口代替字面量
        if (result.code === 50000) {
          this.selectedItems = result.result ?? [];
          this.calculateTotal();
          console.info('加载成功', JSON.stringify(this.selectedItems));
        } else {
          promptAction.showToast({ message: result.msg ?? "加载失败" });
        }
      })
      .catch((err: Error) => {
        console.error("加载商品失败", err);
        promptAction.showToast({ message: "网络错误" });
      });

  }

  // 计算商品总数的方法
  private calculateItemCount(): number {
    return this.selectedItems.reduce((total, item) => total + (item.count || 0), 0);
  }

  private calculateTotal() {
    let total = 0;
    this.selectedItems.forEach(item => {
      total += parseFloat(item.price) * item.count;
    });
    this.totalAmount = parseFloat(total.toFixed(2));
  }

  private loadAddressList() {
    console.info('🔥loadAddressList 开始，token=', this.user_token);
    if (!this.user_token) return;

    findAddress(this.user_token)
      .then((res: http.HttpResponse) => {
        console.info('🔥then 被进入');
        const result = res.result as AddressResponse;
        console.info('🔥接口返回地址数组', JSON.stringify(result.result));
        console.info('🔥实际返回 code', result.code);

        if (result.code === 20000) {
          this.addressList = result.result ?? [];
          console.info('🔥第一条真实字段', JSON.stringify(this.addressList[0]));

          this.selectedAddress =
            this.addressList.find(a => a.isDefault === '1') ??
            this.addressList[0] ??
              null;
          console.info('🔥selectedAddress 最终值', JSON.stringify(this.selectedAddress));
        }
      })
      .catch((err: Error) => {
        console.error('🔥loadAddressList 出错', err);
      });
  }

  private submitOrder() {
    console.info('🔥submitOrder 被点击');

    if (!this.selectedAddress) {
      promptAction.showToast({ message: '请选择收货地址' });
      console.error('🔥错误：未选择地址');
      return;
    }

    const params = router.getParams() as Record<string, string[]>;
    const sids = params?.sids ?? [];
    console.info('🔥获取到的sids:', sids);

    if (sids.length === 0) {
      console.error('🔥错误：sids为空');
      return;
    }

    const fullAddr = this.selectedAddress.province +
    this.selectedAddress.city +
    this.selectedAddress.county +
    this.selectedAddress.addressDetail;

    console.info('🔥开始调用pay接口，参数:', {
      token: this.user_token.substring(0, 10) + '...',
      sids: JSON.stringify(sids),
      tel: this.selectedAddress.tel,
      address: fullAddr,
      name: this.selectedAddress.name
    });

    pay(this.user_token, JSON.stringify(sids), this.selectedAddress.tel, fullAddr, this.selectedAddress.name)
      .then((res: http.HttpResponse) => {
        console.info('🔥pay接口响应:', JSON.stringify(res.result));

        const result = res.result as PayResponse;
        if (result.code === 60000) {
          promptAction.showToast({ message: '订单提交成功' });
          console.info('🔥支付成功，准备跳转，oid:', result.result?.oid);

          // 修改跳转目标为订单列表页
          router.pushUrl({
            url: 'pages/OrderPage', // 跳转到订单列表页，不是详情页
            params: {} // 不需要传递oid，因为订单列表会重新加载所有订单
          }).then(() => {
            console.info('🔥跳转到订单列表页成功');
          }).catch((err: Error) => {
            console.error('🔥跳转失败:', err);
          });
        } else {
          console.error('🔥支付失败，code:', result.code, 'msg:', result.msg);
          promptAction.showToast({ message: result.msg ?? '下单失败' });
        }
      })
      .catch((err: Error) => {
        console.error('🔥下单错误', err);
        promptAction.showToast({ message: '网络错误' });
      });
  }

  build() {
    Column() {
      // 顶部导航（不变）
      Row() {
        Text("< 返回")
          .fontSize(16)
          .fontColor($r("app.color.theme_color"))
          .onClick(() => {
            router.back();
          })

        Text("订单结算")
          .fontSize(14)
          .fontWeight(FontWeight.Medium)
          .fontColor(Color.Black)
          .layoutWeight(1)
          .textAlign(TextAlign.Center)
      }
      .width("100%")
      .height(56)
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      .border({ width: { bottom: 1 }, color: 0xeeeeee })

      // 地址选择区域 - 固定不动（不变）
      Column() {
        Row() {
          Text("选择地址")
            .fontSize(16)
            .fontWeight(FontWeight.Medium)
            .fontColor(Color.Black)

          Text(" >")
            .fontSize(20)
            .fontColor(0xcccccc)
            .margin({ left: 4 })
        }
        .width("100%")
        .justifyContent(FlexAlign.SpaceBetween)
        .padding({ top: 16, bottom: 12 })
        .onClick(() => {
          this.showAddressSheet = true;   // 弹出半框
        })

        // 地址详情
        if (this.selectedAddress) {
          Column({ space: 8 }) {
            Row() {
              Text(this.selectedAddress.name)
                .fontSize(14)
                .fontWeight(FontWeight.Medium)
                .fontColor(Color.Black)

              Text(this.selectedAddress.tel)
                .fontSize(14)
                .margin({ left: 20 })
                .fontColor(0x333333)
            }
            .width("100%")
            .justifyContent(FlexAlign.Start)

            Text(`${this.selectedAddress.province}${this.selectedAddress.city}${this.selectedAddress.county}${this.selectedAddress.addressDetail}`)
              .fontSize(14)
              .fontColor(0x666666)
              .width("100%")
              .textAlign(TextAlign.Start)
              .margin({ top: 4 })
          }
          .padding({ bottom: 16 })
          .alignItems(HorizontalAlign.Start)
        } else {
          Text("请选择收货地址")
            .fontSize(16)
            .fontColor($r('app.color.theme_color'))
            .width("100%")
            .textAlign(TextAlign.Start)
            .padding({ bottom: 16 })
        }
      }
      .padding({ left: 16, right: 16 })
      .backgroundColor(Color.White)
      .margin({ bottom: 10 })
      .width('100%')

      // 滚动区域 - 只滚动商品和订单信息部分
      Scroll() {
        Column() {
          // 订单信息和商品列表的白色背景块
          Column() {
            // 订单信息标题
            Text("订单信息")
              .fontSize(18)
              .fontWeight(FontWeight.Bold)
              .fontColor(Color.Black)
              .margin({ top: 12, bottom: 8, left: 16 })
              .width('100%')
              .textAlign(TextAlign.Start)

            // 商品列表 - 数据不动
            List() {
              ForEach(this.selectedItems, (item: CommitShopcartItem) => {
                ListItem() {
                  Row({ space: 10 }) {
                    Image(item.small_img).width(80).height(80).borderRadius(6)
                    Column({ space: 4 }) {
                      Text(item.name).fontSize(16).maxLines(1)
                      Text(item.enname).fontSize(12).fontColor('#666').maxLines(1)
                      Row() {
                        Text(`¥${item.price}`)
                          .fontSize(14)
                          .fontColor(Color.Red)
                        Text(`x${item.count}`)
                          .fontSize(14)
                          .fontColor(Color.Gray)
                          .margin({ left: 8 })
                          .layoutWeight(1)
                          .textAlign(TextAlign.End)
                      }
                    }.layoutWeight(1).alignItems(HorizontalAlign.Start)
                  }.width('100%').padding(10)
                }
              })
            }
            .width('100%')
          }
          .backgroundColor(Color.White)
          .margin({ top: 10 })

          // 总计信息（单独一个白色背景块）
          Column() {
            Row() {
              Text(`共计 ${this.calculateItemCount()} 件商品`)
                .fontSize(14)
                .fontColor(0x666666)
                .layoutWeight(1)

              Row({ space: 2 }) {
                Text("订单金额：")
                  .fontSize(14)
                  .fontColor(0x666666)
                Text(`¥${this.totalAmount.toFixed(2)}`)
                  .fontSize(18)
                  .fontColor(Color.Red)
                  .fontWeight(FontWeight.Bold)
              }
            }
            .width("100%")
            .padding({
              top: 16,
              bottom: 16,
              left: 16,
              right: 16
            })
          }
          .backgroundColor(Color.White)
          .margin({ top: 10, bottom: 20 })
        }
      }
      .layoutWeight(1)
      .backgroundColor(0xf5f5f5)
      .width('100%')

      // 固定在底部的按钮
      Button("立即结算")
        .width("90%")
        .height(50)
        .backgroundColor($r("app.color.theme_color"))
        .fontColor(Color.White)
        .fontSize(18)
        .fontWeight(FontWeight.Medium)
        .margin({ bottom: 20 })
        .borderRadius(25)
        .onClick(() => {
          this.submitOrder();
        })
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#f5f5f5')
    .bindSheet($$this.showAddressSheet, this.addressSheetBuilder(), {
      height: '50%',
      showClose: false
    })
  }
}