# AI 模型推理服务

## 功能说明

这是一个独立的 Python 服务，用于加载训练好的阿尔兹海默症风险预测模型，并提供 HTTP API 接口进行推理。

## 安装依赖

```bash
pip install -r requirements.txt
```

## 启动服务

```bash
python app.py
```

服务将运行在 `http://localhost:5000`

## API 接口

### 健康检查
```
GET /health
```

### 语音分析
```
POST /predict
Content-Type: multipart/form-data

参数：
- file: 音频文件（wav/mp3/m4a）

响应：
{
  "code": 200,
  "data": {
    "risk_score": 0.65,
    "risk_level": "medium",
    "confidence": 0.82,
    "suggestions": ["建议定期复查", "注意观察记忆变化"]
  }
}
```

## 模型文件

将训练好的模型文件放在 `models/` 目录下，命名为 `alzheimer_model.pth`

## 环境变量

- `PORT`: 服务端口（默认 5000）





