/**
 * 错误处理中间件
 */
function errorHandler(err, req, res, next) {
  console.error('❌ 错误:', err);

  // 如果是已知错误，返回相应的状态码和消息
  if (err.status) {
    return res.status(err.status).json({
      code: err.status,
      message: err.message || '请求错误',
      data: null
    });
  }

  // 数据库错误
  if (err.code === 'ER_DUP_ENTRY') {
    return res.status(409).json({
      code: 409,
      message: '数据已存在',
      data: null
    });
  }

  // 默认服务器错误
  res.status(500).json({
    code: 500,
    message: process.env.NODE_ENV === 'production' 
      ? '服务器内部错误' 
      : err.message,
    data: null
  });
}

module.exports = errorHandler;























