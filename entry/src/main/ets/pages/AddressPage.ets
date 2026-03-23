// AddressPage.ets
import { router, promptAction } from '@kit.ArkUI';
import { getStorage } from '../utils/storage';
import { addAddress } from '../api/api';
import { http } from '@kit.NetworkKit';
import { AddAddressResponse, DivisionApiResponse, DivisionItem } from '../model/model';

@Entry
@Component
export struct AddressPage {
  private user_token: string = getStorage('user_token') as string;

  @State name: string = ''
  @State tel: string = ''
  @State province: string = ''
  @State city: string = ''
  @State county: string = ''
  @State detail: string = ''
  @State postalCode: string = ''
  @State isDefault: string = '0' // 默认不是默认地址

  @State showAreaSheet: boolean = false
  @State provinceList: DivisionItem[] = []
  @State cityList: DivisionItem[] = []
  @State countyList: DivisionItem[] = []
  @State currentLevel: 1 | 2 | 3 = 1

  // 本地地区数据 - 修正错误
  private localAreaData: Record<number, DivisionItem[]> = {
    // 省份数据
    0: [ // 0 表示顶级
      { level: 1, division_code: 110000, division_name: '北京市' },
      { level: 1, division_code: 310000, division_name: '上海市' },
      { level: 1, division_code: 440000, division_name: '广东省' },
      { level: 1, division_code: 130000, division_name: '河北省' },
      { level: 1, division_code: 330000, division_name: '浙江省' },
      { level: 1, division_code: 320000, division_name: '江苏省' }
    ],
    // 北京市 -> 区
    110000: [
      { level: 2, division_code: 110101, division_name: '东城区' },
      { level: 2, division_code: 110102, division_name: '西城区' },
      { level: 2, division_code: 110105, division_name: '朝阳区' },
      { level: 2, division_code: 110106, division_name: '丰台区' },
      { level: 2, division_code: 110107, division_name: '石景山区' },
      { level: 2, division_code: 110108, division_name: '海淀区' }
    ],
    // 上海市 -> 区
    310000: [
      { level: 2, division_code: 310101, division_name: '黄浦区' },
      { level: 2, division_code: 310104, division_name: '徐汇区' },
      { level: 2, division_code: 310105, division_name: '长宁区' },
      { level: 2, division_code: 310106, division_name: '静安区' },
      { level: 2, division_code: 310107, division_name: '普陀区' }
    ],
    // 广东省 -> 市
    440000: [
      { level: 2, division_code: 440100, division_name: '广州市' },
      { level: 2, division_code: 440300, division_name: '深圳市' },
      { level: 2, division_code: 440400, division_name: '珠海市' },
      { level: 2, division_code: 440600, division_name: '佛山市' },
      { level: 2, division_code: 441900, division_name: '东莞市' }
    ],
    // 河北省 -> 市（包含石家庄市）
    130000: [
      { level: 2, division_code: 130100, division_name: '石家庄市' },
      { level: 2, division_code: 130200, division_name: '唐山市' },
      { level: 2, division_code: 130300, division_name: '秦皇岛市' },
      { level: 2, division_code: 130400, division_name: '邯郸市' }
    ],
    // 广州市 -> 区
    440100: [
      { level: 3, division_code: 440103, division_name: '荔湾区' },
      { level: 3, division_code: 440104, division_name: '越秀区' },
      { level: 3, division_code: 440105, division_name: '海珠区' },
      { level: 3, division_code: 440106, division_name: '天河区' },
      { level: 3, division_code: 440111, division_name: '白云区' }
    ],
    // 深圳市 -> 区
    440300: [
      { level: 3, division_code: 440303, division_name: '罗湖区' },
      { level: 3, division_code: 440304, division_name: '福田区' },
      { level: 3, division_code: 440305, division_name: '南山区' },
      { level: 3, division_code: 440306, division_name: '宝安区' },
      { level: 3, division_code: 440307, division_name: '龙岗区' }
    ],
    // 石家庄市 -> 区
    130100: [
      { level: 3, division_code: 130102, division_name: '长安区' },
      { level: 3, division_code: 130104, division_name: '桥西区' },
      { level: 3, division_code: 130105, division_name: '新华区' },
      { level: 3, division_code: 130107, division_name: '井陉矿区' },
      { level: 3, division_code: 130108, division_name: '裕华区' }
    ]
  };

