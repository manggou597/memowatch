// 配置检查工具
function checkConfig(){
  const app = getApp()
  const deviceId = app.globalData.deviceId
  const baseURL = app.globalData.baseURL
  
  const missing = []
  if(!deviceId) missing.push('设备ID')
  if(!baseURL) missing.push('服务器地址')
  
  if(missing.length > 0){
    wx.showModal({
      title: '配置不完整',
      content: `请先配置：${missing.join('、')}\n\n可在"个人中心"页面进行配置`,
      showCancel: false,
      confirmText: '去配置',
      success: (res) => {
        if(res.confirm){
          wx.switchTab({ url: '/pages/profile/profile' })
        }
      }
    })
    return false
  }
  
  return true
}

// 获取配置信息
function getConfig(){
  const app = getApp()
  return {
    deviceId: app.globalData.deviceId || '',
    baseURL: app.globalData.baseURL || '',
    wsURL: app.globalData.wsURL || ''
  }
}

module.exports = {
  checkConfig,
  getConfig
}





























