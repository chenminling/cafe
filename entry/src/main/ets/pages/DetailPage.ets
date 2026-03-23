// 数据接口
import {
  productDetail, toggleLike, findLike, addShopcart, shopcartRows
} from '../api/api';

// 数据接口的类型约束
import {
  productDetailType, product_rule, product_rule_item
} from "../model/model";
import { promptAction, router } from '@kit.ArkUI';
import { getStorage } from '../utils/storage';
import emitter from '@ohos.events.emitter'; // 添加导入

@Entry
@Component
struct DetailPage {
  // 商品详情
  @State product_detail: productDetailType[] = [];
  // 商品规格
  @State product_rule: product_rule = {}; // TODO... 构建商品规格
  // 商品是否有被收藏
  @State is_like: boolean = false;
  // 商品数量
  @State count: string = "1";
  // 购物车商品条目
  @State badge_count: number = 0;

  // 商品id
  private pid: string = ""; // 水果冰
  // 用户的token
  private user_token: string = "";

  // 生命周期 -- 页面加载之前执行的方法
  aboutToAppear() {
    // router.getParams() 获取路由参数
    let params: object = router.getParams();
    // console.log("路由参数 =>", JSON.stringify(params) )
    // 通过路由参数获取商品id
    this.pid = Object(params).pid || "fruit_tea005"; // Todo.. 调试详情页用的固定pid

    // 获取用户的token (有token就有登录, 没有token就没有登录)
    this.user_token = getStorage("user_token") as string;
    console.log("用户token =>", this.user_token)

    // 获取商品详情
    this.getProductDetailByPid();
    // 查看当前的商品是否被收藏
    this.findCurrentProductIsLike();
    // 查看购物袋商品条目
    this.findShopcartRows();
  }

  // 自定义方法 -- 通过id获取商品详情
  private getProductDetailByPid() {
    productDetail(this.pid)
      .then(res => {
        this.product_detail = Object(res).result.result;
        console.log("获取到商品详情 =>", JSON.stringify(this.product_detail))

        //要配置的商品规格
        let rule_arr: string[] = ["tem", "milk", "sugar", "cream"];
        // 构建商品规格的对象 （不是状态变量）
        let product_rule: product_rule = {};

        // 遍历数组， 在商品详情中， 剔除无效的商品配置
        for (const item of rule_arr) {
          // 排除掉空字符串的配置
          if (Object(this.product_detail[0])[item]) {
            // 当前有效的商品规格 （小对象）
            let obj: product_rule_item = {};
            // "milk_desc": "奶",
            obj.desc = Object(this.product_detail[0])[item+"_desc"]; // 规格左边描述
            obj.idx = 0; // 默认选中的规格索引
            obj.arr = Object(this.product_detail[0])[item].split("/"); // 规格右边的按钮， 是一个数组
            // console.log("小规格对象 =>", JSON.stringify(obj))
            // 把小规格对象， 存入大的对象中
            Object(product_rule)[item] = obj;
          }
        }
        // 把局部变量， 赋值给 状态变量
        this.product_rule = product_rule;
        console.log("大对象 =>", JSON.stringify(product_rule))

      })
  }
  // 自定义方法 -- 查看当前商品是否被收藏
  private findCurrentProductIsLike() {
    // 只有已经登录, 才可以查看当前商品是否被这个用户收藏了
    if (this.user_token.length) {
      findLike(this.pid, this.user_token)
        .then(res => {
          this.is_like = Boolean(Object(res).result.result.length)
          console.log("当前的商品是否被收藏 =>", this.is_like)
        })
    }
  }
  // 自定义方法 -- 查看购物袋的商品条数
  private findShopcartRows(){
    // 只有已经登录, 才可以查看当前商品是否被这个用户收藏了
    if (this.user_token.length) {
      shopcartRows(this.user_token)
        .then(res=>{
          console.log("购物袋商品条目 =>", JSON.stringify(Object(res).result))
          this.badge_count = Object(res).result.result;
        })
    }
  }

