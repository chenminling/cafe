import { LengthMetrics, router } from '@kit.ArkUI'
import { clearStorage, getStorage, saveStorage } from '../utils/storage'
// 导入接口
import { searchProduct } from '../api/api';
// 导入类型约束
import {searchProductItem} from "../model/model"


// index.ets
@Entry
@Component
struct SearchPage {
  private search_history_key = "search_history";
  // 搜索历史记录列表
  @State search_history_list: string[] = [];
  // 搜索商品列表
  @State search_product_list: searchProductItem[] = [];
  // 是否显示历史记录列表
  @State is_show_history : boolean = false;
  // 输入框的值
  @State search_input_val: string = "";

  // 生命周期函数 -- 页面即将显示
  aboutToAppear(){

    // 获取到 搜索历史记录  【咖啡， 拿铁， 奶茶】
    this.search_history_list = getStorage(this.search_history_key) as string[];
    // 根据数组长度决定是否显示历史记录
    this.is_show_history = Boolean(this.search_history_list.length);
    console.log("搜索历史记录 =>", JSON.stringify(this.search_history_list));

    // 显示默认商品
    this.getSearchProduct("糖");
  }

  // 自定义函数 -- 通过关键字搜索商品的接口
  private getSearchProduct(keyword:string){
    searchProduct(keyword).then( res=>{
      // 拿到结果
      let search_product_list: searchProductItem[] = Object(res).result.result;
      // 赋值给状态遍历
      this.search_product_list = search_product_list;
      console.log(`${keyword} =>`, JSON.stringify( this.search_product_list ))
    })
  }

  build() {
    Column() {

      // 1. 顶部搜索
      Row({space: 15}){
        Text("< 返回")
          .onClick( ()=>{
            // 返回上一页
            router.back()
          })

        // 搜索栏
        Search({placeholder: "请输入关键字", value: $$this.search_input_val})
          .layoutWeight(1)
          .height(40)
          .padding({ left: 10, right: 10 })
          .onSubmit( (str: string)=>{
            console.log("输入框的值 =>", str)

            // 用搜索关键字 获取 商品
            this.getSearchProduct(str);

            // 查找原历史记录是否有这个关键字   indexOf() 在数组中查找元素， 找得到返回第一个匹配元素的下标， 找不到返回-1
            // 【咖啡， 拿铁， 奶茶】.indexOf(奶茶)  => 2  找得到返回下标
            // 【咖啡， 拿铁， 奶茶】.indexOf(可乐)  => -1  找不到返回-1
            let idx = this.search_history_list.indexOf(str);
            // 如果当前关键字 在数组中已经存在
            if(idx != -1){
              // 删掉旧的记录
              this.search_history_list.splice(idx,1)
            }

            // 把搜索框的值， 插入到 历史记录数组 的头部
            // unshift： 把元素插入到数组头部
            this.search_history_list.unshift(str);
            // 显示 历史记录 内容
            this.is_show_history = true;
            console.log("修改后的历史记录", JSON.stringify(this.search_history_list))

            // 把搜索框的值 存入preferences 做持久化存储
            let key = this.search_history_key;
            let val: string[] = this.search_history_list;
            // 持久化存储
            saveStorage(key, val)
          })
        Text("取消")
      }
      .backgroundColor(Color.White)
      .padding({left: 10, right: 10})

      // 2. 有历史记录才会显示 历史记录模块
      if(this.is_show_history){
        Column(){
          // a.历史记录标签
          Flex({
            wrap: FlexWrap.Wrap, // 放不下 换行
            space: {
              main: LengthMetrics.vp(10), // 主轴间距
              cross: LengthMetrics.vp(10), // 交叉轴间距
            }
          }) {
            ForEach(this.search_history_list, (item:string, index:number)=>{
              Text(`${item} x`)
                .padding(10)
                .backgroundColor(0xdddddd)
                .fontSize(14)
                .fontColor(Color.Black)
                .onClick( ()=>{
                  // item 是当前点击的 搜索记录文本
                  this.search_input_val = item;

                   // 点击标签, 搜索当前商品
                   this.getSearchProduct(item)

                  // 删除当前点击的历史记录
                   this.search_history_list.splice(index, 1)
                  // 把当前点击的标签, 存入数组头部
                  this.search_history_list.unshift(item)
                  // 持久化存储 搜索历史
                  saveStorage(this.search_history_key, this.search_history_list)
                })
            })
          }
          .margin({ top: 10, bottom: 10 })

          // b. 清除搜索历史的按钮
          Button('清除所有搜索历史')
            .onClick(() => {
              // 清除所有历史记录
              clearStorage()
              // 初始化历史记录列表
              this.search_history_list = [];
              // 不显示 历史记录 页面内容
              this.is_show_history = false;
            })
            .width('60%')
            .height(40)
            .backgroundColor("#ddd")
            .fontColor(Color.Black)
            .margin({ top: 20, bottom: 10 })
        }
        .width("100%")
        .backgroundColor(Color.White)
        .padding(10)
      }


      // 3. 商品列表
      Scroll(){
          Column(){
            // 3. 商品列表 flex布局容器组件
            Flex({
              wrap: FlexWrap.Wrap // 定义如何换行
            }){
              // 根据商品数组列表, 遍历商品的每一项
              ForEach(this.search_product_list, (item: searchProductItem, index:number) =>{
                // 每一个商品
                Column(){
                  Image(item.smallImg)
                    .width("100%")
                    .height(165)
                    .margin({bottom: 10})
                  Text(item.name)
                    .fontSize(18)
                  Text(item.enname)
                    .fontColor($r("app.color.unselected_text_color"))
                    .maxLines(1)
                    .textOverflow({overflow: TextOverflow.Ellipsis})
                  Text("¥"+item.price)
                    .fontColor(Color.Red)
                }
                .width("calc(50% - 5vp)")
                .margin({
                  right: index % 2 == 0 ? 10 : 0, // 只有左边的商品需要右外边距
                  bottom: 10
                })
                .padding({bottom: 10})
                .alignItems(HorizontalAlign.Start) // 交叉轴左对齐
                .backgroundColor(Color.White)
                .onClick(()=>{
                  router.pushUrl({
                    url: "pages/DetailPage",
                    params: {
                      pid: item.pid
                    }
                  })
                })
              })
            }
            .padding(10)
          }
          // 如果商品小于3个， 不需要滚动， 设置Columu的高度为 100%
          // 如果商品3个或以上， 需要滚动， 不设置Columu的高度， 让它由商品撑开
            .height(this.search_product_list.length < 3 ? "100%" : "" );
      }
      .width("100%")
      .height(this.is_show_history ? "calc(100% - 222.33vp)" : "calc(calc(100% - 56vp))")
      .backgroundColor(0xefefef)

    }
    .height("100%")
    .backgroundColor("#efefef")
  }
}
