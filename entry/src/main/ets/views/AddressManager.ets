// components/AddressManager.ets
import { router, promptAction } from '@kit.ArkUI';
import { getStorage } from '../utils/storage';
import { findAddress, setDefaultAddress, deleteAddress } from '../api/api';
import { AddressType, AddressResponse } from '../model/model';
import { http } from '@kit.NetworkKit';
import emitter from '@ohos.events.emitter';

// 定义响应类型接口
interface ApiResponse {
  code: number;
  msg?: string;
}

@Component
export default struct AddressManager {
  // 关闭组件的回调（供父组件调用）
  private onClose: () => void = () => {};
  // 用户token
  private user_token: string = getStorage('user_token') as string;
  // 地址列表数据
  @State addressList: AddressType[] = [];
  @State isLoading: boolean = true;
  // 当前操作的地址ID（用于设置默认地址）
  @State currentAddressId: string = '';

  // 事件ID常量
  private readonly ADDRESS_REFRESH_EVENT: string = "ADDRESS_REFRESH_EVENT";

  aboutToAppear() {
    console.info('🔥AddressManager aboutToAppear 触发');
    this.loadAddressList();
    this.setupEventListeners();
  }

  onPageHide() {
    console.info('🔥AddressManager onPageHide 触发');
    this.removeEventListeners();
  }

  private setupEventListeners() {
    console.info('🔥注册地址刷新事件监听器');
    emitter.on(this.ADDRESS_REFRESH_EVENT, () => {
      console.info('🔥收到地址刷新事件，重新加载地址列表');
      this.loadAddressList();
    });
  }

  private removeEventListeners() {
    console.info('🔥移除地址刷新事件监听器');
    emitter.off(this.ADDRESS_REFRESH_EVENT);
  }

