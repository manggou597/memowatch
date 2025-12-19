function getBaseURL(){
  try{ 
    const app = getApp()
    return (app && app.globalData && app.globalData.baseURL) ? app.globalData.baseURL : '' 
  }catch(e){ 
    return '' 
  }
}

function hasBase(){ 
  return !!getBaseURL() 
}

function request(path, method, data, retries = 3){
  return new Promise((resolve,reject)=>{
    const base = getBaseURL()
    if(!base){ 
      // 不直接 reject，返回一个特殊错误，让调用方知道需要使用模拟数据
      reject({ code:'NO_BASE_URL', message:'未配置服务器地址，将使用本地模拟数据' })
      return 
    }
    
    wx.request({
      url: base + path,
      method: method||'GET',
      data: data||{},
      header:{ 'Content-Type':'application/json' },
      timeout: 10000, // 10秒超时
      success:res=>{ 
        if(res.statusCode>=200 && res.statusCode<300){ 
          resolve(res.data) 
        } else { 
          console.error('请求失败:', res.statusCode, res.data)
          reject(res) 
        } 
      },
      fail:err=>{
        console.error('网络请求失败:', err)
        // 网络错误时重试
        if(retries > 0 && (err.errMsg && (err.errMsg.includes('timeout') || err.errMsg.includes('fail')))){
          console.log(`请求失败，剩余重试次数: ${retries - 1}`)
          setTimeout(() => {
            request(path, method, data, retries - 1).then(resolve).catch(reject)
          }, 1000)
        } else {
          reject(err)
        }
      }
    })
  })
}

module.exports = { request, hasBase, getBaseURL }