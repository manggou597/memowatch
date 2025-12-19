我要开发一款名为MemoWatch的应用软件，开发环境是deveco studio,针对的群体是早起阿尔兹海默症患者，在，以下是鸿蒙开发的一些具体知识，请你仔细阅读每一份文档，了解鸿蒙开发的具体细则之后我们开始开发

开发基础知识：https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/development-fundamentals

工程模板介绍：

https://developer.huawei.com/consumer/cn/doc/harmonyos-references/development-intro-api

API接口文档：

https://developer.huawei.com/consumer/cn/doc/harmonyos-references/development-intro-api

如何创建一个harmonyOS应用：

https://developer.huawei.com/consumer/cn/doc/app/agc-help-create-app-0000002247955506

##### 华为智能穿戴应用开发参考文档：

https://developer.huawei.com/consumer/cn/doc/best-practices/bpta-smartwatch

##### 在一多应用中如何区分智能穿戴设备与其他设备？

可以通过在工程架构中创建单独的模块进行区分。在product层为智能穿戴单独创建HAP包独立开发。详情可以参考https://developer.huawei.com/consumer/cn/doc/best-practices/bpta-smartwatch#section1870515318482

##### 开发语言的选择：

参考文章https://developer.huawei.com/consumer/cn/doc/architecture-guides/socialcontact-v1_2-ts_35-0000002401060969 

选择ArkTS作为开发语言做我们的智能穿戴设备应用开发



##### 为什么选择**智能穿戴设备开发**模式呢？![image-20251111191217606](C:\Users\MANG GOU\AppData\Roaming\Typora\typora-user-images\image-20251111191217606.png)

这里面提到了提供沟通功能 刚好对应我们需要的语音服务



##### 分辨率问题

deveco中可穿戴设备的分辨率的选择有如下一种

![image-20251111190733907](C:\Users\MANG GOU\AppData\Roaming\Typora\typora-user-images\image-20251111190733907.png)

对应开发者文档中（https://developer.huawei.com/consumer/cn/doc/best-practices/bpta-smartwatch）的![image-20251111191329183](C:\Users\MANG GOU\AppData\Roaming\Typora\typora-user-images\image-20251111191329183.png)

所以开发的设备针对的分辨率如上图所示 



4.采用垂直切屏（如下图所示）的方式，确保主要功能在首屏展示，同时要用上智能穿戴设备的表冠和手势来进行人机交互（表冠事件参考文档：https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-universal-events-crown华为智能穿戴的表冠（上键）支持按压与旋转两种交互方式，其旋转操作可触发实时交互响应。系统通过[onDigitalCrown()](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-universal-events-crown#ondigitalcrown)回调函数处理表冠旋转事件，并已为常用组件内置了表冠交互支持。

主要特性：

- 事件响应：旋转操作实时触发onDigitalCrown回调
- 系统集成：滚动条等组件自动响应表冠旋转方向

默认支持表冠交互的组件包括：

- 滑动选择类：Slider、Scroll、ArcSwiper、Refresh
- 列表展示类：List、Grid、WaterFlow、ArcList
- 时间日期类：DatePicker、TimePicker
- 文本选择类：TextPicker

开发者可通过开放接口自定义表冠事件处理逻辑，实现更丰富的交互体验。

说明

关于智能穿戴表冠旋转事件的开发，可以参考[表冠事件](https://developer.huawei.com/consumer/cn/doc/harmonyos-references/ts-universal-events-crown)。）

![image-20251111192021752](C:\Users\MANG GOU\AppData\Roaming\Typora\typora-user-images\image-20251111192021752.png)

5.屏幕是圆形屏幕，开发时需要留出安全距离

开发时针对圆形屏幕要考虑的问题要具体参考文档https://developer.huawei.com/consumer/cn/doc/best-practices/bpta-multi-device-screen-layout#section1298815351411

6.开发在智能穿戴设备上的应用，需要在module.json5配置文件的module字段中，为deviceTypes字段设置wearable类型。更多详情可参考(https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/module-structure#devicetype     module.json5配置文件参考文档：https://developer.huawei.com/consumer/cn/doc/harmonyos-guides/module-configuration-file#devicetypes