  build() {
    Column() {
      // ========== 1. 顶部导航栏 ==========
      Row() {
        Text('＜ 返回')
          .fontSize(16)
          .onClick(() => this.onClose());
        Text('地址管理')
          .fontSize(18)
          .fontWeight(FontWeight.Medium)
          .layoutWeight(1)
          .textAlign(TextAlign.Center);
        Blank();
      }
      .width('100%')
      .height(56)
      .padding({ left: 16, right: 16 });

      // ========== 2. 地址列表 ==========
      if (this.isLoading) {
        Column() {
          LoadingProgress()
            .width(40)
            .height(40)
            .color($r('app.color.theme_color'))
          Text('加载中...')
            .fontSize(14)
            .fontColor('#666')
            .margin({ top: 12 })
        }
        .width('100%')
        .height(200)
        .justifyContent(FlexAlign.Center)
        .alignItems(HorizontalAlign.Center)
      } else {
        List() {
          if (this.addressList.length === 0) {
            ListItem() {
              Column() {
                Text('暂无收货地址')
                  .fontSize(16)
                  .fontColor('#999')
                  .margin({ bottom: 12 });
                Button('立即添加')
                  .fontSize(14)
                  .fontColor($r('app.color.theme_color'))
                  .backgroundColor(Color.White)
                  .border({ width: 1, color: $r('app.color.theme_color') })
                  .borderRadius(4)
                  .padding({ left: 16, right: 16, top: 8, bottom: 8 })
                  .onClick(() => this.goToAddAddress());
              }
              .width('100%')
              .height(200)
              .justifyContent(FlexAlign.Center);
            }
          } else {
            ForEach(this.addressList, (item: AddressType) => {
              ListItem() {
                this.renderAddressItem(item);
              }
            }, (item: AddressType) => item.aid);
          }
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: 16, right: 16, top: 12 });
      }

      // ========== 3. 操作按钮区域 ==========
      if (!this.isLoading && this.addressList.length > 0) {
        Column() {
          // 设置默认地址按钮（统一放置）
          // 使用条件渲染，避免在UI中写复杂逻辑
          if (this.shouldShowSetDefaultButton()) {
            Button('设为默认地址')
              .width('90%')
              .height(44)
              .backgroundColor('#1677FF')
              .fontColor(Color.White)
              .borderRadius(8)
              .margin({ bottom: 12 })
              .onClick(() => this.setDefaultAddress(this.currentAddressId));
          }

          // 新增地址按钮
          Button('新增地址')
            .width('90%')
            .height(44)
            .backgroundColor($r('app.color.theme_color'))
            .fontColor(Color.White)
            .borderRadius(8)
            .margin({ bottom: 20 })
            .onClick(() => this.goToAddAddress());
        }
        .width('100%')
        .alignItems(HorizontalAlign.Center)
      } else if (!this.isLoading) {
        // 没有地址时只显示新增地址按钮
        Button('新增地址')
          .width('90%')
          .height(44)
          .backgroundColor($r('app.color.theme_color'))
          .fontColor(Color.White)
          .borderRadius(8)
          .margin({ bottom: 20 })
          .onClick(() => this.goToAddAddress());
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F6F6F6');
  }

  // 新增方法：判断是否显示设为默认地址按钮
  private shouldShowSetDefaultButton(): boolean {
    if (!this.currentAddressId) {
      return false;
    }

    const nonDefaultAddress = this.addressList.find(item =>
    item.aid === this.currentAddressId && item.isDefault !== '1'
    );

    return !!nonDefaultAddress;
  }
  // 渲染单个地址项

  @Builder
  renderAddressItem(item: AddressType) {
    Column() {
      Row() {
        Column({ space: 4 }) {
          // 第一行：姓名、电话和默认标签（使用SpaceBetween布局）
          Row() {
            // 左边：姓名和电话
            Row() {
              Text(item.name)
                .fontSize(16)
                .fontWeight(FontWeight.Medium);
              Text(item.tel)
                .fontSize(16)
                .fontColor('#666')
                .margin({ left: 12 });
            }
            .justifyContent(FlexAlign.Start)

            // 右边：默认标签
            if (String(item.isDefault) === '1') {
              Text("默认")
                .fontSize(10)
                .padding({ left: 4, right: 4, top: 2, bottom: 2 })
                .backgroundColor($r('app.color.theme_color'))
                .fontColor(Color.White)
                .borderRadius(4)
            }
          }
          .justifyContent(FlexAlign.SpaceBetween)  // 关键：让左右两边分开
          .alignItems(VerticalAlign.Center)
          .width('100%')

          // 第二行：地址详情
          Text(`${item.province}${item.city}${item.county}${item.addressDetail}`)
            .fontSize(14)
            .fontColor('#666')
            .maxLines(2)
            .width('100%')
            .margin({ top: 4 });
        }
        .layoutWeight(1)
        .justifyContent(FlexAlign.Start)
      }
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .width('100%')
      .padding({ top: 12, bottom: 12 });

      Divider()
        .strokeWidth(1)
        .color('#F0F0F0');

      // 操作按钮行 - 只保留编辑和删除
      Row() {
        // 点击地址项选择当前地址（用于设置默认地址）
        Blank()
          .layoutWeight(1)
          .onClick(() => {
            this.currentAddressId = item.aid;
            console.info('🔥选中地址ID:', item.aid, '是否为默认:', item.isDefault);
          });

        Row() {
          Text('编辑')
            .fontSize(14)
            .fontColor('#666')
            .onClick(() => this.goToEditAddress(item));
          Text('删除')
            .fontSize(14)
            .fontColor('#FF4E4E')
            .margin({ left: 16 })
            .onClick(() => this.deleteAddress(item.aid));
        }
        .justifyContent(FlexAlign.End)
        .alignItems(VerticalAlign.Center)
      }
      .width('100%')
      .padding({ top: 8, bottom: 8 });
    }
    .width('100%')
    .backgroundColor(this.currentAddressId === item.aid ? '#F0F8FF' : Color.White)
    .borderRadius(8)
    .padding({ left: 12, right: 12 })
    .margin({ bottom: 12 })
    .onClick(() => {
      this.currentAddressId = item.aid;
      console.info('🔥选中地址ID:', item.aid, '是否为默认:', item.isDefault);
    });
  }

  // 拉取真实地址列表数据 - 简化版本
  private async loadAddressList() {
    if (!this.user_token) {
      console.error('🔥没有用户token');
      promptAction.showToast({ message: '请先登录' });
      this.onClose();
      return;
    }

    console.info('🔥开始加载地址列表，token=', this.user_token);
    this.isLoading = true;

    try {
      const res = await findAddress(this.user_token);
      console.info('🔥findAddress 接口响应状态:', res.responseCode);

      const result = res.result as AddressResponse;
      console.info('🔥地址列表响应code:', result.code);
      console.info('🔥地址列表响应msg:', result.msg);
      console.info('🔥地址列表响应result:', result.result);

      // 关键修正：判断 code === 20000
      if (result.code === 20000 || result.code === 9000) {
        if (result.result && Array.isArray(result.result)) {
          this.addressList = result.result;
          console.info(`🔥成功加载 ${this.addressList.length} 条地址`);

          if (this.addressList.length > 0) {
            console.info('🔥第一条地址数据:', JSON.stringify(this.addressList[0]));

            // 重置选中的地址ID
            this.currentAddressId = '';
          }
        } else {
          console.warn('🔥地址数据格式错误，不是数组');
          this.addressList = [];
          this.currentAddressId = '';
        }
      } else {
        console.error('🔥获取地址失败，code:', result.code, 'msg:', result.msg);
        this.addressList = [];
        this.currentAddressId = '';
        promptAction.showToast({ message: result.msg || '获取地址失败' });
      }
    } catch (err) {
      console.error('🔥拉取地址列表失败', err);
      this.addressList = [];
      this.currentAddressId = '';
      promptAction.showToast({ message: '网络错误，无法获取地址' });
    } finally {
      this.isLoading = false;
    }
  }

  private goToAddAddress() {
    console.info('🔥跳转到新增地址页面');
    router.pushUrl({
      url: 'pages/AddressPage',
      params: {
        fromAddressManager: 'true'
      }
    });
  }

  private goToEditAddress(item: AddressType) {
    console.info('🔥跳转到编辑地址页面，地址ID:', item.aid);
    console.info('🔥编辑地址数据:', JSON.stringify(item));

    // 确保所有需要的字段都传入
    router.pushUrl({
      url: 'pages/AddressPage',
      params: {
        aid: item.aid || '',
        name: item.name || '',
        tel: item.tel || '',
        province: item.province || '',
        city: item.city || '',
        county: item.county || '',
        addressDetail: item.addressDetail || '',
        postalCode: item.postalCode || '',
        isDefault: item.isDefault || '0',
        areaCode: item.areaCode || ''
      }
    });
  }

  private async setDefaultAddress(addressId: string) {
    console.info('🔥设置默认地址，地址ID:', addressId);

    // 检查是否已经是默认地址
    const address = this.addressList.find(item => item.aid === addressId);
    if (address && address.isDefault === '1') {
      promptAction.showToast({ message: '该地址已是默认地址' });
      return;
    }

    try {
      const res = await setDefaultAddress(this.user_token, addressId);
      const result: ApiResponse = res.result as ApiResponse;

      if (result.code === 9000) {
        promptAction.showToast({ message: '已设为默认地址' });
        // 清空选中的地址ID
        this.currentAddressId = '';
        // 刷新地址列表
        emitter.emit(this.ADDRESS_REFRESH_EVENT, {});
      } else {
        promptAction.showToast({ message: result.msg ?? '设置默认地址失败' });
      }
    } catch (err) {
      console.error('🔥设置默认地址失败', err);
      promptAction.showToast({ message: '网络错误，设置失败' });
    }
  }

  private async deleteAddress(addressId: string) {
    console.info('🔥删除地址，地址ID:', addressId);
    promptAction.showDialog({
      title: '确认删除',
      message: '删除后将无法恢复，是否确认？',
      buttons: [
        {
          text: '取消',
          color: '#999999'
        },
        {
          text: '删除',
          color: '#FF4E4E'
        }
      ]
    }).then(async (result) => {
      if (result.index === 1) {
        try {
          const res = await deleteAddress(this.user_token, addressId);
          const data: ApiResponse = res.result as ApiResponse;

          if (data.code === 9000) {
            promptAction.showToast({ message: '地址已删除' });
            // 如果删除的是当前选中的地址，清空选中状态
            if (this.currentAddressId === addressId) {
              this.currentAddressId = '';
            }
            emitter.emit(this.ADDRESS_REFRESH_EVENT, {});
          } else {
            promptAction.showToast({ message: data.msg ?? '删除地址失败' });
          }
        } catch (err) {
          console.error('🔥删除地址失败', err);
          promptAction.showToast({ message: '网络错误，删除失败' });
        }
      }
    });
  }

  setOnClose(callback: () => void) {
    this.onClose = callback;
  }
}