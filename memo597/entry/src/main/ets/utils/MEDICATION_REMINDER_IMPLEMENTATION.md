# 用药提醒功能实现指南

## 概述
用药提醒功能需要实现震动和语音播报。以下是具体的实现方法。

## 1. 震动功能实现

### 添加权限
在 `module.json5` 中添加震动权限：
```json
{
  "requestPermissions": [
    {
      "name": "ohos.permission.VIBRATE"
    }
  ]
}
```

### 实现代码
在 `MedicationReminderManager.ets` 中修改 `vibrate()` 方法：

```typescript
import vibrator from '@ohos.vibrator';

private vibrate(): void {
  try {
    // 震动模式：短震动
    vibrator.startVibration({
      type: 'time',
      duration: 1000  // 震动1秒
    }, {
      id: 0,
      usage: 'alarm'
    });
    
    // 可以设置震动模式，例如：震动-暂停-震动
    // vibrator.startVibration({
    //   type: 'pattern',
    //   pattern: [500, 200, 500, 200, 500],  // 震动500ms，暂停200ms，重复
    //   repeat: 0  // 不重复
    // }, {
    //   id: 0,
    //   usage: 'alarm'
    // });
  } catch (error) {
    console.error('震动失败:', error);
  }
}
```

## 2. 语音播报功能实现

### 添加权限
在 `module.json5` 中添加音频权限：
```json
{
  "requestPermissions": [
    {
      "name": "ohos.permission.MICROPHONE"
    }
  ]
}
```

### 实现代码
在 `MedicationReminderManager.ets` 中修改 `speakReminder()` 方法：

#### 方法1：使用 TTS (Text-to-Speech) API

```typescript
import tts from '@ohos.multimedia.audio';

private async speakReminder(reminder: MedicationReminder): Promise<void> {
  try {
    const text = `该吃药了，${reminder.medicationName}，${reminder.quantity}`;
    
    // 创建TTS引擎
    const ttsEngine = await tts.createTtsEngine({
      package: 'com.huawei.hiengine',
      type: tts.EngineType.TTS_ENGINE_TYPE_LOCAL
    });
    
    // 设置参数
    await ttsEngine.setParameter({
      audioCapability: {
        sampleRate: [44100, 48000],
        channelCount: [1, 2],
        bitWidth: [16]
      }
    });
    
    // 开始播报
    await ttsEngine.speak(text, {
      language: 'zh-CN',
      speed: 1.0,
      volume: 1.0,
      pitch: 1.0
    });
  } catch (error) {
    console.error('语音播报失败:', error);
  }
}
```

#### 方法2：使用系统通知（如果TTS不可用）

```typescript
import notificationManager from '@ohos.notificationManager';

private async showReminderNotification(reminder: MedicationReminder): Promise<void> {
  try {
    const text = `该吃药了：${reminder.medicationName} ${reminder.quantity}`;
    
    const notificationRequest: notificationManager.NotificationRequest = {
      content: {
        contentType: notificationManager.ContentType.NOTIFICATION_CONTENT_BASIC_TEXT,
        normal: {
          title: '用药提醒',
          text: text
        }
      },
      id: parseInt(reminder.id),
      slotType: notificationManager.SlotType.OTHER
    };
    
    await notificationManager.publish(notificationRequest);
  } catch (error) {
    console.error('通知失败:', error);
  }
}
```

## 3. 从服务器同步提醒数据

### 实现 API 调用
在 `MedicationReminderManager.ets` 中修改 `syncRemindersFromServer()` 方法：

```typescript
import http from '@ohos.net.http';

public async syncRemindersFromServer(): Promise<void> {
  try {
    const httpRequest = http.createHttp();
    const url = 'https://your-api-server.com/api/medication-reminders';
    
    const response = await httpRequest.request(url, {
      method: http.RequestMethod.GET,
      header: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer YOUR_TOKEN'
      },
      connectTimeout: 10000,
      readTimeout: 10000
    });
    
    if (response.responseCode === 200) {
      const data = JSON.parse(response.result.toString());
      this.reminders = data.map((item: any) => ({
        id: item.id,
        medicationName: item.medicationName,
        quantity: item.quantity,
        time: item.time,
        enabled: item.enabled,
        createdAt: item.createdAt || Date.now()
      }));
      
      this.scheduleAllReminders();
      console.log('用药提醒数据同步成功');
    }
  } catch (error) {
    console.error('同步用药提醒数据失败:', error);
  }
}
```

## 4. 后台运行和定时触发

### 使用后台任务
为了确保应用在后台也能触发提醒，需要配置后台任务：

在 `module.json5` 中添加：
```json
{
  "backgroundModes": [
    "dataTransfer",
    "location"
  ]
}
```

### 使用系统定时任务
考虑使用 `@ohos.backgroundTaskManager` 或系统通知来确保提醒在后台也能触发。

## 5. 数据格式

### 服务器返回的数据格式
```json
[
  {
    "id": "1",
    "medicationName": "降压药",
    "quantity": "1片",
    "time": "08:00",
    "enabled": true,
    "createdAt": 1234567890
  },
  {
    "id": "2",
    "medicationName": "维生素",
    "quantity": "2粒",
    "time": "12:00",
    "enabled": true,
    "createdAt": 1234567890
  }
]
```

## 注意事项

1. **权限申请**：确保在应用启动时申请必要的权限
2. **后台运行**：考虑使用系统通知或后台任务确保提醒能正常触发
3. **时区处理**：确保时间计算考虑时区问题
4. **数据同步**：定期从服务器同步最新提醒数据
5. **错误处理**：妥善处理震动和语音播报失败的情况
6. **用户体验**：提供关闭提醒的选项，避免打扰用户

## 测试建议

1. 测试不同时间的提醒触发
2. 测试震动功能是否正常工作
3. 测试语音播报是否清晰
4. 测试后台运行时的提醒触发
5. 测试从服务器同步数据的功能



