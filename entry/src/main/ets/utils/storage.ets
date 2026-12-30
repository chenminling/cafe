// 数据持久化存储
// 用户首选项为应用提供Key-Value键值型的数据处理能力，支持应用持久化轻量级数据，并对其修改和查询。
// 数据存储采用键值对形式，键为字符串类型，值可为数字、字符、布尔类型及其对应的数组。
// 用户首选项的持久化文件存储在preferencesDir路径下，创建preferences对象前，需要保证preferencesDir路径可读写。持久化文件存储路径中的加密等级会影响文件的可读写状态，路径访问限制详见应用文件目录与应用文件路径。

// utils/storage.ts
import { preferences } from '@kit.ArkData';

let context = getContext(this);
let option: preferences.Options = { name: "myStorage" }
let dataPreferences: preferences.Preferences = preferences.getPreferencesSync(context, option)

// 获取本地存储数据
function getStorage(key: string): preferences.ValueType | undefined {
  return dataPreferences.getSync(key, [])
}

// 添加 或 修改 本地存储数据
function saveStorage(key: string, value: preferences.ValueType): void {
  dataPreferences.putSync(key, value);
  dataPreferences.flush().catch((error: Error) => {
    console.error("首选项写入磁盘失败", error.message);
  });
}

// 删除单个本地存储数据
function delStorage(key: string) {
  dataPreferences.deleteSync(key)
  dataPreferences.flushSync();
}

// 别名：setStorage（为了兼容）
function setStorage(key: string, value: preferences.ValueType) {
  saveStorage(key, value);
}

// 别名：removeStorage（为了兼容）
function removeStorage(key: string) {
  delStorage(key);
}

// 清除所有本地缓存
function clearStorage() {
  dataPreferences.clearSync();
  dataPreferences.flushSync();
}

// 导出所有模块，包括新的别名
export {
  getStorage,
  saveStorage,
  delStorage,
  clearStorage,
  setStorage,     // 新增
  removeStorage   // 新增
}