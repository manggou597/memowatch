/**
 * SpeechManager: 管理语音识别(ASR)与语音合成(TTS)
 * 说明：当前为占位实现，后续可替换为 @ohos.speech/tts 与 ASR 实际能力
 */

export interface ASRResult {
  text: string;
  isFinal: boolean;
  timestamp: number;
}

export class SpeechManager {
  private static instance: SpeechManager;
  private recording: boolean = false;
  private recognizing: boolean = false;
  private ttsPlaying: boolean = false;
  private mockAsrTimer: number | null = null;

  static getInstance(): SpeechManager {
    if (!SpeechManager.instance) {
      SpeechManager.instance = new SpeechManager();
    }
    return SpeechManager.instance;
  }

  /**
   * 开始录音+识别（占位：定时输出识别片段）
   */
  startRecognition(onResult: (res: ASRResult) => void): void {
    if (this.recognizing) return;
    this.recording = true;
    this.recognizing = true;

    // 占位输出：每2秒产生一段识别文本
    this.mockAsrTimer = setInterval(() => {
      const samples: string[] = ['您好', '今天感觉怎么样', '请您说出今天的日期', '请复述: 3,7,2'];
      const text = samples[Math.floor(Math.random() * samples.length)];
      onResult({ text, isFinal: Math.random() > 0.5, timestamp: Date.now() });
    }, 2000);
  }

  /** 停止识别 */
  stopRecognition(): void {
    this.recording = false;
    this.recognizing = false;
    if (this.mockAsrTimer) {
      clearInterval(this.mockAsrTimer);
      this.mockAsrTimer = null;
    }
  }

  /**
   * 语音播报（占位：仅打印日志，实际应调用 TTS）
   */
  speak(text: string): void {
    this.ttsPlaying = true;
    console.log(`[TTS] ${text}`);
    setTimeout(() => {
      this.ttsPlaying = false;
    }, Math.min(3000, Math.max(1000, text.length * 120)));
  }

  isRecording(): boolean { return this.recording; }
  isRecognizing(): boolean { return this.recognizing; }
  isTTSPlaying(): boolean { return this.ttsPlaying; }
}

export default SpeechManager.getInstance();


