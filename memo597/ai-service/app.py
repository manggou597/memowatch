"""
AI 模型推理服务
提供 HTTP API 接口，接收音频文件，返回风险评分

注意：这是一个基础框架，需要根据实际训练的模型进行调整
"""

from flask import Flask, request, jsonify
from flask_cors import CORS
import os
import tempfile

app = Flask(__name__)
CORS(app)  # 允许跨域请求

# 初始化模型（启动时加载一次）
predictor = None

def init_model():
    """初始化模型（只在服务启动时调用一次）"""
    global predictor
    try:
        # 尝试加载模型
        from model import AlzheimerRiskPredictor
        model_path = os.path.join(os.path.dirname(__file__), 'models', 'alzheimer_model.pth')
        
        if os.path.exists(model_path):
            predictor = AlzheimerRiskPredictor(model_path)
            print("✅ 模型加载成功")
        else:
            print("⚠️  模型文件不存在，使用模拟模式")
            predictor = None
    except Exception as e:
        print(f"⚠️  模型加载失败: {e}，使用模拟模式")
        predictor = None

@app.route('/health', methods=['GET'])
def health():
    """健康检查"""
    return jsonify({
        'status': 'ok',
        'model_loaded': predictor is not None
    })

@app.route('/predict', methods=['POST'])
def predict():
    """
    预测接口
    接收音频文件，返回风险评分
    
    请求：
    - Content-Type: multipart/form-data
    - file: 音频文件（wav/mp3/m4a）
    
    响应：
    {
        "code": 200,
        "data": {
            "risk_score": 0.65,        # 风险分数 0-1
            "risk_level": "medium",    # low/medium/high
            "confidence": 0.82,        # 置信度
            "suggestions": ["建议定期复查", "注意观察记忆变化"]
        }
    }
    """
    try:
        # 检查是否有文件
        if 'file' not in request.files:
            return jsonify({
                'code': 400,
                'message': '未上传文件',
                'data': None
            }), 400
        
        file = request.files['file']
        if file.filename == '':
            return jsonify({
                'code': 400,
                'message': '文件名为空',
                'data': None
            }), 400
        
        # 保存临时文件
        with tempfile.NamedTemporaryFile(delete=False, suffix='.wav') as tmp_file:
            file.save(tmp_file.name)
            audio_path = tmp_file.name
        
        try:
            # 调用模型推理
            if predictor is not None:
                result = predictor.predict(audio_path)
            else:
                # 模拟模式（用于测试，实际应该使用真实模型）
                result = {
                    'risk_score': 0.35,
                    'risk_level': 'low',
                    'confidence': 0.75,
                    'suggestions': [
                        '当前语音特征正常',
                        '建议继续保持良好的生活习惯'
                    ]
                }
            
            return jsonify({
                'code': 200,
                'message': '预测成功',
                'data': result
            })
        finally:
            # 删除临时文件
            if os.path.exists(audio_path):
                os.remove(audio_path)
    
    except Exception as e:
        print(f"❌ 预测失败: {str(e)}")
        import traceback
        traceback.print_exc()
        return jsonify({
            'code': 500,
            'message': f'预测失败: {str(e)}',
            'data': None
        }), 500

if __name__ == '__main__':
    # 启动时加载模型
    print("🚀 正在启动 AI 服务...")
    init_model()
    
    # 启动 Flask 服务
    port = int(os.environ.get('PORT', 5000))
    print(f"✅ AI 服务运行在 http://0.0.0.0:{port}")
    print("💡 提示: 如果模型未加载，将使用模拟模式")
    app.run(host='0.0.0.0', port=port, debug=False)





