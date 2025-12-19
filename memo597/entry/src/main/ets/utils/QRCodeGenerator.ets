/**
 * 二维码生成工具
 * 简化版实现，使用Canvas绘制二维码
 */

export class QRCodeGenerator {
  /**
   * 生成二维码数据矩阵（简化版）
   * 实际应用中应使用完整的QR Code算法（如qrcode-generator库）
   */
  public static generateQRMatrix(data: string, size: number = 25): number[][] {
    // 简化版：基于数据哈希生成模式
    // 实际应用中应使用标准的QR Code编码算法
    const matrix: number[][] = [];
    const hash = QRCodeGenerator.simpleHash(data);
    
    for (let i = 0; i < size; i++) {
      matrix[i] = [];
      for (let j = 0; j < size; j++) {
        // 生成基础模式
        const pattern = (i * size + j + hash) % 3;
        matrix[i][j] = pattern === 0 ? 1 : 0;
      }
    }
    
    return matrix;
  }

  /**
   * 简单哈希函数（用于生成模式）
   */
  private static simpleHash(str: string): number {
    let hash = 0;
    for (let i = 0; i < str.length; i++) {
      const char = str.charCodeAt(i);
      hash = ((hash << 5) - hash) + char;
      hash = hash & hash; // 转换为32位整数
    }
    return Math.abs(hash);
  }

  /**
   * 在Canvas上绘制二维码
   */
  public static drawQRCode(
    canvasRenderingContext2D: CanvasRenderingContext2D,
    data: string,
    x: number,
    y: number,
    size: number,
    cellSize: number = 4
  ): void {
    const matrix = QRCodeGenerator.generateQRMatrix(data, 25);
    const matrixSize = matrix.length;
    const qrSize = matrixSize * cellSize;
    
    // 绘制白色背景
    canvasRenderingContext2D.fillStyle = '#FFFFFF';
    canvasRenderingContext2D.fillRect(x, y, qrSize, qrSize);
    
    // 绘制二维码模块
    canvasRenderingContext2D.fillStyle = '#000000';
    for (let i = 0; i < matrixSize; i++) {
      for (let j = 0; j < matrixSize; j++) {
        if (matrix[i][j] === 1) {
          const px = x + j * cellSize;
          const py = y + i * cellSize;
          canvasRenderingContext2D.fillRect(px, py, cellSize, cellSize);
        }
      }
    }
  }
}


