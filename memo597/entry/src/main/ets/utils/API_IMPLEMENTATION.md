# API 实现指南

## 概述
`HealthDataManager.ets` 中的 `sendDataToServer` 方法目前是模拟实现。要连接真实的微信小程序后端，需要实现以下步骤：

## 实现步骤

### 1. 添加 HTTP 请求模块
在 `HealthDataManager.ets` 中导入 HTTP 模块：
```typescript
import http from '@ohos.net.http';
```

### 2. 实现真实的 API 调用
修改 `sendDataToServer` 方法：

```typescript
private sendDataToServer(data: SyncData): void {
  const httpRequest = http.createHttp();
  const url = 'https://your-api-server.com/api/sync'; // 替换为实际的后端 API 地址
  
  httpRequest.request(url, {
    method: http.RequestMethod.POST,
    header: {
      'Content-Type': 'application/json',
      'Authorization': 'Bearer YOUR_TOKEN' // 如果需要认证
    },
    extraData: JSON.stringify(data),
    connectTimeout: 10000,
    readTimeout: 10000
  }).then((response) => {
    if (response.responseCode === 200) {
      console.log('数据同步成功');
      // 可以在这里更新同步状态
    } else {
      console.error('数据同步失败，状态码:', response.responseCode);
    }
  }).catch((error) => {
    console.error('数据同步失败:', error);
    // 可以实现重试逻辑
  }).finally(() => {
    httpRequest.destroy();
  });
}
```

### 3. 后端 API 数据结构
后端 API 应该接收以下 JSON 数据：
```json
{
  "location": {
    "latitude": 39.9042,
    "longitude": 116.4074,
    "timestamp": 1234567890,
    "address": "北京市朝阳区"
  },
  "health": {
    "heartRate": 75,
    "timestamp": 1234567890,
    "steps": 5500,
    "calories": 220,
    "sleepHours": 8
  },
  "deviceId": "MemoWatch_1234567890",
  "syncTime": 1234567890
}
```

### 4. 后端推送 to 微信小程序
后端接收到数据后，可以使用微信小程序的云开发或服务器 API 将数据推送到小程序：
- 使用 WebSocket 实时推送
- 使用小程序云数据库存储
- 使用服务器 API 调用小程序消息推送

### 5. 权限配置
在 `module.json5` 中添加网络权限：
```json
{
  "requestPermissions": [
    {
      "name": "ohos.permission.INTERNET"
    },
    {
      "name": "ohos.permission.GET_NETWORK_INFO"
    }
  ]
}
```

## 注意事项
1. 确保设备已连接网络
2. 处理网络异常情况
3. 实现数据缓存机制，网络不可用时暂存数据
4. 考虑数据加密和安全性
5. 实现重试机制，提高数据同步成功率