  private async loadProvince() {
    console.info('🔥loadProvince 被调用');

    try {
      // 先尝试使用本地数据（避免API问题）
      this.useLocalProvinceData();

      // 也可以同时尝试API（可选）
      // await this.loadProvinceFromAPI();
    } catch (err) {
      console.error('🔥加载省份数据失败', err);
    }
  }

  private useLocalProvinceData() {
    console.info('🔥使用本地省份数据');
    this.provinceList = this.localAreaData[0] || [];
    this.cityList = [];
    this.countyList = [];
    this.currentLevel = 1;
    console.info('🔥省份数据:', this.provinceList);
  }

  private async loadProvinceFromAPI() {
    let httpRequest = http.createHttp();
    try {
      const response = await httpRequest.request(
        `https://api.apihubs.cn/administrativeDivision/get?levels=1`,
        { method: http.RequestMethod.GET }
      );

      if (response.responseCode === 200) {
        const result: DivisionApiResponse = JSON.parse(response.result.toString()) as DivisionApiResponse;
        if (result.code === 0) {
          this.provinceList = result.data.list.filter((item) => item.level === 1);
          console.info('🔥API省份数据:', this.provinceList);
        }
      }
    } catch (err) {
      console.error('🔥API加载省份数据失败', err);
    } finally {
      httpRequest?.destroy();
    }
  }

  // 获取城市数据
  private async loadCity(provinceCode: number) {
    console.info('🔥loadCity 被调用，省份代码:', provinceCode);

    // 使用本地数据
    this.cityList = this.localAreaData[provinceCode]?.filter(item => item.level === 2) || [];
    this.countyList = []; // 清空区县

    console.info('🔥城市数据:', this.cityList);

    if (this.cityList.length > 0) {
      this.currentLevel = 2;
    } else {
      // 如果没有城市数据，直接关闭选择
      console.warn('🔥该省份没有城市数据');
      this.showAreaSheet = false;
    }
  }

  // 获取区县数据
  private async loadCounty(cityCode: number) {
    console.info('🔥loadCounty 被调用，城市代码:', cityCode);

    // 使用本地数据
    this.countyList = this.localAreaData[cityCode]?.filter(item => item.level === 3) || [];

    console.info('🔥区县数据:', this.countyList);

    if (this.countyList.length > 0) {
      this.currentLevel = 3;
    } else {
      // 如果没有区县数据，可能是直辖市（北京、上海等），直接关闭选择
      console.info('🔥该城市没有区县数据，可能是直辖市');
      this.showAreaSheet = false;
    }
  }

