/**
 * 网络请求管理模块
 * 统一管理所有 HTTP 请求，包括用药提醒同步和健康数据上传
 */

import http from '@ohos.net.http';

export interface ApiResponse<T = Record<string, Object | string | number | boolean | null>> {
  code: number;
  data: T;
  message?: string;
}

// 错误对象接口
interface ErrorObject {
  message?: string;
}

export class NetworkManager {
  private static instance: NetworkManager;
  private baseURL: string = ''; // 从配置或存储中获取
  private deviceId: string = '';

  private constructor() {
    // 从本地存储或配置中读取服务器地址
    this.loadConfig();
  }

  public static getInstance(): NetworkManager {
    if (!NetworkManager.instance) {
      NetworkManager.instance = new NetworkManager();
    }
    return NetworkManager.instance;
  }

  /**
   * 加载配置（从本地存储或系统配置）
   */
  private loadConfig(): void {
    // TODO: 从本地存储读取 baseURL 和 deviceId
    // 示例：从 Preferences 或 AppStorage 读取
    // 暂时使用默认值，实际应该从配置中获取
    this.baseURL = 'https://your-api-server.com'; // 替换为实际服务器地址
    this.deviceId = 'MemoWatch_' + Date.now();
  }

  /**
   * 设置服务器地址
   */
  public setBaseURL(url: string): void {
    this.baseURL = url;
    // TODO: 保存到本地存储
  }

  /**
   * 设置设备ID
   */
  public setDeviceId(id: string): void {
    this.deviceId = id;
    // TODO: 保存到本地存储
  }

  /**
   * 获取设备ID
   */
  public getDeviceId(): string {
    return this.deviceId;
  }

  /**
   * 通用 HTTP 请求方法
   */
  public async request<T = Record<string, Object | string | number | boolean | null>>(
    path: string,
    method: http.RequestMethod = http.RequestMethod.GET,
    data?: Record<string, Object | string | number | boolean | null>
  ): Promise<ApiResponse<T>> {
    return new Promise((resolve, reject) => {
      const httpRequest = http.createHttp();
      const url = `${this.baseURL}${path}`;

      const options: http.HttpRequestOptions = {
        method: method,
        header: {
          'Content-Type': 'application/json'
        },
        connectTimeout: 10000,
        readTimeout: 10000
      };

      if (data && (method === http.RequestMethod.POST || method === http.RequestMethod.PUT)) {
        options.extraData = JSON.stringify(data);
      }

      httpRequest.request(url, options)
        .then((response: http.HttpResponse) => {
          httpRequest.destroy();
          
          if (response.responseCode >= 200 && response.responseCode < 300) {
            try {
              const result: ApiResponse<T> = JSON.parse(response.result.toString()) as ApiResponse<T>;
              resolve(result);
            } catch (e) {
              // 如果响应不是 JSON，直接返回原始数据
              resolve({
                code: response.responseCode,
                data: response.result.toString() as T
              });
            }
          } else {
            reject({
              code: response.responseCode,
              message: '请求失败'
            });
          }
        })
        .catch((error: Object) => {
          httpRequest.destroy();
          const errorMsg: string = error.toString();
          const errorObj: ErrorObject = error as ErrorObject;
          console.error('网络请求失败:', errorMsg);
          reject({
            code: -1,
            message: errorObj.message || '网络请求失败'
          });
        });
    });
  }

  /**
   * GET 请求
   */
  public async get<T = Record<string, Object | string | number | boolean | null>>(path: string): Promise<ApiResponse<T>> {
    return this.request<T>(path, http.RequestMethod.GET);
  }

  /**
   * POST 请求
   */
  public async post<T = Record<string, Object | string | number | boolean | null>>(
    path: string, 
    data?: Record<string, Object | string | number | boolean | null>
  ): Promise<ApiResponse<T>> {
    return this.request<T>(path, http.RequestMethod.POST, data);
  }

  /**
   * PUT 请求
   */
  public async put<T = Record<string, Object | string | number | boolean | null>>(
    path: string, 
    data?: Record<string, Object | string | number | boolean | null>
  ): Promise<ApiResponse<T>> {
    return this.request<T>(path, http.RequestMethod.PUT, data);
  }

  /**
   * DELETE 请求
   */
  public async delete<T = Record<string, Object | string | number | boolean | null>>(path: string): Promise<ApiResponse<T>> {
    return this.request<T>(path, http.RequestMethod.DELETE);
  }
}