  build() {
    Column() {
      // 1. 顶部导航
      Row() {
        Text("< 返回")
          .position({
            left: 0,
            top: 0
          })
          .zIndex(9)
          .height(56)
          .fontColor($r("app.color.theme_color"))
          .onClick(() => {
            router.back()
          })

        Text("商品详情")
          .width("100%")
          .fontSize(18)
          .textAlign(TextAlign.Center)
          .zIndex(0)
      }
      .height(56)
      .backgroundColor(Color.White)
      .padding({ left: 10, right: 10 })

      Scroll() {
        Column() {
          // 2. 图片
          Image(this.product_detail[0]?.small_img)
            .width("100%")
            .height(300)

          // 3. 商品名称和价格
          Row() {
            // 左边
            Column() {
              Text(this.product_detail[0]?.name)
              Text(this.product_detail[0]?.enname)
            }.alignItems(HorizontalAlign.Start)

            // 右边
            // Text("￥" + this.product_detail[0]?.price)
            //   .fontColor(Color.Red)
            Text("￥" + this.product_detail[0]?.price)
              .fontColor(Color.Red)
          }
          .width("100%")
          .justifyContent(FlexAlign.SpaceBetween)
          .padding(10)

          // 4. 商品规格
          Column({ space: 12 }) {
            // Object.keys(对象) => 获取规格对象的key组成的数组：["cream", "tem"]
            // 遍历数组: 渲染每一行规格
            ForEach(Object.keys(this.product_rule), (item: string) => {
              Row({ space: 20 }) {
                // 左边的描述
                Text(Object(this.product_rule)[item].desc)
                  .fontSize(16)
                  .width(40)

                // 右边的按钮
                Row() {
                  ForEach(Object(this.product_rule)[item].arr, (ele: string, index: number) => {
                    Button(ele)
                      .width(72)
                      .height(26)
                      .padding(0)
                      .backgroundColor(Object(this.product_rule)[item].idx == index ? $r("app.color.theme_color") :
                        "#ddd")
                      .fontColor(Object(this.product_rule)[item].idx == index ? Color.White : "#333")
                      .fontSize(12)
                      .margin({ right: 10 })
                      .onClick(() => {
                        Object(this.product_rule)[item].idx = index;
                        console.log("当前选中的子对象的索引=>", Object(this.product_rule)[item].idx);

                        // 状态变量只会处理 "引用类型" 第一层的属性变化，  第二层以上的属性变化不会驱动视图更新
                        let temp_str = JSON.stringify(Object(this.product_rule)[item]); // 序列化: 把对象序列化成字符串
                        Object(this.product_rule)[item] = JSON.parse(temp_str); // 反序列化： 把字符串序列化成对象
                      })

                  })
                }
              }
            })
          }
          .width("100%")
          .margin({ top: 30 })
          .padding({ left: 10, right: 10 })
          .alignItems(HorizontalAlign.Start)

          // 5. 商品数量/步进器
          Row() {
            Text("选择数量")
            // 步进器
            Row({ space: 10 }) {
              Button("-")
                .width(24)
                .height(24)
                .padding(0)
                .backgroundColor(Color.White)
                .fontColor(Color.Red)
                .border({
                  width: 1,
                  color: Color.Red,
                  style: BorderStyle.Solid
                })
                .type(ButtonType.Circle)
                .onClick(() => {
                  // 数量减
                  let i = Number(this.count)
                  // 边界控制， 小于1就等于1， 否则正常
                  this.count = --i < 1 ? "1" : String(i);
                })

              TextInput({ text: $$this.count })
                .width(50)
                .type(InputType.Number)
                .textAlign(TextAlign.Center)
                .backgroundColor(Color.White)
                .padding(0)
                .onChange((v: string) => {
                  // 切掉头部的数字0
                  if (new RegExp(/^0/).test(v)) {
                    v = v.slice(1);
                  }
                  this.count = v;
                })
                // 如果输入框失去焦点，没有数量，数量初始化为1
                .onBlur(() => {
                  this.count = this.count == "" ? "1" : this.count;
                  // TODO..加入购物车 => 添加接口 规格
                })

              Button("+")
                .width(24)
                .height(24)
                .padding(0)
                .backgroundColor(Color.Red)
                .type(ButtonType.Circle)
                .onClick(() => {
                  // 数量+
                  let i = Number(this.count);
                  this.count = String(++i);
                })
            }
          }
          .width("100%")
          .padding({
            left: 10,
            right: 10,
            top: 20,
            bottom: 20
          })
          .justifyContent(FlexAlign.SpaceBetween)
          .margin({ top: 20, bottom: 20 })
          .border({
            width: { top: 1, bottom: 1 },
            color: "#ddd"
          })

          // 6. 商品描述
          Column() {
            Text("商品描述")
              .padding({ top: 10, bottom: 10 })
            Text(this.product_detail[0]?.desc)
          }
          .width("100%")
          .alignItems(HorizontalAlign.Start)

        }
      }
      .height("calc(100% - 111vp)")
      .padding({ bottom: 30 })

      // 6. 底部按钮
      Row({ space: 10 }) {
        // 徽标
        Badge({
          count: this.badge_count,
          style:{
            badgeSize: 14,
            fontSize: 10,
            badgeColor: "#FA2A2D"
          },
          position: { x:30, y:0 }
        }){
          Column() {
            Image($r("app.media.shopbag")).width(20)
            Text("购物袋")
          }.onClick(()=>{
            // 跳转到购物车页面
            router.pushUrl({
              url: "pages/Index",
              params: {
                tabIndex: 2 // 购物车是第三个tab
              }
            })
          })
        }

        Column() {
          Image(this.is_like ? $r("app.media.like") : $r("app.media.like_o")).width(20)
          Text("收藏")
        }.onClick(() => {
          // 如果没有登录，去登录
          if (!this.user_token.length) {
            // 显示吐司
            promptAction.showToast({
              message: "还未登录， 请先登录"
            })
            // 去登录页
            router.pushUrl({
              url: "pages/LoginPage"
            })
          }
          // 登录了
          else {
            toggleLike(this.is_like, this.pid, this.user_token)
              .then(res => {
                if (Object(res).result.code == 800 || Object(res).result.code == 900) {
                  this.is_like = !this.is_like;

                  // 显示相应的提示
                  if (this.is_like) {
                    promptAction.showToast({ message: "已添加到收藏" });
                  } else {
                    promptAction.showToast({ message: "已取消收藏" });
                  }

                  // 关键：发送事件通知收藏页面刷新
                  emitter.emit({
                    eventId: 1001, // 使用 1001 作为收藏事件ID
                    priority: emitter.EventPriority.HIGH
                  }, {
                    data: {
                      action: this.is_like ? 'add' : 'remove',
                      pid: this.pid
                    }
                  });
                } else {
                  promptAction.showToast({ message: Object(res).result.msg || "操作失败" });
                }
              })
              .catch((error:Error) => {
                console.error("收藏操作失败:", error);
                promptAction.showToast({ message: "网络错误" });
              })
          }
        })
        Button("加入购物袋")
          .layoutWeight(1)
          .backgroundColor($r("app.color.theme_color"))
          .onClick( ()=>{
            // 如果没有登录， 不能加入购物车， 跳转到登录页面
            if(!this.user_token.length){
              promptAction.showToast({
                message: "还未登录，请先登录"
              })
              router.pushUrl({
                url: "pages/LoginPage"
              })
            }
            // 如果登陆了
            else{
              // 加入购物车 pid count rule token

              // rule: 冰/默认奶油
              let rule_str: string = "";
              // 遍历规格对象
              for (let item of Object.keys(this.product_rule)) {
                let arr: string[] = Object(this.product_rule)[item].arr; // 当前规格的数组
                let idx: number = Object(this.product_rule)[item].idx; // 当前规格选中的下标
                rule_str += arr[idx] + "/";
              }
              // 去掉最后一个 /
              rule_str = rule_str.slice(0,-1)
              console.log("当前选中的规格 =>", rule_str)

              // 添加购物车
              addShopcart(this.pid, this.count, rule_str, this.user_token)
                .then( res=>{
                  console.log("添加购物车的结果 =>", JSON.stringify(Object(res).result));
                  // 1添加商品， 0增加数量

                  // ********** 添加在这里 **********
                  if(Object(res).result.status == 1){
                    console.log("11")
                    this.badge_count++;
                    promptAction.showToast({
                      message: "添加商品成功！返回后请点击底部购物车查看"
                    })


                    // 等1.5秒再返回菜单页
                    setTimeout(() => {
                      router.back()
                    }, 1500)  // 增加一点时间让用户看到提示

                  }else if(Object(res).result.status == 0){
                    console.log("22")
                    promptAction.showToast({
                      message: "商品数量增加！返回后请点击底部购物车查看"
                    })

                    // 等1.5秒再返回菜单页
                    setTimeout(() => {
                      router.back()
                    }, 1500)
                  }
                  // ******************************

                })
            }
          })
        // 加入购物袋按钮 - 修复版本
        // Button("加入购物袋")
        //   .layoutWeight(1)
        //   .backgroundColor($r("app.color.theme_color"))
        //   .onClick(() => {
        //     // 如果没有登录， 不能加入购物车， 跳转到登录页面
        //     if(!this.user_token.length){
        //       promptAction.showToast({
        //         message: "还未登录，请先登录"
        //       })
        //       router.pushUrl({
        //         url: "pages/LoginPage"
        //       })
        //       return
        //     }
        //     // 如果登陆了
        //     else{
        //       // 加入购物车 pid count rule token
        //
        //       // rule: 冰/默认奶油
        //       let rule_str: string = "";
        //       // 遍历规格对象
        //       for (let item of Object.keys(this.product_rule)) {
        //         let arr: string[] = Object(this.product_rule)[item].arr; // 当前规格的数组
        //         let idx: number = Object(this.product_rule)[item].idx; // 当前规格选中的下标
        //         rule_str += arr[idx] + "/";
        //       }
        //       // 去掉最后一个 /
        //       rule_str = rule_str.slice(0,-1)
        //       console.log("当前选中的规格 =>", rule_str)
        //
        //       // 添加购物车
        //       addShopcart(this.pid, this.count, rule_str, this.user_token)
        //         .then(res => {
        //           console.log("添加购物车的结果 =>", JSON.stringify(Object(res).result));
        //           // 1添加商品， 0增加数量
        //           if(Object(res).result.status == 1){
        //             console.log("11")
        //             this.badge_count++;
        //             promptAction.showToast({
        //               message: "添加商品成功"
        //             })
        //
        //             // 关键：延迟1秒后自动返回菜单页
        //             setTimeout(() => {
        //               router.back();
        //             }, 1000);
        //
        //           }else if(Object(res).result.status == 0){
        //             console.log("22")
        //             promptAction.showToast({
        //               message: "商品数量增加"
        //             })
        //
        //             // 也可以延迟返回
        //             setTimeout(() => {
        //               router.back();
        //             }, 1000);
        //           }
        //         })
        //     }
        //   })
      }

      .width("100%")
      .height(45)
      .padding({ left: 10, right: 10, top: 10 })
    }
  }
}