  private doSave() {
    console.info('🔥保存地址 - 检查数据:', {
      name: this.name,
      tel: this.tel,
      province: this.province,
      city: this.city,
      county: this.county,
      detail: this.detail,
      postalCode: this.postalCode
    });

    // 更详细的验证
    if (!this.name || this.name.trim().length === 0) {
      promptAction.showToast({ message: '请输入姓名' });
      return;
    }

    if (!this.tel || this.tel.trim().length === 0) {
      promptAction.showToast({ message: '请输入手机号' });
      return;
    }

    if (!/^1[3-9]\d{9}$/.test(this.tel)) {
      promptAction.showToast({ message: '请输入正确的手机号' });
      return;
    }

    if (!this.province || this.province.trim().length === 0) {
      promptAction.showToast({ message: '请选择省份' });
      return;
    }

    if (!this.city || this.city.trim().length === 0) {
      promptAction.showToast({ message: '请选择城市' });
      return;
    }

    if (!this.county || this.county.trim().length === 0) {
      promptAction.showToast({ message: '请选择区县' });
      return;
    }

    if (!this.detail || this.detail.trim().length === 0) {
      promptAction.showToast({ message: '请输入详细地址' });
      return;
    }

    console.info('🔥所有数据验证通过，开始保存...');

    addAddress(
      this.user_token,
      this.name,
      this.tel,
      this.province,
      this.city,
      this.county,
      this.detail,
      '000000',
      this.postalCode || '000000',
      this.isDefault
    ).then((res: http.HttpResponse) => {
      const result = res.result as AddAddressResponse;
      console.info('🔥保存地址响应:', result);

      if (result.code === 9000) {
        promptAction.showToast({ message: '保存成功' });
        router.back();
      } else {
        promptAction.showToast({ message: result.msg ?? '保存失败' });
      }
    }).catch((err: Error) => {
      console.error('保存地址失败', err);
      promptAction.showToast({ message: '网络错误' });
    });
  }

