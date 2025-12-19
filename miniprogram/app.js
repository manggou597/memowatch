App({
  onLaunch(){
    try{
      let deviceId = wx.getStorageSync('deviceId') || ''
      let baseURL = wx.getStorageSync('baseURL') || ''
      const wsURL = wx.getStorageSync('wsURL') || ''
      const info = wx.getSystemInfoSync()
      const statusBarHeight = info.statusBarHeight || 20
      
      // 如果没有 deviceId，自动生成一个
      if(!deviceId){
        deviceId = 'MemoWatch_' + Date.now() + '_' + Math.random().toString(36).substr(2, 9)
        try{
          wx.setStorageSync('deviceId', deviceId)
          console.log('✅ 已自动生成设备ID:', deviceId)
        }catch(e){
          console.error('保存设备ID失败:', e)
        }
      }
      
      this.globalData.deviceId = deviceId
      this.globalData.baseURL = baseURL
      this.globalData.wsURL = wsURL
      this.globalData.statusBarHeight = statusBarHeight
      
      // 加载老人信息
      try{
        const elderInfo = wx.getStorageSync('elderInfo') || null
        this.globalData.elderInfo = elderInfo
      }catch(e){
        console.error('加载老人信息失败:', e)
      }
      
      // 检查配置完整性
      if(!baseURL){
        console.warn('⚠️ 未配置服务器地址，请在监护中心设置')
      } else {
        console.log('✅ 配置已加载:', { deviceId, baseURL })
      }
    }catch(e){
      console.error('初始化失败:', e)
    }
  },
  globalData:{
    deviceId:"",
    connected:false,
    baseURL:"",
    wsURL:"",
    statusBarHeight:20,
    elderInfo:null
  }
})