  @Builder
  areaSheetBuilder() {
    Column() {
      Row() {
        Text('选择地区')
          .fontSize(16)
          .fontWeight(FontWeight.Medium);
        Blank();
        Text('✕')
          .fontSize(20)
          .onClick(() => {
            this.showAreaSheet = false;
          });
      }
      .width('100%')
      .padding(12);

      Row() {
        Text(this.province || '请选择省份')
          .fontColor(this.currentLevel === 1 ? Color.Black : '#999')
          .onClick(() => {
            this.currentLevel = 1;
          });

        if (this.province) {
          Text(' > ')
            .fontColor('#ccc');
          Text(this.city || '请选择城市')
            .fontColor(this.currentLevel === 2 ? Color.Black : '#999')
            .onClick(() => {
              if (this.province) {
                this.currentLevel = 2;
                this.county = ''; // 清空区县
              }
            });
        }

        if (this.city) {
          Text(' > ')
            .fontColor('#ccc');
          Text(this.county || '请选择区县')
            .fontColor(this.currentLevel === 3 ? Color.Black : '#999');
        }
      }
      .padding(12);

      List() {
        if (this.currentLevel === 1) {
          ForEach(this.provinceList, (item: DivisionItem) => {
            ListItem() {
              Text(item.division_name)
                .fontSize(15)
                .width('100%')
                .padding(12)
                .onClick(() => {
                  console.info('🔥选择了省份:', item.division_name, '代码:', item.division_code);
                  this.province = item.division_name;
                  this.city = '';
                  this.county = '';
                  this.loadCity(item.division_code);
                });
            }
          }, (item: DivisionItem) => item.division_code.toString());
        } else if (this.currentLevel === 2) {
          ForEach(this.cityList, (item: DivisionItem) => {
            ListItem() {
              Text(item.division_name)
                .fontSize(15)
                .width('100%')
                .padding(12)
                .onClick(() => {
                  console.info('🔥选择了城市:', item.division_name, '代码:', item.division_code);
                  this.city = item.division_name;
                  this.county = '';
                  this.loadCounty(item.division_code);
                });
            }
          }, (item: DivisionItem) => item.division_code.toString());
        } else if (this.currentLevel === 3) {
          ForEach(this.countyList, (item: DivisionItem) => {
            ListItem() {
              Text(item.division_name)
                .fontSize(15)
                .width('100%')
                .padding(12)
                .onClick(() => {
                  console.info('🔥选择了区县:', item.division_name);
                  this.county = item.division_name;
                  this.showAreaSheet = false;
                });
            }
          }, (item: DivisionItem) => item.division_code.toString());
        } else {
          ListItem() {
            Column() {
              Text('暂无数据')
                .fontSize(14)
                .fontColor('#999');
            }
            .width('100%')
            .height(200)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center);
          }
        }
      }
      .layoutWeight(1)
      .width('100%');
    }
    .width('100%')
    .height('100%')
    .backgroundColor(Color.White);
  }

  build() {
    Column({ space: 12 }) {
      Row() {
        Text('＜ 返回')
          .onClick(() => router.back());
        Text('新增地址')
          .layoutWeight(1)
          .textAlign(TextAlign.Center);
        Text('✕')
          .onClick(() => router.back());
      }
      .width('100%')
      .padding(12);

      TextInput({ placeholder: '请输入姓名', text: $$this.name })
        .width('100%')
        .height(44)
        .backgroundColor('#f8f8f8')
        .borderRadius(4)
        .padding({ left: 12, right: 12 })
        .onChange((val: string) => {
          this.name = val;
        });

      TextInput({ placeholder: '请输入手机号', text: $$this.tel })
        .width('100%')
        .height(44)
        .backgroundColor('#f8f8f8')
        .borderRadius(4)
        .padding({ left: 12, right: 12 })
        .type(InputType.PhoneNumber)
        .maxLength(11)
        .onChange((val: string) => {
          this.tel = val;
        });

      // 地区选择
      Row({ space: 0 }) {
        Stack() {
          if (this.province || this.city || this.county) {
            Text(`${this.province} ${this.city} ${this.county}`)
              .fontSize(14)
              .fontColor(Color.Black);
          } else {
            Text('请选择省/市/区')
              .fontSize(14)
              .fontColor('#999');
          }
        }
        .alignContent(Alignment.Start)
        .width('100%')
        .height('100%');

        // Image($r('app.media.arrow_right'))
        //   .width(16)
        //   .height(16)
        //   .margin({ right: 8 });
      }
      .width('100%')
      .height(44)
      .backgroundColor('#f8f8f8')
      .borderRadius(4)
      .padding({ left: 12, right: 12 })
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .onClick(() => {
        console.info('🔥点击地区选择');
        this.loadProvince();
        this.showAreaSheet = true;
      });

      TextInput({ placeholder: '请输入详细地址（街道、小区、楼栋号等）', text: $$this.detail })
        .width('100%')
        .height(88)
        .backgroundColor('#f8f8f8')
        .borderRadius(4)
        .padding({ left: 12, right: 12, top: 12, bottom: 12 })
        .maxLines(3) // 修正：用 maxLines 而不是 multiline
        .onChange((val: string) => {
          this.detail = val;
        });

      TextInput({ placeholder: '邮政编码（选填）', text: $$this.postalCode })
        .width('100%')
        .height(44)
        .backgroundColor('#f8f8f8')
        .borderRadius(4)
        .padding({ left: 12, right: 12 })
        .maxLength(6)
        .onChange((val: string) => {
          this.postalCode = val;
        });

      // 默认地址选项
      Row() {
        Text('设为默认地址')
          .fontSize(14)
          .fontColor('#333');

        Toggle({ type: ToggleType.Checkbox, isOn: this.isDefault === '1' }) // 修正：移除 $$this，直接使用 this.isDefault
          .onChange((isOn: boolean) => {
            this.isDefault = isOn ? '1' : '0';
          })
          .margin({ left: 8 });
      }
      .width('100%')
      .justifyContent(FlexAlign.SpaceBetween)
      .alignItems(VerticalAlign.Center)
      .padding({ top: 8, bottom: 8 });

      Button('保存地址')
        .width('90%')
        .height(48)
        .backgroundColor($r('app.color.theme_color'))
        .fontColor(Color.White)
        .borderRadius(24)
        .margin({ top: 20 })
        .onClick(() => this.doSave());
    }
    .width('100%')
    .height('100%')
    .padding(12)
    .bindSheet($$this.showAreaSheet, this.areaSheetBuilder(), {
      height: '60%',
      showClose: false
    });
  }
}